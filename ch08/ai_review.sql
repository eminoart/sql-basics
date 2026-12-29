-- 8장 AI 검수: "이 MySQL 쿼리를 Oracle에서 돌아가게 바꿔 줘."
-- 응답 원문은 ai_response.md. 쿼리는 고치지 않고 Oracle에서 실행합니다.
-- MySQL 작은 판 결과(30번 미정부터 31번 골드까지 7행)와 대 봅니다.

-- OpenAI gpt-6.2-sol 응답 그대로
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       name,
       NVL(grade, '미정') AS grade_label,
       TO_CHAR(join_date, 'YYYY-MM') AS join_month
FROM customers
ORDER BY grade ASC NULLS FIRST, customer_id ASC
FETCH FIRST 7 ROWS ONLY;

-- Gemini gemini-3.8-flash 응답 1 (12c 이상) 그대로
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       name,
       NVL(grade, '미정') AS grade_label,
       TO_CHAR(join_date, 'YYYY-MM') AS join_month
FROM customers
ORDER BY grade NULLS FIRST, customer_id
FETCH FIRST 7 ROWS ONLY;

-- Gemini 응답 2 (11g 이하, ROWNUM) 그대로
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       name,
       grade_label,
       join_month
FROM (
    SELECT customer_id,
           name,
           NVL(grade, '미정') AS grade_label,
           TO_CHAR(join_date, 'YYYY-MM') AS join_month
    FROM customers
    ORDER BY grade NULLS FIRST, customer_id
)
WHERE ROWNUM <= 7;

-- 검산: NULLS FIRST 없이 이름만 바꾸면 30번이 빠지고 51번이 들어옵니다.
-- 예측: 7행 / 실제: 7행
SELECT customer_id,
       name,
       NVL(grade, '미정') AS grade_label,
       TO_CHAR(join_date, 'YYYY-MM') AS join_month
FROM customers
ORDER BY grade, customer_id
FETCH FIRST 7 ROWS ONLY;
