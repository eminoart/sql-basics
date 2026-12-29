# 13장 자체 코테 문제 여섯 개

이 책이 네 도메인 데이터로 새로 만든 문제입니다. 코테 플랫폼의 문제를
옮기지 않았고, 유형만 프로그래머스 SQL 고득점 Kit 카테고리에 맞췄습니다.

- DBMS: MySQL 8.4(0장에서 불러온 `shop`·`bank`·`game`·`civic`).
- 문제마다 출력 명세(열 이름·순서, 형식, 정렬, 빈 값)를 따릅니다.
  채점기는 값만 보지 않습니다. 열 이름과 순서, 행 수, 행의 순서, 값의
  글자(날짜 모양, 소수 자릿수, 빈 값 표시)까지 한 글자씩 대 봐서
  모두 같아야 통과입니다. 그래서 문제는 출력 명세부터 읽습니다.
- 출력 예시는 정답 결과의 앞 몇 행을 그대로 옮긴 것입니다.
- 풀이는 `ch13.sql`, 제출 전 확인은 `checklist.md`(채점 실패
  점검표)에 있습니다. 문제를
  다 풀기 전에는 열지 않습니다.

---

## 문제 13-1. 고레벨 플레이어의 마지막 접속일

별빛농장(`game`) · 비슷한 유형: 프로그래머스 Kit String, Date 카테고리

### 문제 설명

별빛농장 운영팀이 레벨 20 이상 플레이어가 최근에 언제 들어왔는지
보려고 합니다. 레벨이 20 이상인 플레이어마다 마지막으로 접속한 날짜를
조회하는 SQL을 작성합니다.

### 테이블

`players`(플레이어 1명이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `player_id` | INT | 없음 | 플레이어 번호(기본 키) |
| `nickname` | VARCHAR(30) | 없음 | 닉네임 |
| `joined_at` | DATETIME | 없음 | 가입 시각 |
| `platform` | VARCHAR(10) | 없음 | `Android`·`iOS`·`PC` |
| `level` | INT | 없음 | 레벨 |
| `exp` | INT | 없음 | 누적 경험치 |

`logins`(접속 1번이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `login_id` | INT | 없음 | 접속 번호(기본 키) |
| `player_id` | INT | 없음 | 플레이어 번호 |
| `login_at` | DATETIME | 없음 | 접속 시각 |
| `logout_at` | DATETIME | NULL 있음 | 종료 시각(비정상 종료면 NULL) |

### 출력 명세

- 열(이 순서대로): `player_id`, `nickname`, `last_login_date`
- `last_login_date`: 그 플레이어의 `login_at` 가운데 가장 늦은 것의
  날짜. `YYYY-MM-DD` 모양(예: `2026-11-05`)
- 정렬: `last_login_date` 최근 날짜부터, 날짜가 같으면 `player_id`
  작은 것부터
- 접속 기록이 없는 플레이어는 출력하지 않습니다.

### 출력 예시(앞 2행)

| player_id | nickname | last_login_date |
|---|---|---|
| 10 | 씩씩한병아리30 | 2026-11-30 |
| 30 | 조용한토끼70 | 2026-11-30 |

---

## 문제 13-2. 11월 30일 완료 주문

새싹마켓(`shop`) · 비슷한 유형: 프로그래머스 Kit SELECT 카테고리

### 문제 설명

새싹마켓 정산 담당자가 2026년 11월 30일 주문 가운데 완료된 주문의
결제 금액과 주문한 고객, 결제 수단을 확인하려고 합니다. 이 주문들을
조회하는 SQL을 작성합니다.

### 테이블

`orders`(주문 1건이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `order_id` | INT | 없음 | 주문 번호(기본 키) |
| `customer_id` | INT | 없음 | 고객 번호 |
| `order_date` | DATE | 없음 | 주문 날짜 |
| `status` | VARCHAR(10) | 없음 | `완료`·`취소`·`환불` |
| `pay_method` | VARCHAR(10) | 없음 | 결제 수단 |
| `coupon_code` | VARCHAR(20) | NULL 있음 | 쿠폰 코드(안 쓰면 NULL) |
| `total_amount` | INT | 없음 | 결제 금액(원) |
| `delivered_date` | DATE | NULL 있음 | 배송 완료 날짜 |

### 출력 명세

- 열(이 순서대로): `order_id`, `customer_id`, `pay_method`,
  `total_amount`
- 정렬: `total_amount` 큰 것부터, 같으면 `order_id` 작은 것부터

### 출력 예시(앞 2행)

| order_id | customer_id | pay_method | total_amount |
|---|---|---|---|
| 12000 | 113 | 카드 | 124400 |
| 11996 | 166 | 카드 | 84800 |

---

## 문제 13-3. 상품 종류별 잔액

다온은행(`bank`) · 비슷한 유형: 프로그래머스 Kit SUM, MAX, MIN 카테고리

### 문제 설명

다온은행 상품팀이 해지하지 않은 계좌를 상품 종류별로 모아 계좌 수와
가장 큰 잔액, 평균 잔액을 보려고 합니다. 이 값을 조회하는 SQL을
작성합니다.

### 테이블

`accounts`(계좌 1개가 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `account_id` | INT | 없음 | 계좌 번호(기본 키) |
| `customer_id` | INT | 없음 | 고객 번호 |
| `branch_id` | INT | 없음 | 계좌를 연 지점 |
| `product_type` | VARCHAR(10) | 없음 | `입출금`·`적금`·`예금` |
| `interest_rate` | DECIMAL(4,2) | NULL 있음 | 금리(입출금은 NULL) |
| `opened_date` | DATE | 없음 | 개설 날짜 |
| `closed_date` | DATE | NULL 있음 | 해지 날짜(해지 안 했으면 NULL) |
| `balance` | BIGINT | 없음 | 2026-11-30 마감 잔액(원) |

### 출력 명세

- 열(이 순서대로): `product_type`, `account_count`, `max_balance`,
  `avg_balance`
- `avg_balance`: 평균 잔액을 소수 첫째 자리에서 반올림한 값
- 정렬: `account_count` 큰 것부터

---

## 문제 13-4. 경기 고객의 11월 완료 매출

새싹마켓(`shop`) · 비슷한 유형: 프로그래머스 Kit GROUP BY 카테고리

### 문제 설명

새싹마켓 마케팅팀이 경기 지역 고객 가운데 2026년 11월 완료 주문 금액의
합이 200,000원 이상인 고객을 찾으려고 합니다. 이 고객들의 이름과 완료
주문 수, 완료 주문 금액 합계를 조회하는 SQL을 작성합니다.

### 테이블

`customers`(고객 1명이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `customer_id` | INT | 없음 | 고객 번호(기본 키) |
| `name` | VARCHAR(20) | 없음 | 고객 이름(같은 이름이 있을 수 있음) |
| `grade` | VARCHAR(10) | NULL 있음 | 등급(모르면 NULL) |
| `city` | VARCHAR(10) | 없음 | 지역(`서울`·`경기` 등) |
| `join_date` | DATE | 없음 | 가입 날짜 |

`orders`: 문제 13-2와 같습니다.

### 출력 명세

- 고객 한 명이 한 행입니다.
- 열(이 순서대로): `name`, `order_count`, `total_sales`
- `order_count`는 완료 주문 수, `total_sales`는 완료 주문
  `total_amount`의 합
- 정렬: `total_sales` 큰 것부터, 같으면 `name` 가나다순

### 출력 예시(앞 2행)

| name | order_count | total_sales |
|---|---|---|
| 임유우 | 13 | 660300 |
| 조태현 | 6 | 452400 |

---

## 문제 13-5. 도로·교통 앱 민원의 처리일

푸른시(`civic`) · 비슷한 유형: 프로그래머스 Kit IS NULL 카테고리

### 문제 설명

푸른시 교통과가 2026년 11월에 앱으로 접수된 도로·교통 민원(유형 번호
`type_id` 1)의 처리 상황을 보려고 합니다. 이 민원들의 번호, 접수일, 상태,
처리일을 조회하는 SQL을 작성합니다.

### 테이블

`complaints`(민원 1건이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `complaint_id` | INT | 없음 | 민원 번호(기본 키) |
| `received_at` | DATETIME | 없음 | 접수 시각 |
| `type_id` | INT | 없음 | 민원 유형 번호(1 = 도로·교통) |
| `region_id` | INT | NULL 있음 | 동 번호(모르면 NULL) |
| `address` | VARCHAR(100) | NULL 있음 | 주소(적는 방식이 제각각) |
| `channel` | VARCHAR(10) | 없음 | `방문`·`전화`·`인터넷`·`앱` |
| `status` | VARCHAR(10) | 없음 | `접수`·`처리중`·`완료` |
| `processed_date` | VARCHAR(10) | NULL 있음 | 처리일 글자(`YYYY-MM-DD`). 처리하지 않았으면 NULL 또는 빈 문자열 `''` |

### 출력 명세

- 열(이 순서대로): `complaint_id`, `received_date`, `status`,
  `processed_date`
- `received_date`: `received_at`의 날짜, `YYYY-MM-DD` 모양
- `processed_date`: 처리일이 없으면 `미처리`를 출력
- 정렬: `complaint_id` 작은 것부터

### 출력 예시(앞 1행)

| complaint_id | received_date | status | processed_date |
|---|---|---|---|
| 2196 | 2026-11-02 | 접수 | 미처리 |

---

## 문제 13-6. 장식 아이템을 산 PC 플레이어

별빛농장(`game`) · 비슷한 유형: 프로그래머스 Kit JOIN 카테고리

### 문제 설명

별빛농장 PC판 담당자가 장식 아이템을 한 번이라도 결제 완료한 PC
플레이어 목록을 보려고 합니다. 이 플레이어들의 번호와 닉네임을 조회하는
SQL을 작성합니다.

### 테이블

`players`: 문제 13-1과 같습니다.

`purchases`(결제 1건이 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `purchase_id` | INT | 없음 | 결제 번호(기본 키) |
| `player_id` | INT | 없음 | 플레이어 번호 |
| `item_id` | INT | 없음 | 아이템 번호 |
| `purchased_at` | DATETIME | 없음 | 결제 시각 |
| `quantity` | INT | 없음 | 수량 |
| `amount` | INT | 없음 | 결제 금액(원) |
| `status` | VARCHAR(10) | 없음 | `완료`·`환불` |

`items`(아이템 1가지가 한 행)

| 열 | 자료형 | 빈 값 | 설명 |
|---|---|---|---|
| `item_id` | INT | 없음 | 아이템 번호(기본 키) |
| `item_name` | VARCHAR(30) | 없음 | 아이템 이름 |
| `category` | VARCHAR(10) | 없음 | `씨앗`·`도구`·`장식`·`패키지`·`재화` |
| `price` | INT | 없음 | 가격(원) |

### 출력 명세

- 열(이 순서대로): `player_id`, `nickname`
- 플레이어 한 명이 한 행입니다.
- 정렬: `player_id` 작은 것부터

### 출력 예시(앞 2행)

| player_id | nickname |
|---|---|
| 31 | 반짝이는토끼94 |
| 37 | 수줍은양10 |
