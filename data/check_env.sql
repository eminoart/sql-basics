SET NAMES utf8mb4;
-- 0장 실습 환경 확인: 서버 버전과 네 DB의 표별 행 수
-- Workbench에서 이 파일을 열고 번개 아이콘(전체 실행)을 누른다.
-- Workbench: Result #3 탭의 result 열이 모두 OK면 끝.

SELECT VERSION() AS mysql_version;

SELECT db_name, table_name, row_count, expected,
       CASE WHEN row_count = expected THEN 'OK'
            ELSE '다름' END AS result
FROM (
  SELECT 'shop' AS db_name, 'products' AS table_name,
         COUNT(*) AS row_count, 40 AS expected
  FROM shop.products
  UNION ALL
  SELECT 'shop', 'customers', COUNT(*), 200
  FROM shop.customers
  UNION ALL
  SELECT 'shop', 'orders', COUNT(*), 2003
  FROM shop.orders
  UNION ALL
  SELECT 'shop', 'order_items', COUNT(*), 3467
  FROM shop.order_items
  UNION ALL
  SELECT 'bank', 'branches', COUNT(*), 8
  FROM bank.branches
  UNION ALL
  SELECT 'bank', 'customers', COUNT(*), 300
  FROM bank.customers
  UNION ALL
  SELECT 'bank', 'accounts', COUNT(*), 536
  FROM bank.accounts
  UNION ALL
  SELECT 'bank', 'transactions', COUNT(*), 5068
  FROM bank.transactions
  UNION ALL
  SELECT 'game', 'players', COUNT(*), 600
  FROM game.players
  UNION ALL
  SELECT 'game', 'logins', COUNT(*), 6576
  FROM game.logins
  UNION ALL
  SELECT 'game', 'items', COUNT(*), 30
  FROM game.items
  UNION ALL
  SELECT 'game', 'purchases', COUNT(*), 948
  FROM game.purchases
  UNION ALL
  SELECT 'civic', 'regions', COUNT(*), 29
  FROM civic.regions
  UNION ALL
  SELECT 'civic', 'population', COUNT(*), 120
  FROM civic.population
  UNION ALL
  SELECT 'civic', 'complaint_types', COUNT(*), 8
  FROM civic.complaint_types
  UNION ALL
  SELECT 'civic', 'complaints', COUNT(*), 2400
  FROM civic.complaints
) AS t;
