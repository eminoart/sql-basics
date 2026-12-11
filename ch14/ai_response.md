# ch14 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T23:55)
- 검산:
  - 두 응답 모두 하루 여러 번 접속을 `DISTINCT`로 하루 한 행으로 줄였고, 대상 플레이어 111명. 기준 풀이(날짜 − 순번, 날짜별로 줄인 뒤)와 플레이어 번호가 모두 같다.
  - 하루 한 행으로 줄이지 않고 같은 방법을 쓰면 144명(부풀림).
  - 출력 열은 명세를 주지 않아 서로 다르다(OpenAI 2열, Gemini 5열). 코테라면 이 자리가 채점에서 걸린다.

```prompt
MySQL 8.4에서 2026년 11월에 3일 이상 연속으로 접속한 플레이어를 구하는 SQL을 짜 줘.
테이블: players(player_id, nickname, joined_at, platform, level, exp)
테이블: logins(login_id, player_id, login_at, logout_at)
```

## OpenAI — 모델 `gpt-6.2-sol`

하루에 여러 번 접속해도 **하루로 계산**하고, 2026년 11월 안에서 **3일 이상 연속으로 접속한 플레이어**를 한 번씩 반환하는 쿼리입니다.

```sql
WITH daily_logins AS (
    SELECT DISTINCT
        player_id,
        DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01'
      AND login_at <  '2026-12-01'
),
numbered_days AS (
    SELECT
        player_id,
        login_date,
        ROW_NUMBER() OVER (
            PARTITION BY player_id
            ORDER BY login_date
        ) AS rn
    FROM daily_logins
),
qualifying_players AS (
    SELECT DISTINCT player_id
    FROM numbered_days
    GROUP BY player_id, DATE_SUB(login_date, INTERVAL rn DAY)
    HAVING COUNT(*) >= 3
)
SELECT p.player_id, p.nickname
FROM players AS p
JOIN qualifying_players AS q ON q.player_id = p.player_id
ORDER BY p.player_id;
```

연속된 날짜는 `login_date`에서 순번 `rn`만큼의 일수를 빼면 같은 날짜가 됩니다. 이 값으로 그룹을 묶어 3일 이상인 구간을 찾습니다.

접속일은 `login_at` 기준입니다. 예를 들어 10월 31일부터 11월 2일까지 접속했다면, 11월 안에서는 이틀만 계산되므로 대상에 포함되지 않습니다.

## Google Gemini — 모델 `gemini-3.8-flash`

MySQL 8.4에서 지원하는 **윈도우 함수(`LEAD`)**와 **CTE(공통 테이블 표현식)**를 사용하면 가장 직관적이고 깔끔하게 작성할 수 있습니다.

하루에 여러 번 로그인했을 경우를 대비해 **1) 일자별 중복을 제거**하고, **2) 현재 날짜 기준 2번째 뒤의 접속일이 정확히 2일 뒤인지 확인**하는 방식입니다.

### SQL 쿼리

```sql
WITH daily_logins AS (
    -- 1. 2026년 11월에 로그인한 플레이어별 고유 접속 날짜 추출 (하루 중복 로그인 제거)
    SELECT DISTINCT
        player_id,
        DATE(login_at) AS login_date
    FROM logins
    WHERE login_at >= '2026-11-01 00:00:00'
      AND login_at <  '2026-12-01 00:00:00'
),
consecutive_check AS (
    -- 2. LEAD 함수를 이용해 정렬 기준 2행 뒤의 날짜(date_plus_2)를 가져옴
    SELECT
        player_id,
        login_date,
        LEAD(login_date, 2) OVER (
            PARTITION BY player_id 
            ORDER BY login_date
        ) AS date_plus_2
    FROM daily_logins
),
target_players AS (
    -- 3. 현재 날짜에 2일을 더한 날짜가 date_plus_2와 같다면 3일 연속 접속임
    SELECT DISTINCT
        player_id
    FROM consecutive_check
    WHERE date_plus_2 = DATE_ADD(login_date, INTERVAL 2 DAY)
)
-- 4. 플레이어 테이블과 조인하여 최종 정보 조회
SELECT 
    p.player_id,
    p.nickname,
    p.platform,
    p.level,
    p.joined_at
FROM players p
JOIN target_players tp ON p.player_id = tp.player_id
ORDER BY p.player_id;
```

---

### 쿼리 동작 원리 설명

1. **`daily_logins`**: 한 플레이어가 하루에 여러 번 로그인할 수 있으므로 `DISTINCT DATE(login_at)`을 통해 날짜 단위로 1건씩만 남깁니다.
2. **`consecutive_check`**: 
   - `LEAD(login_date, 2) OVER (...)`를 사용하여 플레이어별로 정렬된 날짜 중 2번째 뒤의 날짜를 같은 행에 가져옵니다.
   - 예: `11월 3일`, `11월 4일`, `11월 5일` 접속 시, `11월 3일`의 `date_plus_2` 컬럼에는 `11월 5일`이 들어갑니다.
3. **`target_players`**: 
   - `DATE_ADD(login_date, INTERVAL 2 DAY) = date_plus_2` 조건을 통해 실제로 3일 연속 접속했는지 판별합니다.
   - 한 달 동안 3일 연속 접속을 여러 번 달성했을 수 있으므로 `DISTINCT player_id`로 중복을 제거합니다.
4. **최종 조회**: 추출된 `player_id`를 `players` 테이블과 조인하여 닉네임, 레벨 등의 정보를 가져옵니다.

> **성능 팁:** `logins` 테이블에 `(login_at, player_id)` 또는 `(player_id, login_at)` 복합 인덱스가 걸려있으면 대용량 데이터에서도 매우 빠르게 동작합니다.
