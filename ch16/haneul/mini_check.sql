SET NAMES utf8mb4;
-- 16장 하늘: 방언 바꾸기를 대 볼 MySQL 쪽 결과(작은 판)
-- data/mini/civic_mini.sql을 sandbox에 넣은 뒤 실행합니다(dbfiddle
-- MySQL 8.4에 붙여 넣어도 같습니다). Oracle 쪽은 oracle_setup.sql.
USE sandbox;

-- 이 책의 정답(answer.sql과 같은 쿼리)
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

-- OpenAI MySQL 초안(ai_openai.sql, 받은 그대로)
-- 예측: 5행 / 실제: 5행
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        SUM(
            CASE WHEN c.processed_date IS NULL OR c.processed_date = ''
                 THEN 1 ELSE 0 END
        ) AS unprocessed_count,
        AVG(
            DATEDIFF(
                STR_TO_DATE(NULLIF(c.processed_date, ''), '%Y-%m-%d'),
                DATE(c.received_at)
            )
        ) AS avg_processing_days
    FROM complaints AS c
    LEFT JOIN regions AS dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions AS gu
        ON gu.region_id = dong.parent_id
       AND gu.region_level = '구'
    GROUP BY gu.region_id
),
report_rows AS (
    SELECT region_id AS gu_id, region_name AS gu_name
    FROM regions
    WHERE region_level = '구'

    UNION ALL

    SELECT NULL, '지역 미상'
)
SELECT
    r.gu_name,
    COALESCE(s.complaint_count, 0) AS complaints,
    COALESCE(s.unprocessed_count, 0) AS unprocessed,
    ROUND(
        100.0 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS unprocessed_rate,
    ROUND(s.avg_processing_days, 1) AS avg_days
FROM report_rows AS r
LEFT JOIN complaint_stats AS s
    ON r.gu_id <=> s.gu_id
ORDER BY r.gu_id IS NULL, r.gu_id;

-- Gemini MySQL 초안(ai_gemini.sql, 받은 그대로)
-- 예측: 5행 / 실제: 5행
SELECT 
    COALESCE(gu.region_name, '지역 미상') AS gu_name,
    COUNT(*) AS complaints,
    SUM(CASE WHEN c.processed_date IS NULL OR c.processed_date = '' THEN 1 ELSE 0 END) AS unprocessed,
    ROUND(
        SUM(CASE WHEN c.processed_date IS NULL OR c.processed_date = '' THEN 1 ELSE 0 END) / COUNT(*) * 100, 
        1
    ) AS unprocessed_rate,
    ROUND(
        AVG(CASE 
            WHEN c.processed_date IS NOT NULL AND c.processed_date != '' 
            THEN DATEDIFF(c.processed_date, c.received_at) 
        END), 
        1
    ) AS avg_days
FROM complaints c
LEFT JOIN regions dong 
    ON c.region_id = dong.region_id
LEFT JOIN regions gu 
    ON dong.parent_id = gu.region_id
GROUP BY 
    gu.region_id,
    gu.region_name
ORDER BY 
    CASE WHEN gu.region_id IS NULL THEN 1 ELSE 0 END,
    gu.region_id ASC;
