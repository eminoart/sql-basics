SET NAMES utf8mb4;
-- 4장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. 상태별 민원 수
-- 검산: 완료가 아닌 민원(접수 + 처리중) = 2장의 221
-- 예측: 3행 / 실제: 3행
SELECT status,
       COUNT(*) AS complaint_count
FROM complaints
GROUP BY status
ORDER BY status;

-- 문제 2. 연도별 인구 합계. 한 해에 동 24곳씩이에요.
-- 예측: 5행 / 실제: 5행
SELECT year,
       COUNT(*) AS region_count,
       SUM(population) AS total_population
FROM population
GROUP BY year
ORDER BY year;
