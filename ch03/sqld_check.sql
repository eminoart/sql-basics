SET NAMES utf8mb4;
-- 3장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.

-- 문제 3-01. 숫자 함수 결과
-- Oracle은 TRUNCATE 대신 TRUNC를 씁니다(8장).
-- 예측: 1행 / 실제: 1행
SELECT ROUND(1234.567, 1) AS round_1,
       ROUND(1234.567, -2) AS round_minus_2,
       TRUNCATE(1234.567, 1) AS truncate_1,
       MOD(17, 5) AS mod_17_5;

-- 문제 3-02. NULL 함수와 ELSE 없는 CASE
-- COALESCE는 NULL만 건너뜁니다. ''는 NULL이 아니라 값입니다.
-- 예측: 1행 / 실제: 1행
SELECT COALESCE(NULL, '', 'A') AS coalesce_result,
       CHAR_LENGTH(COALESCE(NULL, '', 'A')) AS result_length,
       NULLIF('A', 'A') AS nullif_result,
       CASE 'B' WHEN 'A' THEN '가' END AS case_result;
