SET NAMES utf8mb4;
-- AI 검수: "푸른시에서 11월에 방문 민원이 한 건도 없는 동을 찾아 줘."
-- 테이블: regions(region_id, region_name, region_level, parent_id),
-- complaints(complaint_id, received_at, type_id, region_id, address,
-- channel, status, processed_date)
-- AI 쿼리는 받은 그대로입니다(빈 줄의 끝 공백만 지움). 두 모델 모두
-- WITH RECURSIVE로 시 아래 지역을 모았습니다. 자기 자신을 부르는 WITH는
-- 10장에서 배웁니다. 여기서는 결과와 안쪽 조건만 확인합니다.
USE civic;

-- OpenAI gpt-6.2-sol 응답(2026-12-10, 원문). PostgreSQL 기준이라 함.
-- :year는 연도 자리 표시, make_date는 MySQL에 없음(1305).
-- 예측: 15행 / 결과: 오류 1064
WITH RECURSIVE city_regions AS (
    SELECT region_id, region_name, region_level
    FROM regions
    WHERE region_name = '푸른시'
      AND region_level = '시'

    UNION ALL

    SELECT r.region_id, r.region_name, r.region_level
    FROM regions r
    JOIN city_regions p ON r.parent_id = p.region_id
)
SELECT d.region_id, d.region_name
FROM city_regions d
WHERE d.region_level = '동'
  AND NOT EXISTS (
      SELECT 1
      FROM complaints c
      WHERE c.region_id = d.region_id
        AND c.channel = '방문'
        AND c.received_at >= make_date(:year, 11, 1)
        AND c.received_at <  make_date(:year, 12, 1)
  )
ORDER BY d.region_name, d.region_id;

-- 날짜 두 줄만 MySQL 꼴로 바꿔 보면(나머지는 그대로)
-- 예측: 15행 / 실제: 15행
WITH RECURSIVE city_regions AS (
    SELECT region_id, region_name, region_level
    FROM regions
    WHERE region_name = '푸른시'
      AND region_level = '시'

    UNION ALL

    SELECT r.region_id, r.region_name, r.region_level
    FROM regions r
    JOIN city_regions p ON r.parent_id = p.region_id
)
SELECT d.region_id, d.region_name
FROM city_regions d
WHERE d.region_level = '동'
  AND NOT EXISTS (
      SELECT 1
      FROM complaints c
      WHERE c.region_id = d.region_id
        AND c.channel = '방문'
        AND c.received_at >= '2026-11-01'
        AND c.received_at <  '2026-12-01'
  )
ORDER BY d.region_name, d.region_id;

-- Gemini gemini-3.8-flash 응답(2026-12-10, 원문 그대로)
-- 연도 조건이 없습니다: 어느 해든 11월이면 거릅니다.
-- 예측: 15행 / 실제: 15행
WITH RECURSIVE city_regions AS (
    -- 1. '푸른시'의 기본 정보 조회
    SELECT region_id, region_name, region_level, parent_id
    FROM regions
    WHERE region_name = '푸른시'

    UNION ALL

    -- 2. 푸른시 하위의 구/동을 재귀적으로 탐색
    SELECT r.region_id, r.region_name, r.region_level, r.parent_id
    FROM regions r
    INNER JOIN city_regions cr ON r.parent_id = cr.region_id
),
dong_list AS (
    -- 3. 푸른시 관할 하위 지역 중 '동' 단위만 추출
    SELECT region_id, region_name
    FROM city_regions
    WHERE region_level = '동'  -- 또는 region_name LIKE '%동'
)
-- 4. 11월 방문 민원이 없는 동 추출
SELECT d.region_id, d.region_name
FROM dong_list d
WHERE NOT EXISTS (
    SELECT 1
    FROM complaints c
    WHERE c.region_id = d.region_id
      AND c.channel = '방문'
      AND EXTRACT(MONTH FROM c.received_at) = 11
      -- 특정 연도(예: 2023년)가 필요하다면 아래 조건 추가:
      -- AND EXTRACT(YEAR FROM c.received_at) = 2023
);

-- 안쪽만 떼어 보기: 바깥과 잇는 줄을 빼면 방문 민원 있는 동이 보입니다.
-- 동 9곳 + NULL 한 줄 = 10행. 동 24곳 - 9곳 = 15곳이 답입니다.
-- 예측: 10행 / 실제: 10행
SELECT DISTINCT c.region_id
FROM complaints c
WHERE c.channel = '방문'
  AND EXTRACT(MONTH FROM c.received_at) = 11
ORDER BY c.region_id;

-- 연도 없는 11월 조건: 이 데이터는 2026년 1~11월뿐이라 결과가 같습니다.
-- 예측: 1행 / 실제: 1행 (2026-01-01 07:14:36, 2026-11-30 22:53:26)
SELECT MIN(received_at) AS first_at,
       MAX(received_at) AS last_at
FROM complaints;

-- 11월 방문 민원 수: 연도 없는 조건과 3장 범위 조건
-- 예측: 1행 / 실제: 1행 (16, 16)
SELECT SUM(EXTRACT(MONTH FROM received_at) = 11) AS month_only,
       SUM(received_at >= '2026-11-01'
           AND received_at < '2026-12-01') AS range_2026
FROM complaints
WHERE channel = '방문';

-- 이 데이터의 지역 계층: 시 1곳 아래 구 4곳, 구마다 동 6곳
-- 예측: 3행 / 실제: 3행
SELECT region_level,
       COUNT(*) AS region_count
FROM regions
GROUP BY region_level
ORDER BY region_count;

-- 재귀 없이: 시가 하나뿐이라 동은 region_level로 바로 고릅니다.
-- ch06.sql 여는 장면 고치기(NOT EXISTS)와 같습니다. AI 답과 대 봅니다.
-- 예측: 15행 / 실제: 15행
SELECT r.region_id,
       r.region_name
FROM regions r
WHERE r.region_level = '동'
  AND NOT EXISTS (
      SELECT 1
      FROM complaints c
      WHERE c.region_id = r.region_id
        AND c.channel = '방문'
        AND c.received_at >= '2026-11-01'
        AND c.received_at < '2026-12-01'
  );

-- Gemini가 덧붙인 "시 바로 아래 동" 판(원문 그대로). 이 데이터는
-- 시 → 구 → 동이라 시 바로 아래에는 동이 없어 0행입니다.
-- 예측: 15행 / 실제: 0행
SELECT d.region_id, d.region_name
FROM regions d
JOIN regions p ON d.parent_id = p.region_id
WHERE p.region_name = '푸른시'
  AND d.region_level = '동'
  AND NOT EXISTS (
      SELECT 1
      FROM complaints c
      WHERE c.region_id = d.region_id
        AND c.channel = '방문'
        AND EXTRACT(MONTH FROM c.received_at) = 11
  );
