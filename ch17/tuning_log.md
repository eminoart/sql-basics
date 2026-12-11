# 튜닝 기록 — 별빛농장 이벤트 로그(game.events)

도윤의 17장 완성물. 느린 쿼리마다 "고치기 전 → 고친 뒤"를 같은 칸에
적고, 결과가 같은지 먼저 본 다음 읽은 행 수와 시간을 비교한다.
아래 숫자는 이 책 검증 환경 실측(Ubuntu 24.04, MySQL 8.4.13,
100만 행)이다. 내 PC에서 다시 재면 시간 칸을 내 값으로 바꾼다.

- 읽은 행 수: `EXPLAIN ANALYZE`의 실제 값(`actual … rows=`)으로
  적는다. `EXPLAIN`의 `rows`는 추정값이라 쓰지 않는다.
- 시간: 같은 쿼리를 3번 재서 가운데 값.

## 표

| 항목 | 값 |
|---|---|
| 행 수 | 1,000,000 |
| 만드는 데 걸린 시간 | 14.1초 |
| 데이터 크기(`data_mb`) | 46.6MB |
| 이 장 인덱스 두 개를 만든 뒤 인덱스 크기 | 37.1MB |

## 느린 쿼리 ① 11월 30일 구매 이벤트 수와 금액

| | 고치기 전 | 고친 뒤 |
|---|---|---|
| 조건 | `DATE(event_at) = '2026-11-30'` | `event_at >= '2026-11-30' AND event_at < '2026-12-01'` |
| 인덱스 | 없음 → `idx_events_at`을 만들어도 안 씀 | `idx_events_at` |
| type · key | ALL · NULL | range · idx_events_at |
| 읽은 행 수 | 1,000,000 | 16,492 |
| 결과 | 2,710건, 132,784 | 2,710건, 132,784 (같음) |
| 시간 | 0.140초 | 0.033초 |

## 느린 쿼리 ② 449번 플레이어의 11월 이벤트 종류별 집계

| | 고치기 전 | 열 순서가 틀린 인덱스 | 고친 뒤 |
|---|---|---|---|
| 인덱스 | `idx_events_at`만 | `(event_at, player_id)` | `(player_id, event_at)` |
| type · key | ALL · NULL | ALL · NULL (지움) | range · idx_events_player_at |
| 읽은 행 수 | 1,000,000 | (재지 않음) | 856 |
| 결과 | 6행, 이벤트 856건 | — | 6행 (같음) |
| 시간 | 0.154초 | — | 0.003초 |

## 느린 쿼리 ③ 레벨 22 이상 플레이어의 마지막 이벤트

| | 고치기 전 (상관 서브쿼리) | 고친 뒤 (인라인 뷰 + 조인) | 다른 길 (RANK) |
|---|---|---|---|
| 서브쿼리 실행 횟수 | 21,919번 (`loops=21919`) | — | — |
| 읽은 행 수 | 바깥 21,919 + 안쪽 한 번에 약 1,687씩 | 묶음 600 + 플레이어 600 + 이벤트 13 | 계획이 21,919행 쪽(`idx_events_player_at`)일 때 21,919 (정렬 뒤 순위) / 갈리면 1,000,000 |
| 결과 | 13행 | 13행 (같음) | 13행 (같음) |
| 시간 | 4.21초 | 0.004초 | 0.062초 / 갈리면 1.00초 |

- RANK 계획은 통계의 표본 추정값(601/570)에 따라 갈린다. 통계가
  오래됐는지와는 관계없고 `ANALYZE TABLE` 직후에도 갈린다. 인덱스를 만든
  뒤 `ANALYZE TABLE events;`를 실행하고, 그래도 `Table scan on e`가
  나오면 한 번 더 실행해 다시 잰다(표본을 다시 뽑으므로 또 갈릴 수 있다.
  README 'RANK 계획이 갈린다').
- 안쪽 서브쿼리가 읽은 인덱스 항목은 모두 36,966,827개(플레이어마다
  이벤트 수를 제곱해 더한 값).

## 만든 인덱스

| 이름 | 열 | 왜 | 남김/지움 |
|---|---|---|---|
| `idx_events_at` | `(event_at)` | ① 날짜 범위 | 장 끝에 `cleanup.sql`로 지움 |
| `idx_events_at_player` | `(event_at, player_id)` | ② 열 순서 비교 | 쓰이지 않아 바로 지움 |
| `idx_events_player_at` | `(player_id, event_at)` | ②·③ 플레이어 + 기간 | 장 끝에 `cleanup.sql`로 지움 |
| `idx_events_type` | `(event_type)` | 앞쪽 `%` 보기 | 보기 뒤 바로 지움 |
| `idx_events_type_at` | `(event_type, event_at)` | AI(OpenAI) 권함, ① 확인 | 장 끝에 `cleanup.sql`로 지움 |
| `idx_events_perf` | `(event_type, event_at, amount)` | AI(Gemini) 권함, ① 확인 | 장 끝에 `cleanup.sql`로 지움 |

인덱스 크기: `idx_events_at`
16.5MiB, `idx_events_player_at` 20.5MiB, `idx_events_type_at` 23.5MiB,
`idx_events_perf` 27.6MiB (표 본체 PRIMARY 46.6MiB).

## AI 개선안 검증

두 모델에 같은 요청서를 한 번씩(2026-12-11). 원문은 `ai_response.md`,
쿼리·인덱스는 `ai_*.sql`(글자 그대로), 확인은 `ai_review.sql`.
확인 1은 고치기 전 결과와 행·값까지 같은지, 확인 2는 EXPLAIN ANALYZE의
실제 읽은 행 수와 시간(3번 가운데 값)이다.

### 처음 질문: 쿼리 ① "이 쿼리가 느린데 빠르게 해 줘"

요청서: `prompts/doyun-slow-prompt.txt`(테이블 줄 + 쿼리만)

| | OpenAI `gpt-6.2-sol` | Google `gemini-3.8-flash` |
|---|---|---|
| 제안 요지 | 범위 조건 + 복합 인덱스 | 범위 조건 + 인덱스만 읽는 복합 인덱스 |
| 새 인덱스 | `(event_type, event_at)` (대안으로 `amount`까지) | `(event_type, event_at, amount)` |
| 인덱스가 쓰였나 | 예: range · idx_events_type_at | 예: range · idx_events_perf, `Using index` |
| 확인 1. 같은 답인가 | 같음 (2,710건, 132,784) | 같음 (2,710건, 132,784) |
| 확인 2. 읽은 행 수 | 2,710 (장 인덱스 16,492보다 적음) | 2,710, 표를 찾아가지 않음 |
| 시간 | 0.007초 | 0.002초 |
| 인덱스 크기 | 23.5MiB | 27.6MiB |
| 판정 | 맞음. 덜 읽음 | 맞음. 가장 덜 읽음 |

- 인덱스만 만들고 쿼리를 `DATE()` 그대로 두면 `(event_type, event_at)`를
  ref로 타지만 'buy' 항목 166,700개를 모두 보며 날짜를 하나씩 본다
  (0.023초). EXPLAIN ANALYZE의 `rows=2710`은 거른 뒤 값이다. 166,700은
  `SELECT COUNT(*) FROM events WHERE event_type = 'buy';`로 직접 센다
  (`ai_review.sql` 87행).

### 실행 계획을 보여 준 질문: 쿼리 ③

요청서: `prompts/doyun-explain-prompt.txt`(테이블 줄, 지금 인덱스,
쿼리, EXPLAIN·EXPLAIN ANALYZE 텍스트)

| | OpenAI `gpt-6.2-sol` | Google `gemini-3.8-flash` |
|---|---|---|
| 제안 요지 | `JOIN LATERAL (… ORDER BY event_at DESC LIMIT 1)` | `RANK()` 윈도우 함수(WITH) |
| 새 인덱스 | 없음(기존 `idx_events_player_at` 사용) | 없음 |
| 확인 1. 같은 답인가 | 같음 (13행, 행·값) | 같음 (13행, 행·값) |
| 확인 2. 읽은 행 수 | 플레이어마다 1,686개 × 13 = 21,918을 읽어 정렬 + 13 | 계획이 21,919행 쪽(`idx_events_player_at`)일 때 21,919를 읽어 정렬 / 갈리면 100만 행 전체 |
| AI 설명과 실제 | "하나 찾으면 바로 멈춘다" → 실제는 다 읽고 정렬(`Sort: … limit input to 1 row(s) per chunk`) | "약 2.1만 행을 한 번" → 계획이 21,919행 쪽(`idx_events_player_at`)으로 잡힐 때만 실제와 같음 |
| 시간 | 0.004초 | 0.063초 / 갈리면 약 1초 |
| 판정 | 맞음. 고치기 전(약 3,700만)보다 훨씬 덜 읽지만 설명은 틀림 | 맞음. 덜 읽지만 장의 고친 쿼리(613)보다 많음 |

## 포트폴리오에 더할 한 줄

(16장 포트폴리오 README에 옮긴다. 숫자는 위 표에서.)
