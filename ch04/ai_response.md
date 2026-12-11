# ch04 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-09 (UTC 2026-12-09T22:30)
- 프롬프트(본문 상자와 같음):

```prompt
새싹마켓 고객 등급별로 고객 수를 세어 줘.
테이블: customers(customer_id, name, grade, city, join_date)
```

## OpenAI — 모델 `gpt-6.2-sol`

고객 등급별 고객 수는 `grade`로 그룹화한 뒤 `COUNT(*)`로 집계하면 됩니다.

```sql
SELECT
    grade,
    COUNT(*) AS customer_count
FROM customers
GROUP BY grade
ORDER BY customer_count DESC;
```

등급이 없는 고객(`grade IS NULL`)도 별도 그룹으로 집계됩니다.

## Google Gemini — 모델 `gemini-3.8-flash`

새싹마켓의 고객 등급(`grade`)별 고객 수를 집계하는 SQL 쿼리입니다.

```sql
SELECT 
    grade AS 고객등급,
    COUNT(customer_id) AS 고객수
FROM 
    customers
GROUP BY 
    grade
ORDER BY 
    고객수 DESC;
```

### 쿼리 설명:
* **`GROUP BY grade`**: 고객 등급을 기준으로 데이터를 그룹화합니다.
* **`COUNT(customer_id)`**: 각 등급에 속한 고객의 고유 ID 개수를 셉니다. (`COUNT(*)`로 대체 가능)
* **`ORDER BY 고객수 DESC`**: 고객 수가 많은 등급부터 순서대로(내림차순) 정렬하여 가독성을 높였습니다.
