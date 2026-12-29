SET NAMES utf8mb4;
-- 2장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.
USE shop;

-- 문제 1. NOT은 AND보다, AND는 OR보다 먼저 묶입니다.
-- 상품 40가지 가운데 의류 9가지, 3만 원 이상 의류 5가지입니다.
-- category와 price에는 NULL이 없습니다(있으면 답이 달라집니다).
-- (가) NOT은 category = '의류'에만 붙습니다.
-- 예측: 6행 / 실제: 6행
SELECT product_id, product_name, category, price
FROM products
WHERE NOT category = '의류' AND price >= 30000;

-- (나) 괄호 안 전체를 NOT으로 뒤집습니다.
-- 예측: 40 - 5 = 35행 / 실제: 35행
SELECT product_id, product_name, category, price
FROM products
WHERE NOT (category = '의류' AND price >= 30000);

-- (나)의 괄호 안: 3만 원 이상인 의류
-- 예측: 5행 / 실제: 5행
SELECT product_id, product_name, category, price
FROM products
WHERE category = '의류' AND price >= 30000;

-- 문제 2. NULL과 비교한 결과는 NULL('모름')입니다.
-- 예측: 1행 / 실제: 1행
SELECT 1 = NULL, NULL = NULL, NULL <> NULL, NULL IS NULL;
