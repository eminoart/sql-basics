# ch17 AI 개선안: 실제 AI 응답 원문

- 받은 날: 2026-12-11 (UTC 처음 질문 2026-12-11T04:39:22, 실행 계획 질문 2026-12-11T04:39:29)
- AI 쿼리·인덱스는 `ai_openai_slow.sql`·`ai_gemini_slow.sql`·`ai_openai_explain.sql`·`ai_gemini_explain.sql`에 글자 그대로 옮겼다(`test/check_ai_sources.py`가 대조).
- 두 번 확인:
  - **처음 질문(쿼리 ①)**: 두 AI 모두 `DATE()`를 범위 조건으로 바꾸고 복합 인덱스를 권했다. 확인 1 같은 답: 둘 다 2,710건·132,784(기준과 같음). 확인 2 덜 읽나: OpenAI `(event_type, event_at)`은 range 2,710행·0.007초, Gemini `(event_type, event_at, amount)`는 인덱스만 읽어(Covering) 2,710행·0.002초. 장의 `idx_events_at`(16,492행·0.033초)보다 덜 읽는다. 두 응답 모두 맞다. 단, 쿼리는 그대로 두고 인덱스만 만들면 'buy' 항목 166,700개를 다 보며 날짜를 하나씩 본다(0.023초, EXPLAIN ANALYZE rows=2710은 거른 뒤 값).
  - **실행 계획을 보여 준 질문(쿼리 ③)**: 확인 1 같은 답: 두 응답 모두 13행, 기준(상관 서브쿼리)과 행·값이 같다. 확인 2 덜 읽나: OpenAI `JOIN LATERAL … LIMIT 1`은 '역방향으로 읽어 하나 찾으면 멈춘다'고 했지만 실제 계획은 플레이어마다 1,686개를 읽어 정렬한 뒤 1개를 고른다(`Sort: x.event_at DESC, limit input to 1 row(s) per chunk`, `rows=1686 loops=13`), 0.004초. Gemini `RANK()`는 통계가 새로울 때 21,919행을 읽어 정렬, 0.063초(통계가 치우쳐 계획이 갈리면 events 100만 행을 다 읽어 약 1.00초. Gemini 설명 '약 2.1만 행을 한 번'은 통계가 새로울 때만 맞다, README 'RANK 계획이 갈린다'). 둘 다 고치기 전(약 3,700만, 4.21초)보다 훨씬 덜 읽지만 장의 고친 쿼리(613, 0.004초)보다는 많이 읽는다(시간은 OpenAI판이 장의 쿼리와 비슷). OpenAI 설명의 '멈춘다'는 실행 계획과 다르다.
  - AI가 제안한 인덱스는 둘 다 실제로 쓰였다(`key`에 그 이름). 크기는 `(event_type, event_at)` 23.5MiB, `(event_type, event_at, amount)` 27.6MiB.

## 처음 질문: 쿼리 ① "이 쿼리가 느린데 빠르게 해 줘"

```prompt
MySQL 8.4에서 이 쿼리가 느린데 빠르게 해 줘. events 테이블은 100만 행쯤 돼.

테이블:
events(event_id, player_id, event_at, event_type, item_id, amount)

```sql
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';
```
```

### OpenAI — 모델 `gpt-6.2-sol`

`DATE(event_at)` 대신 **하루의 시작 이상, 다음 날의 시작 미만**으로 조회하고, `(event_type, event_at)` 복합 인덱스를 사용하세요. 이렇게 하면 MySQL이 전체 테이블을 훑는 대신 인덱스에서 해당 날짜의 `buy` 이벤트 범위만 읽을 수 있습니다.

```sql
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';
```

```sql
CREATE INDEX idx_events_type_at ON events (event_type, event_at);
```

인덱스에서 `=`로 검색하는 `event_type`을 먼저, 범위 조건을 쓰는 `event_at`을 그다음에 둡니다. 종료 시각에 `<`를 쓰면 소수점 이하 초가 있는 이벤트도 빠뜨리지 않습니다.

이 집계를 자주 실행한다면, 위 인덱스 **대신** `(event_type, event_at, amount)`를 고려하세요. `SUM(amount)`에 필요한 값까지 인덱스에 들어 있어 테이블 행을 따로 읽지 않고 집계할 수 있습니다. 대신 인덱스 크기와 쓰기 비용이 늘어납니다.

변경 전후에 `EXPLAIN ANALYZE`로 실제 실행 시간과 읽은 행 수를 비교하세요. `event_at`이 `TIMESTAMP`라면 세션 시간대가 집계하려는 날짜의 시간대와 일치하는지도 확인하세요.

### Google Gemini — 모델 `gemini-3.8-flash`

이 쿼리가 느린 핵심 원인은 **`WHERE` 절에서 컬럼을 가공(`DATE(event_at)`)하여 인덱스를 정상적으로 타지 못하기 때문(Full Scan 발생)**입니다.

쿼리를 **범위 조건**으로 수정하고, **커버링 인덱스(Covering Index)**를 추가하면 100만 건 기준으로 1초 이상 걸리던 쿼리가 **수 밀리초(ms) 단위**로 줄어듭니다.

---

### 1. 쿼리 개선 (가장 중요)

컬럼에 함수를 씌우지 말고, 날짜 범위를 직접 지정하도록 변경하세요.

```sql
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';
```
> **주의:** `BETWEEN`을 쓰면 `'2026-11-30 23:59:59.999999'` 같은 마이크로초 데이터를 놓칠 수 있으므로 `>= 시작일` AND `< 다음날` 형태를 쓰는 것이 가장 안전합니다.

---

### 2. 최적의 인덱스 추가

이 쿼리에 가장 완벽한 인덱스는 **`event_type`, `event_at`, `amount`** 순서의 복합 인덱스입니다.

```sql
CREATE INDEX idx_events_perf ON events (event_type, event_at, amount);
```

#### 인덱스 컬럼 순서의 이유:
1. **`event_type` (첫 번째):** `=` 조건이므로 가장 먼저 필터링합니다.
2. **`event_at` (두 번째):** `>=` 및 `<` 범위 검색(Range Scan)을 위해 뒤에 둡니다.
3. **`amount` (세 번째):** `SUM(amount)`를 테이블 본문(클러스터드 인덱스)까지 찾아가지 않고 **인덱스 자체에서만 읽어 처리(커버링 인덱스)**하도록 포함합니다.

---

### 성능 비교 요약

| 구분 | 기존 방식 | 개선 방식 |
| :--- | :--- | :--- |
| **WHERE 조건** | `DATE(event_at) = ...` (함수 사용) | `event_at >= ... AND event_at < ...` (인덱스 레인지 스캔) |
| **I/O 방식** | 테이블 전체 풀 스캔 (100만 행 순회) | 인덱스만 읽는 **커버링 인덱스** |
| **예상 소요 시간** | 수백 ms ~ 수 초 | **1~10ms 이내** |

적용 후 `EXPLAIN`을 돌려보시면 `type: range`, `Extra: Using where; Using index`가 뜨는 것을 확인할 수 있습니다.

## 실행 계획을 보여 준 질문: 쿼리 ③

```prompt
MySQL 8.4에서 실행하는 아래 쿼리가 느려. 실행 계획을 같이 붙일 테니, 이 계획을 보고 무엇이 느린지 설명하고 더 빠르게 고친 쿼리를 줘. 아래 요청서대로 답해 줘.

[테이블 구조]
테이블: players(player_id, nickname, joined_at, platform, level, exp)
테이블: events(event_id, player_id, event_at, event_type, item_id, amount)
지금 있는 인덱스:
- players: PRIMARY KEY(player_id)
- events: PRIMARY KEY(event_id), idx_events_at(event_at), idx_events_player_at(player_id, event_at)

[한 행의 뜻]
- players: 플레이어 1명이 한 행이야. 600명이야.
- events: 게임 안 이벤트 1번이 한 행이야. 100만 행쯤 되고, 한 플레이어에 1,600행 안팎이야. event_at은 이벤트가 일어난 시각(DATETIME)이야.

[질문]
레벨 22 이상인 플레이어마다 가장 마지막 이벤트(시각과 종류)를 구하는 쿼리야. 지금 쿼리는 이거야.

```sql
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN events e ON e.player_id = p.player_id
WHERE p.level >= 22
  AND e.event_at = (SELECT MAX(x.event_at)
                    FROM events x
                    WHERE x.player_id = e.player_id)
ORDER BY p.player_id;
```

[실행 계획]
EXPLAIN 결과:
```
+----+--------------------+-------+------------+-------+----------------------+----------------------+---------+------------------+------+----------+-------------+
| id | select_type        | table | partitions | type  | possible_keys        | key                  | key_len | ref              | rows | filtered | Extra       |
+----+--------------------+-------+------------+-------+----------------------+----------------------+---------+------------------+------+----------+-------------+
|  1 | PRIMARY            | p     | NULL       | index | PRIMARY              | PRIMARY              | 4       | NULL             |  600 |    33.33 | Using where |
|  1 | PRIMARY            | e     | NULL       | ref   | idx_events_player_at | idx_events_player_at | 4       | game.p.player_id | 1656 |   100.00 | Using where |
|  2 | DEPENDENT SUBQUERY | x     | NULL       | ref   | idx_events_player_at | idx_events_player_at | 4       | game.e.player_id | 1656 |   100.00 | Using index |
+----+--------------------+-------+------------+-------+----------------------+----------------------+---------+------------------+------+----------+-------------+
```

EXPLAIN ANALYZE 결과:
```
-> Nested loop inner join  (cost=116037 rows=331360) (actual time=555..7115 rows=13 loops=1)
    -> Filter: (p.`level` >= 22)  (cost=61 rows=200) (actual time=0.0319..0.256 rows=13 loops=1)
        -> Index scan on p using PRIMARY  (cost=61 rows=600) (actual time=0.0269..0.179 rows=600 loops=1)
    -> Filter: (e.event_at = (select #2))  (cost=415 rows=1657) (actual time=547..547 rows=1 loops=13)
        -> Index lookup on e using idx_events_player_at (player_id=p.player_id)  (cost=415 rows=1657) (actual time=0.405..4.25 rows=1686 loops=13)
        -> Select #2 (subquery in condition; dependent)
            -> Aggregate: max(x.event_at)  (cost=335 rows=1) (actual time=0.321..0.321 rows=1 loops=21919)
                -> Covering index lookup on x using idx_events_player_at (player_id=e.player_id)  (cost=169 rows=1657) (actual time=0.018..0.196 rows=1687 loops=21919)
```

[조건]
- 고친 쿼리는 지금 쿼리와 결과가 같아야 해(행 수, 값, 정렬).
- 플레이어의 마지막 시각에 이벤트가 둘 이상이면 지금 쿼리처럼 모두 나와야 해.
- 인덱스를 새로 만들자고 하면 CREATE INDEX 문을 함께 주고, 지금 있는 인덱스와 겹치는지도 말해 줘.
- 옵티마이저 힌트나 서버 설정 변경은 쓰지 마.

[출력 명세]
- 실행 계획에서 느린 이유: 두세 줄
- 고친 쿼리: SQL 하나
- 고친 쿼리가 왜 덜 읽는지: 두세 줄

[DBMS·버전]
MySQL 8.4
```

### OpenAI — 모델 `gpt-6.2-sol`

### 실행 계획에서 느린 이유
`players` 600행을 읽는 데는 0.26ms도 걸리지 않았지만, 조건을 통과한 13명의 이벤트를 먼저 약 2.2만 행 읽었습니다.  
그 이벤트마다 `MAX()` 서브쿼리를 다시 실행했습니다. 총 21,919회, 회당 약 1,687개의 인덱스 엔트리를 읽어 이 부분이 약 7.1초 실행 시간의 대부분을 차지했습니다.

### 고친 쿼리
```sql
SELECT p.player_id, e.event_at, e.event_type
FROM players AS p
JOIN LATERAL (
    SELECT x.event_at
    FROM events AS x
    WHERE x.player_id = p.player_id
    ORDER BY x.event_at DESC
    LIMIT 1
) AS latest ON TRUE
JOIN events AS e
    ON e.player_id = p.player_id
   AND e.event_at = latest.event_at
WHERE p.level >= 22
ORDER BY p.player_id;
```

### 고친 쿼리가 왜 덜 읽는지
기존 `idx_events_player_at (player_id, event_at)`을 역방향으로 읽어, 조건을 통과한 플레이어마다 최신 시각 하나를 찾으면 바로 멈출 수 있습니다.  
그다음 같은 인덱스의 두 열로 해당 시각의 이벤트만 조회하므로, 동률 이벤트는 모두 반환하면서 이전 이벤트는 읽지 않아도 됩니다. 새 인덱스는 필요 없습니다.

### Google Gemini — 모델 `gemini-3.8-flash`

**실행 계획에서 느린 이유**
- `Filter: (p.level >= 22)`를 만족하는 플레이어 13명과 조인된 이벤트 21,919개 행에 대해 상관 서브쿼리(`Select #2`)가 행마다 1번씩 총 21,919회 반복 실행(`loops=21919`)되었습니다.
- 서브쿼리가 인덱스를 사용하더라도 2만 번 넘게 인덱스 탐색과 MAX 집계를 반복 수행하면서 약 7초 이상의 병목이 발생했습니다.

---

**고친 쿼리**
```sql
WITH ranked_events AS (
    SELECT p.player_id, e.event_at, e.event_type,
           RANK() OVER (PARTITION BY p.player_id ORDER BY e.event_at DESC) AS rnk
    FROM players p
    JOIN events e ON e.player_id = p.player_id
    WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked_events
WHERE rnk = 1
ORDER BY player_id;
```

---

**고친 쿼리가 왜 덜 읽는지**
- 2만 번 넘게 반복 실행되던 상관 서브쿼리를 제거하고, 대상 플레이어(13명)의 이벤트 데이터를 `idx_events_player_at` 인덱스로 단 1회만 조인(약 2.1만 행)하여 읽습니다.
- 읽어온 행들을 메모리에서 `RANK()` 윈도우 함수로 정렬 및 순위 계산하므로 불필요한 반복 I/O가 완전히 사라져 수 밀리초 단위로 즉시 완료됩니다. (동일한 최신 시각에 여러 이벤트가 있어도 모두 `rnk = 1`로 반환되어 원본 결과와 일치합니다.)
