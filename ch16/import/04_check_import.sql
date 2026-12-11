SET NAMES utf8mb4;
-- 16장 불러온 뒤 확인 쿼리 (02·03의 INSERT를 실행한 다음)
-- 기준은 CSV를 직접 센 값이에요(README '불러오기 기준 숫자').
USE sandbox;

-- ■ 푸른시 민원 원본형 → complaints_raw

-- 행 수: CSV 데이터 줄(머리글 뺌) 30줄과 같나
-- 예측: 1행 (30) / 실제: 1행 (30)
SELECT COUNT(*) AS row_count
FROM complaints_raw;

-- NULL: 빈칸 3 + 공백만 든 칸 3 = 주소 6, 처리일 빈칸 11
-- 예측: 1행 (6, 11) / 실제: 1행 (6, 11)
SELECT COUNT(*) - COUNT(address) AS address_null,
       COUNT(*) - COUNT(processed_date) AS processed_null
FROM complaints_raw;

-- 공백만 든 칸이 글자(' ')로 들어오지 않았나(3장 TRIM)
-- 예측: 1행 (0) / 실제: 1행 (0)
SELECT COUNT(*) AS blank_text
FROM complaints_raw
WHERE TRIM(address) = '';

-- 날짜: 글자 날짜 다섯 모양이 모두 같은 날짜로 바뀌었나
-- 예측: 1행 (2026-11-02, 2026-11-26) / 실제: 1행 (2026-11-02, 2026-11-26)
SELECT MIN(received_date) AS first_day,
       MAX(received_date) AS last_day
FROM complaints_raw;

-- 상태별 건수: 완료 19, 접수 5, 처리중 6
-- 예측: 3행 / 실제: 3행
SELECT status, COUNT(*) AS cnt
FROM complaints_raw
GROUP BY status
ORDER BY status;

-- 합계: 완료 민원의 처리 기간(일)을 모두 더하면 63
-- 예측: 1행 (63) / 실제: 1행 (63)
SELECT SUM(DATEDIFF(processed_date, received_date)) AS total_days
FROM complaints_raw
WHERE status = '완료';

-- ■ 새싹마켓 주문 내보내기형 → order_export

-- 행 수와 합계: 파일의 '합계' 줄(2,047,800)과 같나
-- 예측: 1행 (28, 2047800) / 실제: 1행 (28, 2047800)
SELECT COUNT(*) AS row_count,
       SUM(total_amount) AS amount_sum
FROM order_export;

-- NULL: 쿠폰 빈칸 22, 공백만 든 쿠폰 0
-- 예측: 1행 (22, 0) / 실제: 1행 (22, 0)
SELECT COUNT(*) - COUNT(coupon_code) AS coupon_null,
       SUM(TRIM(coupon_code) = '') AS blank_text
FROM order_export;

-- 완료 주문만: 23건, 1,789,600원
-- 예측: 1행 (23, 1789600) / 실제: 1행 (23, 1789600)
SELECT COUNT(*) AS done_count,
       SUM(total_amount) AS done_amount
FROM order_export
WHERE status = '완료';
