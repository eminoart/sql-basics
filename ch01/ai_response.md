# ch01 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-09 (UTC 2026-12-09T15:31)
- 프롬프트(본문 상자와 같음):

```prompt
새싹마켓 고객 명단을 뽑아 줘. 고객 수도 같이 보고 싶어.
테이블: customers(customer_id, name, grade, city, join_date)
```

## OpenAI — 모델 `gpt-6.2-sol`

`customers` 테이블에서 고객 명단과 전체 고객 수를 한 번에 조회하려면 `COUNT(*) OVER ()`를 사용하면 됩니다.

```sql
SELECT
    customer_id,
    name,
    grade,
    city,
    join_date,
    COUNT(*) OVER () AS total_customers
FROM customers
ORDER BY customer_id;
```

`total_customers`에는 전체 고객 수가 각 행에 표시됩니다. 고객이 0명일 때도 고객 수를 `0`으로 확인하려면 아래 쿼리를 별도로 실행하세요.

```sql
SELECT COUNT(*) AS total_customers
FROM customers;
```

## Google Gemini — 모델 `gemini-3.8-flash`

전체 고객 명단과 함께 총 고객 수를 확인할 수 있는 SQL 쿼리입니다.

상황에 맞게 사용할 수 있도록 **한 번에 조회하는 방법(윈도우 함수 사용)**과 **따로 깔끔하게 조회하는 방법** 두 가지로 나누어 작성했습니다.

---

### 방법 1. 한 번에 조회하기 (추천: 윈도우 함수 활용)
각 고객 행(row) 옆에 전체 고객 수를 함께 표시하는 방법입니다.

```sql
SELECT 
    customer_id,
    name,
    grade,
    city,
    join_date,
    COUNT(*) OVER() AS total_customer_count -- 전체 고객 수 컬럼 추가
FROM 
    customers
ORDER BY 
    join_date DESC; -- 최근 가입순 정렬
```

---

### 방법 2. 명단과 고객 수를 각각 조회하기
일반적으로 데이터베이스 도구나 리포트 작성 시 각각 나눠서 실행할 때 사용하는 형태입니다.

**1) 전체 고객 수 조회**
```sql
SELECT 
    COUNT(*) AS total_customer_count 
FROM 
    customers;
```

**2) 고객 명단 조회**
```sql
SELECT 
    customer_id,
    name,
    grade,
    city,
    join_date
FROM 
    customers
ORDER BY 
    customer_id ASC;
```

---

*필요에 따라 `WHERE` 절을 추가하여 특정 등급(`grade`)이나 지역(`city`)별로 필터링할 수도 있습니다.*
