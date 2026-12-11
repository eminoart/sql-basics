-- 16장 하늘 절: Oracle 작은 판을 넣은 뒤 MySQL civic_mini와 대 보기
-- (MySQL에서 빈 글자였던 처리일 3행·주소 5행은 NULL로 셈)

-- 예측: 1행 (29) / 실제: 1행 (29)
SELECT COUNT(*) AS region_count
FROM regions;

-- 예측: 1행 (80, 61, 74, 6) / 실제: 1행 (80, 61, 74, 6)
SELECT COUNT(*) AS complaint_count,
       COUNT(processed_date) AS processed,
       COUNT(address) AS with_address,
       SUM(CASE WHEN region_id IS NULL THEN 1 ELSE 0 END) AS no_region
FROM complaints;
