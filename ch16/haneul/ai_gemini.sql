SET NAMES utf8mb4;
-- 16장 하늘(공공) 요청서에 Gemini가 준 쿼리입니다.
-- 요청: prompts/haneul-prompt.txt
-- 응답 원문: ai_response.md (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 채점기(test/grade.py)로 expected/haneul.tsv와 대 봅니다.
USE civic;

-- 채점: 통과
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
