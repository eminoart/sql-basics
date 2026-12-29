SET NAMES utf8mb4;
-- 3장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. 주소의 앞뒤 공백과 겹친 공백 정리
-- TRIM으로 앞뒤를 지우고, REPLACE로 공백 두 칸을 한 칸으로
-- 예측: 모름 / 실제: 201행
SELECT complaint_id,
       REPLACE(TRIM(address), '  ', ' ') AS clean_address,
       CHAR_LENGTH(address) AS before_len,
       CHAR_LENGTH(REPLACE(TRIM(address), '  ', ' ')) AS after_len
FROM complaints
WHERE address <> TRIM(address)
   OR address LIKE '%  %'
ORDER BY complaint_id;

-- 정리한 뒤에도 공백 두 칸이 남은 주소는 없어야 합니다.
-- 예측: 0행 / 실제: 0행
SELECT complaint_id, address
FROM complaints
WHERE REPLACE(TRIM(address), '  ', ' ') LIKE '%  %';

-- 공백만 든 주소(' ')는 이 데이터에 없습니다.
-- 예측: 모름 / 실제: 0행
SELECT complaint_id, address
FROM complaints
WHERE address <> ''
  AND TRIM(address) = '';

-- 문제 2. 11월에 접수한 민원의 처리 기간(일)
-- processed_date는 글자 열이라 CAST로 날짜로 바꿉니다.
-- 미처리(NULL·'')는 처리 기간도 NULL입니다. ''는 경고가 붙습니다.
-- NULLIF로 감싸 CAST하면 MySQL 8.4에선 값이 있는 행도 NULL이 됩니다.
-- 예측: 모름 / 실제: 213행
SELECT complaint_id,
       received_at,
       processed_date,
       DATEDIFF(CAST(processed_date AS DATE), received_at)
         AS process_days
FROM complaints
WHERE received_at >= '2026-11-01'
  AND received_at < '2026-12-01'
ORDER BY complaint_id;
