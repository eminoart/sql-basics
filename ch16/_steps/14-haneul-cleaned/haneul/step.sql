SET NAMES utf8mb4;
-- 14단계: 글자 열 processed_date가 날짜로 어떻게 바뀌었나 모양별로 세기
USE civic;

-- 예측: 3행 / 실제: 3행
SELECT CASE WHEN processed_date IS NULL THEN 'NULL'
            WHEN TRIM(processed_date) = '' THEN '빈 글자'
            ELSE '날짜 글자' END AS raw_kind,
       COUNT(*) AS cnt,
       COUNT(STR_TO_DATE(NULLIF(TRIM(processed_date), ''),
                         '%Y-%m-%d')) AS as_date
FROM complaints
GROUP BY raw_kind
ORDER BY cnt DESC;
