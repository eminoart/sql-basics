SET NAMES utf8mb4;
-- 하늘(공공) 최종 쿼리: 구별 민원 처리 기간과 미처리 비율
-- 과제 문장·출력 명세는 haneul/README.md
USE civic;

-- 예측: 5행 / 실제: 5행
WITH cleaned AS (
  -- 처리일은 글자 열이라 빈 글자를 NULL로 바꾼 뒤 날짜로 읽습니다
  SELECT c.complaint_id,
         c.region_id,
         DATE(c.received_at) AS received_day,
         STR_TO_DATE(NULLIF(TRIM(c.processed_date), ''),
                     '%Y-%m-%d') AS processed_day
  FROM complaints AS c
)
SELECT COALESCE(gu.region_name, '지역 미상') AS gu_name,
       COUNT(*) AS complaints,
       COUNT(*) - COUNT(k.processed_day) AS unprocessed,
       ROUND(100 * (COUNT(*) - COUNT(k.processed_day)) / COUNT(*), 1)
         AS unprocessed_rate,
       ROUND(AVG(DATEDIFF(k.processed_day, k.received_day)), 1)
         AS avg_days
FROM cleaned AS k
LEFT JOIN regions AS dong ON dong.region_id = k.region_id
LEFT JOIN regions AS gu ON gu.region_id = dong.parent_id
GROUP BY gu.region_id, gu.region_name
ORDER BY gu.region_id IS NULL, gu.region_id;
