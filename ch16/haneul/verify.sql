SET NAMES utf8mb4;
-- 하늘(공공) 검증 다섯 가지: answer.sql 결과를 무엇에 대 봤나
USE civic;

-- ① 행 수: 구 4곳 + 지역을 모르는 민원 한 행 = 5행
-- 예측: 1행 (4) / 실제: 1행 (4)
SELECT COUNT(*) AS gu_count
FROM regions
WHERE region_level = '구';

-- ② 기준 숫자: complaints 합 2,400, unprocessed 합 221
--    (221은 2장 '처리일 NULL 183 + 빈 문자열 38', 4장 '완료 안 된 221')
-- 예측: 1행 (2400, 221) / 실제: 1행 (2400, 221)
SELECT COUNT(*) AS complaints,
       SUM(processed_date IS NULL
           OR TRIM(processed_date) = '') AS unprocessed
FROM complaints;

-- ② 기준 숫자: 미처리 = 상태가 '완료'가 아닌 민원과 같은가
-- 예측: 2행 / 실제: 2행
SELECT status, COUNT(*) AS cnt
FROM complaints
WHERE processed_date IS NULL OR TRIM(processed_date) = ''
GROUP BY status
ORDER BY status;

-- ③ 경계값: 처리 기간을 날짜 차(DATEDIFF)로 잴지, 24시간 단위
--    (TIMESTAMPDIFF)로 잴지에 따라 평균이 하루 가까이 다릅니다
-- 예측: 1행 (6.1, 5.1) / 실제: 1행 (6.1, 5.1)
SELECT ROUND(AVG(DATEDIFF(processed_date, received_at)), 1)
         AS by_date,
       ROUND(AVG(TIMESTAMPDIFF(DAY, received_at, processed_date)), 1)
         AS by_24h
FROM complaints
WHERE TRIM(processed_date) <> '';

-- ③ 경계값: 접수한 날 처리한 민원(0일)도 평균에 들어갑니다
-- 예측: 1행 (209) / 실제: 1행 (209)
SELECT COUNT(*) AS same_day
FROM complaints
WHERE TRIM(processed_date) <> ''
  AND DATEDIFF(processed_date, received_at) = 0;

-- ④ NULL: 처리일 IS NULL만 보면 빈 문자열 38건이 처리된 것처럼 남습니다
-- 예측: 1행 (183, 38) / 실제: 1행 (183, 38)
SELECT SUM(processed_date IS NULL) AS null_date,
       SUM(processed_date = '') AS empty_date
FROM complaints;

-- ④ NULL: 지역(region_id)이 NULL인 민원. INNER JOIN이면 빠집니다
-- 예측: 1행 (269, 2131) / 실제: 1행 (269, 2131)
SELECT SUM(c.region_id IS NULL) AS no_region,
       COUNT(r.region_id) AS joined_rows
FROM complaints AS c
LEFT JOIN regions AS r ON r.region_id = c.region_id;

-- ⑤ 중복: 동 → 구로 두 번 이어도 민원 행이 늘지 않나(2,400 그대로)
-- 예측: 1행 (2400, 2400) / 실제: 1행 (2400, 2400)
SELECT COUNT(*) AS joined_rows,
       COUNT(DISTINCT c.complaint_id) AS complaints
FROM complaints AS c
LEFT JOIN regions AS dong ON dong.region_id = c.region_id
LEFT JOIN regions AS gu ON gu.region_id = dong.parent_id;
