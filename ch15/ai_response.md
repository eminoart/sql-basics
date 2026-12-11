# ch15 세린의 한 줄 질문과 요청서: 실제 AI 응답 원문

- 받은 날: 2026-12-11 (UTC 2026-12-11T01:34:06.008932+00:00)
  고르지 않음). API 키는 프록시가 넣었어요.
  프롬프트는 세린의 한 줄 질문과 `테이블: 이름(열, …)` 줄뿐이에요
  (한 행의 뜻·조건·출력 명세 없음).
- 호출 기록: `prompts/serin-coupon-prompt.txt`(요청),
  `prompts/serin-coupon.json`(요청·응답·모델·시각).
- 검산(MySQL 8.4.13, 0장 데이터 `shop`): 두 응답의 SQL을 고치지 않고
  `ai_openai.sql`·`ai_gemini.sql`에 옮겨 실행했어요.
  - OpenAI: `34546000` 한 값. 쿼리에 주문 상태 조건이 없고, 설명 끝에
    "이 쿼리는 주문 상태를 구분하지 않습니다"라고 스스로 적었어요.
  - Gemini 응답 1: `588 | 34546000`. `status NOT IN ('CANCELLED',
    'REFUNDED')`를 넣었지만 이 데이터의 상태 값은 `완료`·`취소`·`환불`
    이라 이 조건에 걸리는 주문이 0건이에요(`verify.sql` 행 수 1c).
    그래서 OpenAI와 같은 숫자가 나왔어요.
  - Gemini 응답 2(쿠폰별): 4행, 네 쿠폰 합이 588건·34,546,000원.
  - 기준(완료만): 539건·31,548,500원. 섞인 것: 취소 30건·1,782,200원,
    환불 19건·1,215,300원(`verify.sql` 행 수 1b).
  - 두 응답 모두 `orders`만 썼어요(주문상품과 잇지 않음). 그래서 합계가
    부풀지는 않았어요(`verify.sql` 중복).

```prompt
MySQL 8.4에서 쿠폰 쓴 주문의 매출을 구하는 SQL 짜 줘.

테이블:
orders(order_id, customer_id, order_date, status, pay_method, coupon_code, total_amount, delivered_date)
order_items(order_item_id, order_id, product_id, quantity, unit_price)
products(product_id, product_name, category, price)
```

## OpenAI — 모델 `gpt-6.2-sol`

쿠폰을 사용한 주문의 총매출은 `orders` 테이블에서 `total_amount`를 합산하면 됩니다. `total_amount`가 쿠폰 할인 적용 후 주문 금액이라고 가정합니다.

```sql
SELECT COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE coupon_code IS NOT NULL
  AND TRIM(coupon_code) <> '';
```

`NULL`이거나 비어 있는 쿠폰 코드는 제외하고, 해당 주문이 없으면 `0`을 반환합니다. 주문 단위 금액을 합산하므로 `order_items`나 `products`를 조인할 필요가 없습니다.

이 쿼리는 주문 상태를 구분하지 않습니다. 취소·환불 주문을 매출에서 빼려면 실제 `status` 값에 맞춰 매출로 인정하는 상태만 포함하세요.

## Google Gemini — 모델 `gemini-3.8-flash`

쿠폰을 사용한 주문의 매출을 구하는 가장 기본적이고 실무적인 쿼리입니다.

매출은 실제 결제 금액인 `orders` 테이블의 `total_amount`를 기준으로 계산하며, 취소/환불된 주문을 제외하는 것이 일반적입니다.

---

### 1. 쿠폰 적용 주문의 전체 매출 합계

```sql
SELECT 
    COUNT(order_id)       AS coupon_order_count, -- 쿠폰 사용 주문 건수
    SUM(total_amount)     AS total_sales         -- 총 매출
FROM 
    orders
WHERE 
    coupon_code IS NOT NULL 
    AND coupon_code != ''
    -- 취소/환불 주문 제외 (상태값은 실제 사용하는 코드에 맞게 수정하세요)
    AND status NOT IN ('CANCELLED', 'REFUNDED');
```

---

### 2. 쿠폰 코드별 매출 집계 (통계용)

어떤 쿠폰이 얼마의 매출을 냈는지 확인하고 싶을 때 사용합니다.

```sql
SELECT 
    coupon_code,
    COUNT(order_id)   AS order_count,
    SUM(total_amount) AS total_sales,
    AVG(total_amount) AS avg_order_value -- 객단가
FROM 
    orders
WHERE 
    coupon_code IS NOT NULL 
    AND coupon_code != ''
    AND status NOT IN ('CANCELLED', 'REFUNDED')
GROUP BY 
    coupon_code
ORDER BY 
    total_sales DESC;
```

---

### 💡 참고 사항 (비즈니스 로직 확인 필요)

1. **`total_amount`의 의미:**
   * `total_amount`가 **'쿠폰 할인이 이미 적용된 최종 결제 금액'**이라면 위 쿼리가 맞습니다.
   * 만약 **'할인 전 원래 상품 금액'** 기준의 매출을 구해야 한다면 `order_items` 테이블과 조인하여 `SUM(quantity * unit_price)`로 계산해야 합니다.
2. **`status` 조건:**
   * 결제 완료(`COMPLETED`, `PAID`) 또는 배송 완료(`DELIVERED`)된 정상 주문만 집계하도록 `status` 조건을 프로젝트의 상태값에 맞춰 수정해 주세요.

---

# v2: 요청서로 다시 물은 응답 원문

- 받은 날: 2026-12-11 (UTC 2026-12-11T04:18:25.228035+00:00)
- 프롬프트: `prompts/serin-coupon-v2-prompt.txt`(`prompt_template.md`
  '채운 예'와 같은 글). 호출 기록은 `prompts/serin-coupon-v2.json`.
- 검산(같은 환경, `ai_openai_v2.sql`·`ai_gemini_v2.sql`, `verify_v2.sql`):
  - 두 응답 모두 `539 | 31548500`. 기준(완료만), 고친 쿼리
    `fixed.sql`과 같아요.
  - 두 쿼리의 차이는 빈 쿠폰을 거르는 줄 하나예요. OpenAI는
    `CHAR_LENGTH(coupon_code) > 0`, Gemini는 `coupon_code <> ''`.
    이 데이터에서는 셋(길이·`<> ''`·`TRIM`) 모두 588건으로 같아요
    (`verify_v2.sql` 4).
  - 작은 검증용 데이터(`mini.sql`)에서도 둘 다 `3 | 75000`(손으로 센
    정답과 같음).

```prompt
MySQL 8.4에서 실행할 SQL을 짜 줘. 아래 요청서대로 짜 줘.

[테이블 구조]
테이블: orders(order_id, customer_id, order_date, status, pay_method, coupon_code, total_amount, delivered_date)
테이블: order_items(order_item_id, order_id, product_id, quantity, unit_price)
테이블: products(product_id, product_name, category, price)

[한 행의 뜻]
- orders: 주문 1건이 한 행이야. total_amount는 그 주문의 결제 금액이야.
- order_items: 주문에 담긴 상품 1줄이 한 행이야. 주문 하나에 여러 줄이 있을 수 있어.
- products: 상품 1가지가 한 행이야.

[질문]
쿠폰을 쓴 주문은 몇 건이고, 그 주문들의 매출은 얼마야?

[조건]
- 쿠폰을 쓰지 않은 주문은 coupon_code가 NULL이야. 빈 글자('')도 쿠폰을 쓰지 않은 것으로 봐.
- status에 들어 있는 값은 '완료', '취소', '환불' 세 가지야. 매출은 '완료'인 주문만 세.
- 기간은 정하지 않아(모든 주문).
- 금액은 orders.total_amount를 써.

[출력 명세]
- 열(이 순서대로): coupon_orders, coupon_sales
- coupon_orders: 조건에 맞는 주문 수
- coupon_sales: 그 주문들의 total_amount 합
- 결과는 1행

[DBMS·버전]
MySQL 8.4
```

## OpenAI — 모델 `gpt-6.2-sol`

```sql
SELECT
    COUNT(*) AS coupon_orders,
    COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND CHAR_LENGTH(coupon_code) > 0;
```

쿠폰을 사용한 완료 주문만 집계합니다. `orders`에서 바로 집계하므로 상품 줄 수에 따라 주문이나 매출이 중복 계산되지 않습니다. 조건에 맞는 주문이 없으면 두 열 모두 `0`인 한 행을 반환합니다.

## Google Gemini — 모델 `gemini-3.8-flash`

요청하신 조건에 맞추어 작성한 MySQL 8.4용 SQL 쿼리입니다.

```sql
SELECT 
    COUNT(*) AS coupon_orders,
    COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND coupon_code <> '';
```

### [설명]
- **`WHERE status = '완료'`**: '완료' 상태인 주문만 필터링합니다.
- **`coupon_code IS NOT NULL AND coupon_code <> ''`**: `NULL`이거나 빈 문자열(`''`)인 경우를 제외하여 쿠폰을 사용한 주문만 집계합니다.
- **`COUNT(*)`**: 조건에 해당하는 주문 건수를 구합니다 (`coupon_orders`).
- **`COALESCE(SUM(total_amount), 0)`**: 조건에 맞는 주문의 결제 금액 합계를 구하며, 대상 데이터가 없을 경우 `NULL` 대신 `0`을 반환합니다 (`coupon_sales`).
