# ch05 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T01:30)
- 프롬프트(본문 상자와 같음):

```prompt
새싹마켓 상품 분류별 완료 매출을 구해 줘.
테이블: orders(order_id, customer_id, order_date, status, pay_method, coupon_code, total_amount, delivered_date), order_items(order_item_id, order_id, product_id, quantity, unit_price), products(product_id, product_name, category, price)
```

## OpenAI — 모델 `gpt-6.2-sol`

완료된 주문의 상품별 판매액(`quantity × unit_price`)을 합산하면 상품 분류별 매출을 구할 수 있습니다. 아래 쿼리는 완료 상태가 `'completed'`라고 가정합니다.

```sql
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS completed_sales
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY p.category
ORDER BY completed_sales DESC;
```

실제 완료 상태값이 다르면 `'completed'`를 바꿔 주세요. 이 쿼리는 주문 당시 상품 단가를 기준으로 집계하며, 주문 전체에 적용된 쿠폰 할인은 분류별 매출에 배분하지 않습니다.

## Google Gemini — 모델 `gemini-3.8-flash`

새싹마켓의 **상품 분류(카테고리)별 완료 매출**을 구하는 SQL 쿼리입니다.

주문 품목 단위의 금액(`quantity * unit_price`)을 계산하여 상품의 카테고리별로 합산하고, 주문 상태(`status`)가 완료된 건만 필터링합니다.

```sql
SELECT 
    p.category AS 상품분류,
    SUM(oi.quantity * oi.unit_price) AS 완료매출,
    COUNT(DISTINCT o.order_id) AS 주문건수,
    SUM(oi.quantity) AS 판매수량
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
JOIN orders o 
    ON oi.order_id = o.order_id
WHERE o.status IN ('배송완료', '구매확정') -- 실제 DB에 저장된 완료 상태값으로 변경해 주세요. (예: 'COMPLETED')
GROUP BY p.category
ORDER BY 완료매출 DESC;
```

---

### 💡 참고 사항
1. **완료 상태 기준 (`WHERE o.status`)**:
   * 실제 데이터베이스에 저장된 값에 따라 `'배송완료'`, `'구매확정'`, `'주문완료'`, 혹은 영문 `'COMPLETED'` 등으로 알맞게 수정하여 사용하세요.
   * 필요에 따라 `AND o.delivered_date IS NOT NULL` 조건을 추가하셔도 좋습니다.

2. **매출 계산 기준**:
   * 한 주문에 여러 카테고리의 상품이 포함될 수 있으므로, `orders` 테이블의 `total_amount` 대신 **`order_items`의 `quantity * unit_price`**를 사용해야 카테고리별 매출이 정확하게 집계됩니다.
   * 만약 전체 주문 단위 쿠폰(`coupon_code`)으로 인한 할인액을 카테고리별로 안분해야 하는 비즈니스 로직이 있다면 추가 계산식이 필요할 수 있습니다.
