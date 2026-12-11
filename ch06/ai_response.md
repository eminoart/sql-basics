# ch06 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T01:30)
- 프롬프트(본문 상자와 같음):

```prompt
푸른시에서 11월에 방문 민원이 한 건도 없는 동을 찾아 줘.
테이블: regions(region_id, region_name, region_level, parent_id), complaints(complaint_id, received_at, type_id, region_id, address, channel, status, processed_date)
```

## OpenAI — 모델 `gpt-6.2-sol`

푸른시 소속 **동 중에서 지정한 연도 11월에 방문으로 접수된 민원이 한 건도 없는 동**을 찾는 쿼리입니다. `:year`에 조회할 연도를 넣으세요.

```sql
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
```

PostgreSQL 기준입니다. 시와 동 사이에 구가 있어도 포함하며, 민원은 `complaints.region_id`에 해당 동의 ID가 저장되어 있다고 가정합니다.

## Google Gemini — 모델 `gemini-3.8-flash`

푸른시 산하의 '동' 중에서 11월에 '방문' 접수 채널을 통한 민원이 한 건도 없는 동을 조회하는 SQL 쿼리입니다.

일반적으로 행정구역은 **시 > 구 > 동** 또는 **시 > 동** 형태의 계층 구조를 가지므로, 재귀 쿼리(`WITH RECURSIVE`)를 활용하거나 하위 동을 필터링하는 방식으로 작성할 수 있습니다.

---

### SQL 쿼리 (PostgreSQL / MySQL 8.0+ 기준)

```sql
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
```

---

### 구조가 단순한 경우 (시 → 동 바로 연결된 경우)

만약 '푸른시' 바로 아래에 '동'이 연결되어 있는 단순 구조(`parent_id`가 푸른시의 `region_id`)라면 아래와 같이 더 간단하게 작성할 수 있습니다.

```sql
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
```

### 쿼리 포인트 설명
1. **계층 탐색(`WITH RECURSIVE`)**: '푸른시' 아래에 '구'가 존재하고 그 아래 '동'이 있는 경우까지 모두 포괄하기 위해 재귀 CTE를 사용했습니다.
2. **동 필터링**: `region_level = '동'` 조건을 사용하여 최종 집계 단위를 '동'으로 한정했습니다. (DB 설계에 따라 `region_name LIKE '%동'`으로 대체 가능)
3. **`NOT EXISTS` 사용**: `LEFT JOIN ... WHERE complaint_id IS NULL`보다 직관적이며 대용량 데이터에서 성능상 유리합니다.
4. **접수 조건 필터**: 
   - `channel = '방문'` (방문 접수)
   - `EXTRACT(MONTH FROM received_at) = 11` (11월 접수)
