SET NAMES utf8mb4;
-- 2장 내 직무로 풀기: 공공(푸른시)
USE civic;

-- 문제 1. 아직 처리되지 않은 민원을 찾습니다.
-- processed_date는 글자 열이고, 미처리면 NULL 또는 ''입니다.

-- 처음 시도: = NULL 은 아무 행도 안 남습니다.
-- 예측: 수백 건 / 실제: 0행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date = NULL;

-- 처리일이 NULL인 민원
-- 예측: 모름 / 실제: 183행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date IS NULL;

-- 처리일이 빈 문자열('')인 민원. 화면에는 빈칸으로 보입니다.
-- 예측: 모름 / 실제: 38행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date = '';

-- 둘을 함께: 183 + 38
-- 예측: 221행 / 실제: 221행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date IS NULL
   OR processed_date = '';

-- 검산 1: 상태가 '완료'가 아닌 민원도 221건이어야 합니다.
-- 예측: 221행 / 실제: 221행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE status <> '완료';

-- 검산 2: 완료인데 처리일이 비어 있는 민원은 없어야 합니다.
-- 예측: 0행 / 실제: 0행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE status = '완료'
  AND (processed_date IS NULL OR processed_date = '');

-- 문제 2. 2026년 인구가 많은 동 5곳
-- 예측: 5행 / 실제: 5행
SELECT region_id, year, population
FROM population
WHERE year = 2026
ORDER BY population DESC
LIMIT 5;
