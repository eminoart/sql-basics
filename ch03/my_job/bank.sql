SET NAMES utf8mb4;
-- 3장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. 금리가 없는(NULL) 입출금 계좌를 '해당 없음'으로 보이기
-- 0으로 채우면 '금리 0%'라는 다른 뜻이 됩니다(4장 평균에서 다시 봅니다).
-- Oracle NVL(interest_rate, '해당 없음')은 숫자·글자라 오류입니다
-- (ORA-01722). Oracle에선 TO_CHAR(interest_rate)로 감쌉니다(8장).
-- 예측: 536행 / 실제: 536행
SELECT product_type,
       interest_rate,
       IFNULL(interest_rate, '해당 없음') AS rate_label,
       IFNULL(interest_rate, 0) AS rate_or_zero
FROM accounts
ORDER BY account_id;

-- 문제 2. 고객 나이대(2026 - 출생 연도로 센 나이)
-- 예측: 300행 / 실제: 300행
SELECT customer_id,
       name,
       birth_year,
       CASE
         WHEN 2026 - birth_year < 30 THEN '20대'
         WHEN 2026 - birth_year < 40 THEN '30대'
         WHEN 2026 - birth_year < 50 THEN '40대'
         WHEN 2026 - birth_year < 60 THEN '50대'
         ELSE '60대 이상'
       END AS age_band
FROM customers
ORDER BY customer_id;
