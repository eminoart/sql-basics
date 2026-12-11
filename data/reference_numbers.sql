SET NAMES utf8mb4;
-- 기준 숫자 한 번에 보기: 장마다 되짚는 검산값
-- 결과가 README의 기준표와 같으면 데이터가 제대로 들어온 것이다.

SELECT 'shop' AS db_name, '주문 수' AS item,
       COUNT(*) AS value FROM shop.orders
UNION ALL SELECT 'shop', '완료 주문 수', COUNT(*)
  FROM shop.orders WHERE status = '완료'
UNION ALL SELECT 'shop', '완료 매출', SUM(total_amount)
  FROM shop.orders WHERE status = '완료'
UNION ALL SELECT 'shop', '상태 구분 없는 금액 합계', SUM(total_amount)
  FROM shop.orders
UNION ALL SELECT 'shop', '취소 주문 수', COUNT(*)
  FROM shop.orders WHERE status = '취소'
UNION ALL SELECT 'shop', '환불 주문 수', COUNT(*)
  FROM shop.orders WHERE status = '환불'
UNION ALL SELECT 'shop', '11월 완료 주문 수', COUNT(*)
  FROM shop.orders
  WHERE status = '완료' AND order_date >= '2026-11-01'
UNION ALL SELECT 'shop', '11월 완료 매출', SUM(total_amount)
  FROM shop.orders
  WHERE status = '완료' AND order_date >= '2026-11-01'
UNION ALL SELECT 'shop', '쿠폰을 쓴 주문 수', COUNT(coupon_code)
  FROM shop.orders
UNION ALL SELECT 'shop', '주문한 고객 번호 수', COUNT(DISTINCT customer_id)
  FROM shop.orders
UNION ALL SELECT 'shop', '주문이 없는 고객 수', COUNT(*)
  FROM shop.customers c
  WHERE NOT EXISTS (SELECT 1 FROM shop.orders o
                    WHERE o.customer_id = c.customer_id)
UNION ALL SELECT 'shop', '고객 표에 없는 번호의 주문 수', COUNT(*)
  FROM shop.orders o
  WHERE NOT EXISTS (SELECT 1 FROM shop.customers c
                    WHERE c.customer_id = o.customer_id)
UNION ALL SELECT 'shop', '등급이 NULL인 고객 수', COUNT(*)
  FROM shop.customers WHERE grade IS NULL
UNION ALL SELECT 'shop', '고객 표와 JOIN한 완료 매출',
       SUM(o.total_amount)
  FROM shop.orders o
  JOIN shop.customers c ON c.customer_id = o.customer_id
  WHERE o.status = '완료'
UNION ALL SELECT 'shop', '주문상품 기준 완료 매출',
       SUM(i.quantity * i.unit_price)
  FROM shop.orders o
  JOIN shop.order_items i ON i.order_id = o.order_id
  WHERE o.status = '완료'
UNION ALL SELECT 'shop', '주문상품과 JOIN해 부풀린 매출',
       SUM(o.total_amount)
  FROM shop.orders o
  JOIN shop.order_items i ON i.order_id = o.order_id
  WHERE o.status = '완료'
UNION ALL SELECT 'shop', '금액이 안 맞는 주문 수', COUNT(*)
  FROM (SELECT o.order_id
        FROM shop.orders o
        JOIN shop.order_items i ON i.order_id = o.order_id
        GROUP BY o.order_id, o.total_amount
        HAVING o.total_amount <> SUM(i.quantity * i.unit_price)) AS d
UNION ALL SELECT 'shop', '배송일이 있는 주문 수', COUNT(delivered_date)
  FROM shop.orders
UNION ALL SELECT 'shop', '가장 큰 주문 금액', MAX(total_amount)
  FROM shop.orders
UNION ALL SELECT 'shop', '가장 작은 주문 금액', MIN(total_amount)
  FROM shop.orders
UNION ALL SELECT 'bank', '계좌가 없는 고객 수', COUNT(*)
  FROM bank.customers c
  WHERE NOT EXISTS (SELECT 1 FROM bank.accounts a
                    WHERE a.customer_id = c.customer_id)
UNION ALL SELECT 'bank', '마감 잔액 합계', SUM(balance)
  FROM bank.accounts
UNION ALL SELECT 'bank', '고객·계좌·거래를 이어 더한 잔액',
       SUM(a.balance)
  FROM bank.customers c
  JOIN bank.accounts a ON a.customer_id = c.customer_id
  JOIN bank.transactions t ON t.account_id = a.account_id
UNION ALL SELECT 'bank', '이체 건수', COUNT(DISTINCT transfer_id)
  FROM bank.transactions
UNION ALL SELECT 'bank', '해지 계좌 수', COUNT(closed_date)
  FROM bank.accounts
UNION ALL SELECT 'bank', '거래가 없는 계좌 수', COUNT(*)
  FROM bank.accounts a
  WHERE NOT EXISTS (SELECT 1 FROM bank.transactions t
                    WHERE t.account_id = a.account_id)
UNION ALL SELECT 'game', '11월 접속 건수(정확한 범위)', COUNT(*)
  FROM game.logins
  WHERE login_at >= '2026-11-01' AND login_at < '2026-12-01'
UNION ALL SELECT 'game', '11월 접속 건수(BETWEEN 날짜)', COUNT(*)
  FROM game.logins
  WHERE login_at BETWEEN '2026-11-01' AND '2026-11-30'
UNION ALL SELECT 'game', '11월에 접속한 플레이어 수',
       COUNT(DISTINCT player_id)
  FROM game.logins
  WHERE login_at >= '2026-11-01' AND login_at < '2026-12-01'
UNION ALL SELECT 'game', '로그아웃 기록이 없는 접속 수', COUNT(*)
  FROM game.logins WHERE logout_at IS NULL
UNION ALL SELECT 'game', '결제 완료 매출', SUM(amount)
  FROM game.purchases WHERE status = '완료'
UNION ALL SELECT 'game', '결제한 플레이어 수', COUNT(DISTINCT player_id)
  FROM game.purchases
UNION ALL SELECT 'civic', '동 수', COUNT(*)
  FROM civic.regions WHERE region_level = '동'
UNION ALL SELECT 'civic', '2026년 인구 합계', SUM(population)
  FROM civic.population WHERE year = 2026
UNION ALL SELECT 'civic', '처리일이 NULL인 민원 수', COUNT(*)
  FROM civic.complaints WHERE processed_date IS NULL
UNION ALL SELECT 'civic', '처리일이 빈 문자열인 민원 수', COUNT(*)
  FROM civic.complaints WHERE processed_date = ''
UNION ALL SELECT 'civic', '주소가 NULL인 민원 수', COUNT(*)
  FROM civic.complaints WHERE address IS NULL
UNION ALL SELECT 'civic', '주소가 빈 문자열인 민원 수', COUNT(*)
  FROM civic.complaints WHERE address = ''
UNION ALL SELECT 'civic', '완료되지 않은 민원 수', COUNT(*)
  FROM civic.complaints WHERE status <> '완료';
