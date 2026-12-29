SET NAMES utf8mb4;
-- 3장 함수 한눈에: 표에 싣는 예와 결과를 실행해 확인합니다.
-- FROM 없는 SELECT라 어느 DB에서 돌려도 같습니다.

-- 글자 함수
-- 예측: 1행 / 실제: 1행
SELECT CONCAT('새싹', '마켓'),
       SUBSTRING('새싹마켓', 3, 2),
       REPLACE('새싹 마켓', ' ', ''),
       TRIM('  새싹  '),
       CHAR_LENGTH('새싹'),
       LENGTH('새싹');

-- 숫자 함수
-- 예측: 1행 / 실제: 1행
SELECT ROUND(1234.567, 1),
       ROUND(1234.567, -2),
       TRUNCATE(1234.567, 1),
       CEIL(1.2),
       FLOOR(1.8),
       MOD(17, 5);

-- 날짜 함수
-- 예측: 1행 / 실제: 1행
SELECT DATE('2026-11-30 23:59:59'),
       YEAR('2026-11-30'),
       MONTH('2026-11-30'),
       HOUR('2026-11-30 23:59:59'),
       DAYNAME('2026-11-30');

-- 예측: 1행 / 실제: 1행
SELECT DATE_FORMAT('2026-11-30', '%Y-%m'),
       DATEDIFF('2026-11-30', '2026-11-27'),
       DATE_ADD('2026-11-27', INTERVAL 7 DAY);

-- 형 변환
-- 예측: 1행 / 실제: 1행
SELECT CAST('12' AS SIGNED),
       CAST('2026-11-30' AS DATE);

-- NULL 함수
-- 예측: 1행 / 실제: 1행
SELECT IFNULL(NULL, '미정'),
       COALESCE(NULL, NULL, '셋째'),
       NULLIF('', '');

-- CASE
-- 예측: 1행 / 실제: 1행
SELECT CASE WHEN 80000 >= 70000 THEN '7만 원 이상' ELSE '그 밖' END;
