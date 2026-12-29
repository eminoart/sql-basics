# 9장 모델 시트: 네 회사 ERD 읽기

9장 그림(네 회사 ERD)과 `ch09.sql` 3·4절 쿼리 결과를 보며 빈칸을
채웁니다. 답은 이 파일 맨 아래에 있습니다.

## 채우는 법

1. **엔터티**: 테이블 하나가 엔터티 하나입니다. 한국어 이름을 붙입니다.
2. **한 행(인스턴스)**: 이 테이블의 한 행이 무엇 하나인지 적습니다.
3. **주식별자**: 한 행을 하나로 가려내는 열. 열이 둘이면 복합입니다.
4. **본질/인조**: 업무에 원래 있는 값이면 본질, 일련번호를 새로 붙였으면
   인조입니다.
5. **관계**: 부모 1 : 자식 N. 부모 하나에 자식이 0개일 수 있으면
   '선택', 꼭 1개 이상이면 '필수'. 부모 키가 자식 주식별자의 일부면
   '식별', 아니면 '비식별'.

## 빈 시트

### 엔터티와 식별자

| DB | 테이블 | 엔터티 | 한 행(인스턴스) | 주식별자 | 단일/복합 | 본질/인조 |
|---|---|---|---|---|---|---|
| shop | customers | | | | | |
| shop | products | | | | | |
| shop | orders | | | | | |
| shop | order_items | | | | | |
| bank | branches | | | | | |
| bank | customers | | | | | |
| bank | accounts | | | | | |
| bank | transactions | | | | | |
| game | players | | | | | |
| game | items | | | | | |
| game | logins | | | | | |
| game | purchases | | | | | |
| civic | regions | | | | | |
| civic | population | | | | | |
| civic | complaint_types | | | | | |
| civic | complaints | | | | | |

### 관계

| DB | 부모 | 자식 | 잇는 열 | 카디널리티 | 부모 쪽 선택성 | 식별/비식별 | 외래 키 |
|---|---|---|---|---|---|---|---|
| shop | customers | orders | | | | | |
| shop | orders | order_items | | | | | |
| shop | products | order_items | | | | | |
| bank | branches | customers | | | | | |
| bank | branches | accounts | | | | | |
| bank | customers | accounts | | | | | |
| bank | accounts | transactions | | | | | |
| game | players | logins | | | | | |
| game | players | purchases | | | | | |
| game | items | purchases | | | | | |
| civic | regions | regions | | | | | |
| civic | regions | population | | | | | |
| civic | regions | complaints | | | | | |
| civic | complaint_types | complaints | | | | | |

### N:M 관계를 푼 테이블

| DB | 엔터티 둘 | 가운데 테이블 |
|---|---|---|
| shop | 주문, 상품 | |
| game | 플레이어, 아이템 | |

---

## 답

### 엔터티와 식별자

| DB | 테이블 | 엔터티 | 한 행(인스턴스) | 주식별자 | 단일/복합 | 본질/인조 |
|---|---|---|---|---|---|---|
| shop | customers | 고객 | 고객 1명 | customer_id | 단일 | 인조 |
| shop | products | 상품 | 상품 1가지 | product_id | 단일 | 인조 |
| shop | orders | 주문 | 주문 1건 | order_id | 단일 | 인조 |
| shop | order_items | 주문상품 | 주문에 담긴 상품 1줄 | order_item_id | 단일 | 인조 |
| bank | branches | 지점 | 지점 1곳 | branch_id | 단일 | 인조 |
| bank | customers | 고객 | 고객 1명 | customer_id | 단일 | 인조 |
| bank | accounts | 계좌 | 계좌 1개 | account_id | 단일 | 인조 |
| bank | transactions | 거래 | 거래 1건(이체는 2줄) | txn_id | 단일 | 인조 |
| game | players | 플레이어 | 플레이어 1명 | player_id | 단일 | 인조 |
| game | items | 아이템 | 아이템 1가지 | item_id | 단일 | 인조 |
| game | logins | 접속 | 접속 1번 | login_id | 단일 | 인조 |
| game | purchases | 결제 | 결제 1건 | purchase_id | 단일 | 인조 |
| civic | regions | 지역 | 시·구·동 1곳 | region_id | 단일 | 인조 |
| civic | population | 인구 | 동 1곳의 한 해 | region_id + year | 복합 | 본질(year)과 지역 번호 |
| civic | complaint_types | 민원 유형 | 민원 유형 1가지 | type_id | 단일 | 인조 |
| civic | complaints | 민원 | 민원 1건 | complaint_id | 단일 | 인조 |

- 기본 키 열은 17개, 테이블은 16개입니다. `population`만 열이 둘입니다
  (`ch09.sql` 4절 첫 쿼리).
- `order_items`는 `(order_id, product_id)`도 겹치는 짝이 없습니다(0행).
  주식별자로 고를 수 있었던 다른 후보, 곧 보조식별자 후보입니다.
- `population`의 `year`는 업무에 원래 있는 값입니다. `region_id`는
  `regions`에서 받아 온 번호라 그 자체는 인조식별자입니다. 시험에서
  '본질/인조'는 주로 단일 식별자를 두고 묻습니다.

### 관계

| DB | 부모 | 자식 | 잇는 열 | 카디널리티 | 부모 쪽 선택성 | 식별/비식별 | 외래 키 |
|---|---|---|---|---|---|---|---|
| shop | customers | orders | customer_id | 1:N | 선택(주문 없는 고객 12명) | 비식별 | **없음**(고객 표에 없는 번호의 주문 8건) |
| shop | orders | order_items | order_id | 1:N | 필수(주문마다 1~5줄) | 비식별 | 있음 |
| shop | products | order_items | product_id | 1:N | 선택(새 상품은 0줄. 이 데이터엔 0줄인 상품 없음, 37~162줄) | 비식별 | 있음 |
| bank | branches | customers | branch_id | 1:N | 선택(이 데이터엔 0명인 지점 없음) | 비식별 | 있음 |
| bank | branches | accounts | branch_id | 1:N | 선택(이 데이터엔 0개인 지점 없음) | 비식별 | 있음 |
| bank | customers | accounts | customer_id | 1:N | 선택(계좌 없는 고객 14명) | 비식별 | 있음 |
| bank | accounts | transactions | account_id | 1:N | 선택(거래 없는 계좌 107개) | 비식별 | 있음 |
| game | players | logins | player_id | 1:N | 선택(이 데이터엔 0번인 플레이어 없음) | 비식별 | 있음 |
| game | players | purchases | player_id | 1:N | 선택(결제 없는 플레이어 387명) | 비식별 | 있음 |
| game | items | purchases | item_id | 1:N | 선택(이 데이터엔 안 팔린 아이템 없음) | 비식별 | 있음 |
| civic | regions | regions | parent_id | 1:N(자기 자신) | 선택(동은 아래가 없음). 자식 쪽도 선택(시는 parent_id가 NULL) | 비식별 | 있음 |
| civic | regions | population | region_id | 1:N | 선택(시·구 5곳은 인구 행 없음) | **식별** | 있음 |
| civic | regions | complaints | region_id | 1:N | 선택(민원 없는 지역 5곳). 자식 쪽도 선택(지역 모르는 민원 269건, NULL) | 비식별 | 있음 |
| civic | complaint_types | complaints | type_id | 1:N | 선택(이 데이터엔 0건인 유형 없음) | 비식별 | 있음 |

- 외래 키는 13개입니다(`ch09.sql` 3절 첫 쿼리). 관계는 14개 — 새싹마켓
  고객–주문은 관계지만 외래 키가 없습니다(5장).
- '부모 쪽 선택성'에서 "이 데이터엔 0인 부모 없음"은 데이터가 그렇다는
  뜻입니다. 새 지점·새 아이템은 처음엔 자식이 0개라 설계로는 선택으로
  봤습니다. 데이터는 지금 맞은 것을 보여 줄 뿐, 규칙은 업무가 정합니다.
- 식별 관계는 `population` 하나입니다. 부모 키 `region_id`가 자식의
  주식별자 `(region_id, year)` 안에 들어 있습니다.

### N:M 관계를 푼 테이블

| DB | 엔터티 둘 | 가운데 테이블 |
|---|---|---|
| shop | 주문, 상품 | order_items (주문 한 건에 상품 최대 5가지, 상품 하나가 주문 최대 162건) |
| game | 플레이어, 아이템 | purchases |
