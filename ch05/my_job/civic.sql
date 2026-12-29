SET NAMES utf8mb4;
-- 5장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. 동 이름을 붙인 동별 민원 수
-- 예측: 24행 / 실제: 24행
SELECT r.region_name,
       COUNT(*) AS complaint_count
FROM complaints c
INNER JOIN regions r ON r.region_id = c.region_id
GROUP BY r.region_id, r.region_name
ORDER BY complaint_count DESC, r.region_name;

-- 검산: INNER JOIN은 지역을 모르는(region_id NULL) 민원을 뺍니다.
-- 민원 2400행 → INNER JOIN 2131행
-- 예측: 2400 / 실제: 1행 (2131)
SELECT COUNT(*) AS row_count
FROM complaints c
INNER JOIN regions r ON r.region_id = c.region_id;

-- LEFT JOIN이면 2400행이 다 남습니다. 2400 - 2131 = 269
-- 예측: 1행 / 실제: 1행 (2400, 2131)
SELECT COUNT(*) AS row_count,
       COUNT(r.region_id) AS matched_count
FROM complaints c
LEFT JOIN regions r ON r.region_id = c.region_id;

-- 문제 2. 셀프 조인: 동 이름과 구 이름을 나란히
-- 같은 표를 동(d)과 구(g) 두 역할로 두 번 씁니다.
-- 예측: 24행 / 실제: 24행
SELECT d.region_name AS dong_name,
       g.region_name AS gu_name
FROM regions d
INNER JOIN regions g ON g.region_id = d.parent_id
WHERE d.region_level = '동'
ORDER BY d.region_id;

-- 검산: 지역 29곳에 상위 지역을 붙이면 시(상위 없음)가 빠집니다.
-- 예측: 29 / 실제: 1행 (28)
SELECT COUNT(*) AS row_count
FROM regions r
INNER JOIN regions p ON p.region_id = r.parent_id;
