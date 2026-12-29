SET NAMES utf8mb4;
-- 16장 하늘(공공) 요청서에 OpenAI가 준 쿼리입니다.
-- 요청: prompts/haneul-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/haneul.tsv와 대 봅니다.
USE civic;

-- 채점: 통과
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
