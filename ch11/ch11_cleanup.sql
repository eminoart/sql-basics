-- 11장에서 sandbox에 만든 것을 지운다(study 연결에서 실행).
-- sandbox 안에서도 이 장에서 만든 이름만 지운다.
-- 빈 sandbox DB는 남는다(0장에서 준 권한도 그대로).
-- 다시 실행해도 오류가 나지 않는다(IF EXISTS).
-- 예측: 오류 없음 / 실제: 영향 0행
USE sandbox;

-- 지우기 전에 무엇이 있는지 먼저 봅니다(뷰도 보입니다).
-- 예측: 4행 / 실제: 4행
SHOW TABLES;

-- 예측: 오류 없음 / 실제: 영향 0행
DROP VIEW IF EXISTS balance_by_type;

-- 외래 키가 가리키는 shop_customers보다 shop_orders를 먼저
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS shop_orders;

-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS shop_customers;

-- 4절에서 이미 지웠으면 경고만 납니다(Unknown table).
-- 예측: 오류 없음 / 실제: 영향 0행, 경고 1051
DROP TABLE IF EXISTS shop_order_items;

-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS accounts;

-- 남은 표: 이 장 것만 있었다면 0행
-- 예측: 0행 / 실제: 0행
SHOW TABLES;
