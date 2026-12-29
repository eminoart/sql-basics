SET NAMES utf8mb4;
-- 1장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. complaints의 한 행은 무엇이고, 처리 상태는 몇 가지인가요?
-- 한 행 = 민원 1건입니다.
-- 결과: 5행
SELECT * FROM complaints LIMIT 5;

-- 결과: 3행
SELECT DISTINCT status FROM complaints;

-- 문제 2. population의 한 행은 무엇인가요?
-- 한 행 = 동 1곳의 한 해입니다. region_id와 year가 함께 기본 키입니다.
-- 가구당 인구를 계산 열로 붙입니다.
-- 결과: 5행
SELECT region_id,
       year,
       population,
       households,
       population / households AS people_per_household
FROM population
LIMIT 5;
