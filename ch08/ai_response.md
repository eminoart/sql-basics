# ch08 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T06:31)
- 쿼리는 3장 `ch03.sql` 81~87행(`IFNULL`·`ORDER BY grade`·`LIMIT 7`)에 가입 월 열(`DATE_FORMAT`) 하나를 더한 것
- 프롬프트(본문 상자와 같음):

```prompt
이 MySQL 쿼리를 Oracle에서 돌아가게 바꿔 줘.
SELECT customer_id,
       name,
       IFNULL(grade, '미정') AS grade_label,
       DATE_FORMAT(join_date, '%Y-%m') AS join_month
FROM customers
ORDER BY grade, customer_id
LIMIT 7;
테이블: customers(customer_id, name, grade, city, join_date)
```

## OpenAI — 모델 `gpt-6.2-sol`

Oracle 12c 이상에서는 다음과 같이 작성하면 됩니다.

```sql
SELECT customer_id,
       name,
       NVL(grade, '미정') AS grade_label,
       TO_CHAR(join_date, 'YYYY-MM') AS join_month
FROM customers
ORDER BY grade ASC NULLS FIRST, customer_id ASC
FETCH FIRST 7 ROWS ONLY;
```

`IFNULL`은 `NVL`로, `DATE_FORMAT`은 `TO_CHAR`로, `LIMIT 7`은 `FETCH FIRST 7 ROWS ONLY`로 바꿨습니다. MySQL은 오름차순에서 `NULL`을 먼저 정렬하지만 Oracle은 기본적으로 마지막에 정렬하므로, 원래 쿼리와 같은 순서를 유지하도록 `NULLS FIRST`를 명시했습니다.

## Google Gemini — 모델 `gemini-3.8-flash`

제시해주신 MySQL 쿼리를 Oracle 문법에 맞게 변환한 쿼리입니다. 

사용 중인 Oracle 버전에 따라 두 가지 방법 중 하나를 선택하시면 됩니다.

---

### 1. Oracle 12c 이상 (권장)
최신 Oracle에서는 `FETCH FIRST` 구문을 지원하므로 MySQL의 `LIMIT`과 거의 동일하게 작성할 수 있습니다.

```sql
SELECT customer_id,
       name,
       NVL(grade, '미정') AS grade_label,
       TO_CHAR(join_date, 'YYYY-MM') AS join_month
FROM customers
ORDER BY grade NULLS FIRST, customer_id
FETCH FIRST 7 ROWS ONLY;
```

---

### 2. Oracle 11g 이하
11g 이하 구버전에서는 서브쿼리와 `ROWNUM`을 사용해야 정렬 후 상위 N개를 정상적으로 가져올 수 있습니다.

```sql
SELECT customer_id,
       name,
       grade_label,
       join_month
FROM (
    SELECT customer_id,
           name,
           NVL(grade, '미정') AS grade_label,
           TO_CHAR(join_date, 'YYYY-MM') AS join_month
    FROM customers
    ORDER BY grade NULLS FIRST, customer_id
)
WHERE ROWNUM <= 7;
```

---

### 주요 변경 사항
1. **`IFNULL` → `NVL`** (또는 표준 문법인 `COALESCE` 사용 가능)
2. **`DATE_FORMAT(..., '%Y-%m')` → `TO_CHAR(..., 'YYYY-MM')`**
3. **`LIMIT 7` → `FETCH FIRST 7 ROWS ONLY`** (12c+)
4. **`NULLS FIRST` 추가**: MySQL은 `ORDER BY` 시 `NULL`을 가장 작은 값으로 취급(가장 먼저 정렬)하지만, Oracle은 기본적으로 `NULL`을 가장 큰 값으로 취급(`NULLS LAST`)합니다. MySQL과 동일한 정렬 결과를 보장하기 위해 `grade NULLS FIRST`를 명시했습니다.
