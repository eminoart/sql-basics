# 예제 데이터: 네 회사 DB

MySQL 8.4(utf8mb4)용 가상 데이터다. 모든 행은 생성 스크립트가
seed를 고정해 만들었다. 몇 번을 다시 만들어도 같은 데이터가 나온다.
실존 인물·회사·주민번호·계좌번호·전화번호는 들어 있지 않다.

| DB | 회사(가상) | 쓰는 곳 | 파일 |
|---|---|---|---|
| `shop` | 새싹마켓(온라인 쇼핑몰) | 1부 본문, 세린 | `shop.sql` |
| `bank` | 다온은행 | 지안(금융) | `bank.sql` |
| `game` | 별빛농장(모바일 농장 게임) | 도윤(게임) | `game.sql` |
| `civic` | 푸른시(가상 도시) | 하늘(공공) | `civic.sql` |

- `load_all.sql` = 네 파일을 이어 붙인 것. Workbench에서 열고 번개
  아이콘을 누르면 네 DB를 지우고 새로 만든다.
- `check_env.sql` = 서버 버전과 16개 표의 행 수 확인(0장).
- `reference_numbers.sql` = 장마다 되짚는 기준 숫자를 한 번에 보기.
  기대값은 `reference_numbers.tsv`.
- 모든 데이터 파일 첫 줄은 `SET NAMES utf8mb4;`다. 명령줄 `mysql`로
  불러올 때도 `--default-character-set=utf8mb4`를 붙인다(클라이언트
  기본 문자셋이 latin1이면 출력이 깨진다).
- 모든 줄은 80자 안이다. 값이 긴 행은 값 사이에서 줄을 나눴다.

## 표와 행 수

| DB | 표 | 한 행 | 행 수 |
|---|---|---|---|
| `shop` | `products` | 상품 1가지 | 40 |
| `shop` | `customers` | 고객 1명 | 200 |
| `shop` | `orders` | 주문 1건 | 2,003 |
| `shop` | `order_items` | 주문에 담긴 상품 1줄 | 3,467 |
| `bank` | `branches` | 지점 1곳 | 8 |
| `bank` | `customers` | 고객 1명 | 300 |
| `bank` | `accounts` | 계좌 1개 | 536 |
| `bank` | `transactions` | 거래 1건(이체는 2줄) | 5,068 |
| `game` | `players` | 플레이어 1명 | 600 |
| `game` | `logins` | 접속 1번 | 6,576 |
| `game` | `items` | 아이템 1가지 | 30 |
| `game` | `purchases` | 결제 1건 | 948 |
| `civic` | `regions` | 시·구·동 1곳 | 29 |
| `civic` | `population` | 동 1곳의 한 해 | 120 |
| `civic` | `complaint_types` | 민원 유형 1가지 | 8 |
| `civic` | `complaints` | 민원 1건 | 2,400 |

### 열 메모

- `shop.orders.customer_id`에는 외래 키가 없다. 고객 표에 없는 번호
  (901~903, 탈퇴 고객 등)의 주문이 섞여 있다.
- `shop.customers.grade`는 등급을 모르면 NULL.
- `shop.orders.total_amount`와 주문상품 합계(`quantity * unit_price`)가
  다른 주문이 5건 있다(검산용).
- `bank.transactions.amount`는 늘 양수, 방향은 `txn_type`(입금·출금·
  이체입금·이체출금). 이체는 두 줄이 같은 `transfer_id`로 묶인다.
  `balance_after`는 그 거래 뒤 잔액.
- `bank.accounts.interest_rate`는 입출금 계좌면 NULL,
  `closed_date`는 해지하지 않았으면 NULL.
- `game.logins.logout_at`은 비정상 종료면 NULL. 23:59:59·00:00:00
  같은 경계 시각과 자정을 넘는 접속이 있다.
- `civic.regions`는 시 → 구 → 동이 `parent_id`로 이어진다(시는 NULL).
- `civic.complaints.address`는 적는 방식이 제각각이고 NULL과 ''가
  섞여 있다. `processed_date`는 일부러 글자 열(VARCHAR(10))로 두었고
  미처리 민원은 NULL 또는 ''다.

## 장마다 되짚는 기준 숫자

`reference_numbers.sql`을 실행하면 아래 값이 그대로 나와야 한다.

| DB | 항목 | 값 | 주로 쓰는 장(예상) |
|---|---|---|---|
| `shop` | 주문 수 | 2,003 | 1장 |
| `shop` | 완료 주문 수 | 1,803 | 2장 |
| `shop` | 완료 매출 | 104,072,200 | 4장 |
| `shop` | 상태 구분 없는 금액 합계 | 114,096,300 | 4장 |
| `shop` | 취소 주문 수 | 141 | 2장 |
| `shop` | 환불 주문 수 | 59 | 2장 |
| `shop` | 11월 완료 주문 수 | 464 | 2·3장 |
| `shop` | 11월 완료 매출 | 25,572,400 | 4장 |
| `shop` | 쿠폰을 쓴 주문 수 | 588 | 4장 |
| `shop` | 주문한 고객 번호 수 | 191 | 4장 |
| `shop` | 주문이 없는 고객 수 | 12 | 5·6장 |
| `shop` | 고객 표에 없는 번호의 주문 수 | 8 | 5장 |
| `shop` | 등급이 NULL인 고객 수 | 5 | 2장 |
| `shop` | 고객 표와 JOIN한 완료 매출 | 103,507,700 | 5장 |
| `shop` | 주문상품 기준 완료 매출 | 104,066,200 | 5장 |
| `shop` | 주문상품과 JOIN해 부풀린 매출 | 219,815,200 | 5장 |
| `shop` | 금액이 안 맞는 주문 수 | 5 | 6장 |
| `shop` | 배송일이 있는 주문 수 | 1,836 | 4장 |
| `shop` | 가장 큰 주문 금액 | 408,500 | 4장 |
| `shop` | 가장 작은 주문 금액 | 6,900 | 4장 |
| `bank` | 계좌가 없는 고객 수 | 14 | 5장 |
| `bank` | 마감 잔액 합계 | 2,604,294,400 | 4장 |
| `bank` | 고객·계좌·거래를 이어 더한 잔액 | 13,636,208,500 | 5장 |
| `bank` | 이체 건수 | 274 | 11장 |
| `bank` | 해지 계좌 수 | 29 | 2장 |
| `bank` | 거래가 없는 계좌 수 | 107 | 6장 |
| `game` | 11월 접속 건수(정확한 범위) | 4,204 | 3·4장 |
| `game` | 11월 접속 건수(BETWEEN 날짜) | 4,045 | 3·4장 |
| `game` | 11월에 접속한 플레이어 수 | 536 | 4장 |
| `game` | 로그아웃 기록이 없는 접속 수 | 134 | 2장 |
| `game` | 결제 완료 매출 | 4,963,600 | 4장 |
| `game` | 결제한 플레이어 수(상태 무관, 환불 포함) | 213 | 4장 |
| `game` | 결제 완료한 플레이어 수 | 211 | 4장 |
| `civic` | 동 수 | 24 | 10장 |
| `civic` | 2026년 인구 합계 | 460,342 | 4·10장 |
| `civic` | 처리일이 NULL인 민원 수 | 183 | 2장 |
| `civic` | 처리일이 빈 문자열인 민원 수 | 38 | 2장 |
| `civic` | 주소가 NULL인 민원 수 | 109 | 2장 |
| `civic` | 주소가 빈 문자열인 민원 수 | 160 | 2장 |
| `civic` | 완료되지 않은 민원 수 | 221 | 4장 |

## 브라우저 실습용 작은 판 (`mini/`)

설치할 수 없는 PC용(0장 「설치할 수 없다면」). dbfiddle.uk에서
MySQL 8.4를 고르고, 스키마 칸에 한 도메인 파일을 통째로 붙여 넣는다.

- 표 이름·열은 전체 판과 같고, 행만 수십 개다. DB를 만드는 문장이
  없어 `shop.orders`처럼 DB 이름을 붙이지 않고 `orders`로 쓴다.
- 한 칸에 한 도메인만 넣는다(`customers` 표 이름이 겹친다).
- 축소판이라 기준 숫자가 본문과 다르다. 아래 축소판 기준표를 쓴다.
- dbfiddle에 넣은 SQL은 공개(CC0)되니 개인정보·회사 데이터를 넣지
  않는다.

| 파일 | 표별 행 수 |
|---|---|
| `mini/shop_mini.sql` | products 40, customers 41, orders 43, order_items 86 |
| `mini/bank_mini.sql` | branches 8, customers 12, accounts 14, transactions 58 |
| `mini/game_mini.sql` | players 30, logins 140, items 30, purchases 33 |
| `mini/civic_mini.sql` | regions 29, population 72, complaint_types 8, complaints 80 |

축소판 기준표(전체 판의 `reference_numbers.sql`과 같은 항목):

| 작은 판 | 항목 | 값 |
|---|---|---|
| `shop_mini` | 주문 수 | 43 |
| `shop_mini` | 완료 주문 수 | 37 |
| `shop_mini` | 완료 매출 | 2,379,100 |
| `shop_mini` | 상태 구분 없는 금액 합계 | 2,578,700 |
| `shop_mini` | 취소 주문 수 | 4 |
| `shop_mini` | 환불 주문 수 | 2 |
| `shop_mini` | 11월 완료 주문 수 | 13 |
| `shop_mini` | 11월 완료 매출 | 814,200 |
| `shop_mini` | 쿠폰을 쓴 주문 수 | 14 |
| `shop_mini` | 주문한 고객 번호 수 | 38 |
| `shop_mini` | 주문이 없는 고객 수 | 4 |
| `shop_mini` | 고객 표에 없는 번호의 주문 수 | 2 |
| `shop_mini` | 등급이 NULL인 고객 수 | 1 |
| `shop_mini` | 고객 표와 JOIN한 완료 매출 | 2,115,400 |
| `shop_mini` | 주문상품 기준 완료 매출 | 2,380,100 |
| `shop_mini` | 주문상품과 JOIN해 부풀린 매출 | 5,986,800 |
| `shop_mini` | 금액이 안 맞는 주문 수 | 1 |
| `shop_mini` | 배송일이 있는 주문 수 | 39 |
| `shop_mini` | 가장 큰 주문 금액 | 159,800 |
| `shop_mini` | 가장 작은 주문 금액 | 6,900 |
| `bank_mini` | 계좌가 없는 고객 수 | 1 |
| `bank_mini` | 마감 잔액 합계 | 56,582,700 |
| `bank_mini` | 고객·계좌·거래를 이어 더한 잔액 | 148,482,800 |
| `bank_mini` | 이체 건수 | 17 |
| `bank_mini` | 해지 계좌 수 | 1 |
| `bank_mini` | 거래가 없는 계좌 수 | 3 |
| `game_mini` | 11월 접속 건수(정확한 범위) | 140 |
| `game_mini` | 11월 접속 건수(BETWEEN 날짜) | 130 |
| `game_mini` | 11월에 접속한 플레이어 수 | 22 |
| `game_mini` | 로그아웃 기록이 없는 접속 수 | 4 |
| `game_mini` | 결제 완료 매출 | 150,000 |
| `game_mini` | 결제한 플레이어 수 | 9 |
| `civic_mini` | 동 수 | 24 |
| `civic_mini` | 2026년 인구 합계 | 460,342 |
| `civic_mini` | 처리일이 NULL인 민원 수 | 16 |
| `civic_mini` | 처리일이 빈 문자열인 민원 수 | 3 |
| `civic_mini` | 주소가 NULL인 민원 수 | 1 |
| `civic_mini` | 주소가 빈 문자열인 민원 수 | 5 |
| `civic_mini` | 완료되지 않은 민원 수 | 19 |

## Oracle 축소판 (`ch08/oracle_setup.sql`)

8장(2부)용. 새싹마켓 작은 판 4개 표 + 푸른시 `regions`·`population`
+ 다온은행 `branches`·`accounts`·`transactions`. 다온은행 `customers`는
새싹마켓 `customers`와 이름이 겹쳐 뺐다. 데이터는 `mini/`와 같다.

- `INSERT ALL … SELECT * FROM dual` 한 문장으로 표 하나를 넣는다
  (dbfiddle Oracle 칸은 칸 하나에 한 문장).
- 날짜는 `DATE '2026-07-01'`, 시각은 `TIMESTAMP '…'` 리터럴로 넣고
  열 형식은 DATE(시·분·초까지 담김).
- `DROP TABLE IF EXISTS`는 Oracle 23ai부터 된다.

Oracle AI Database 26ai Free(23.26.4.0.0)에서 `sqlplus`로 통째로
실행해 오류 없이 끝나는 것을 확인했다. 표별 행 수와 상태별 주문
합계가 MySQL `*_mini` 판과 같다.

| 표 | 행 수 |
|---|---|
| `products` | 40 |
| `customers` | 41 |
| `orders` | 43 |
| `order_items` | 86 |
| `regions` | 29 |
| `population` | 72 |
| `branches` | 8 |
| `accounts` | 14 |
| `transactions` | 58 |

## 17장 대용량 표

`ch17/make_events.sql`이 `game.events`를 만든다(0장에서는 만들지
않는다). 기본 100만 행, 첫 줄 근처의 `SET @rows = 100000;`으로 바꾸면
10만 행.
