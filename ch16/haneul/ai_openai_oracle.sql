-- 16장 하늘: MySQL 쿼리를 Oracle로 바꿔 달라는 요청에 OpenAI가 준 쿼리
-- 요청: prompts/haneul-oracle-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 받은 글자 그대로 옮겼습니다. Oracle 작은 판(oracle_setup.sql)에서
-- 실행하고, 같은 작은 판의 MySQL 결과(mini_check.sql)와 대 봅니다.
-- 예측: 5행 / 실제: 5행
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        COUNT(CASE WHEN c.processed_date IS NULL THEN 1 END)
            AS unprocessed_count,
        ROUND(
            AVG(
                TO_DATE(c.processed_date, 'YYYY-MM-DD')
                - TRUNC(c.received_at)
            ),
            4
        ) AS avg_processing_days
    FROM complaints c
    LEFT JOIN regions dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions gu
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
    FROM dual
)
SELECT
    r.gu_name AS "gu_name",
    COALESCE(s.complaint_count, 0) AS "complaints",
    COALESCE(s.unprocessed_count, 0) AS "unprocessed",
    ROUND(
        100 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS "unprocessed_rate",
    ROUND(s.avg_processing_days, 1) AS "avg_days"
FROM report_rows r
LEFT JOIN complaint_stats s
    ON (r.gu_id = s.gu_id OR (r.gu_id IS NULL AND s.gu_id IS NULL))
ORDER BY r.gu_id ASC NULLS LAST;
