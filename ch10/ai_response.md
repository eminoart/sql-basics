# ch10 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T11:08)
- 프롬프트(본문 상자와 같음):

```prompt
MySQL 8.4에서 다온은행 지점별·월별 거래 금액의 소계와 총계를
지점·월의 모든 조합으로 구해 줘.
테이블: branches(branch_id, branch_name, region, opened_date)
테이블: accounts(account_id, customer_id, branch_id, product_type,
interest_rate, opened_date, closed_date, balance)
테이블: transactions(txn_id, account_id, txn_at, txn_type, amount,
balance_after, transfer_id, channel)
```

## OpenAI — 모델 `gpt-6.2-sol`

MySQL 8.4에서는 **지점 × 월 조합을 먼저 만든 뒤**, `UNION ALL`로 지점·월별 거래액, 지점별 소계, 월별 소계, 전체 총계를 합치면 됩니다. 이렇게 하면 거래가 없는 지점·월도 `0`으로 표시됩니다.

```sql
WITH RECURSIVE
params AS (
    -- 조회 기간: 시작월 포함, 종료월 미포함 (아래는 2025년 전체)
    SELECT CAST('2025-01-01' AS DATE) AS start_month,
           CAST('2026-01-01' AS DATE) AS end_month
),
months AS (
    SELECT start_month AS month_start
    FROM params
    WHERE start_month < end_month

    UNION ALL

    SELECT m.month_start + INTERVAL 1 MONTH
    FROM months AS m
    CROSS JOIN params AS p
    WHERE m.month_start + INTERVAL 1 MONTH < p.end_month
),
txn_by_branch_month AS (
    SELECT
        a.branch_id,
        CAST(DATE_FORMAT(t.txn_at, '%Y-%m-01') AS DATE) AS month_start,
        SUM(t.amount) AS total_amount
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    CROSS JOIN params AS p
    WHERE t.txn_at >= p.start_month
      AND t.txn_at <  p.end_month
    GROUP BY a.branch_id, month_start
),
branch_month AS (
    SELECT
        b.branch_id,
        m.month_start,
        COALESCE(t.total_amount, 0) AS total_amount
    FROM branches AS b
    CROSS JOIN months AS m
    LEFT JOIN txn_by_branch_month AS t
        ON  t.branch_id = b.branch_id
        AND t.month_start = m.month_start
),
report AS (
    SELECT 1 AS sort_order, '지점·월별' AS row_type,
           branch_id, month_start, total_amount
    FROM branch_month

    UNION ALL

    SELECT 2, '지점별 소계', branch_id, NULL, SUM(total_amount)
    FROM branch_month
    GROUP BY branch_id

    UNION ALL

    SELECT 3, '월별 소계', NULL, month_start, SUM(total_amount)
    FROM branch_month
    GROUP BY month_start

    UNION ALL

    SELECT 4, '전체 총계', NULL, NULL, COALESCE(SUM(total_amount), 0)
    FROM branch_month
)
SELECT
    r.row_type,
    r.branch_id,
    b.branch_name,
    r.month_start,
    r.total_amount
FROM report AS r
LEFT JOIN branches AS b ON b.branch_id = r.branch_id
ORDER BY r.sort_order, r.branch_id, r.month_start;
```

`params`의 두 날짜에는 월의 첫날을 지정하세요. 이 쿼리는 지점 개설 전의 월도 포함하며, 거래는 `accounts.branch_id` 기준으로 집계합니다. 거래액은 `amount`에 저장된 부호 그대로 합산하므로, 입금·출금이 모두 양수로 저장되어 있다면 이 결과는 순거래액이 아니라 거래 금액의 합계입니다.

## Google Gemini — 모델 `gemini-3.8-flash`

MySQL 8.4는 `CUBE` 구문을 직접 지원하지 않으므로, **지점·월의 모든 조합(지점별 월 거래, 지점별 소계, 월별 소계, 전체 총계)**을 구하기 위해서는 **CTE(공통 테이블 표현식)**와 **`WITH ROLLUP` + `UNION ALL`**을 조합하는 것이 가장 깔끔하고 성능상 유리합니다.

---

### 추천 쿼리 (CUBE 형태: 모든 조합의 소계 및 총계)

```sql
WITH monthly_branch_txn AS (
    -- 1. 지점별, 월별 기본 집계
    SELECT 
        b.branch_id,
        b.branch_name,
        DATE_FORMAT(t.txn_at, '%Y-%m') AS txn_month,
        SUM(t.amount) AS total_amount,
        COUNT(t.txn_id) AS txn_count
    FROM branches b
    JOIN accounts a ON b.branch_id = a.branch_id
    JOIN transactions t ON a.account_id = t.account_id
    GROUP BY b.branch_id, b.branch_name, DATE_FORMAT(t.txn_at, '%Y-%m')
)
-- 2. [지점-월별 상세] + [지점별 소계] + [전체 총계]
SELECT 
    IF(GROUPING(branch_name) = 1, '전체(총계)', branch_name) AS branch_name,
    IF(GROUPING(txn_month) = 1, '소계', txn_month) AS txn_month,
    SUM(total_amount) AS total_amount,
    SUM(txn_count) AS txn_count
FROM monthly_branch_txn
GROUP BY branch_name, txn_month WITH ROLLUP

UNION ALL

-- 3. [월별 소계] (모든 지점 합산)
SELECT 
    '소계' AS branch_name,
    txn_month,
    SUM(total_amount) AS total_amount,
    SUM(txn_count) AS txn_count
FROM monthly_branch_txn
GROUP BY txn_month

-- 가독성을 위한 정렬
ORDER BY 
    CASE 
        WHEN branch_name = '전체(총계)' THEN 3
        WHEN branch_name = '소계' THEN 2 
        ELSE 1 
    END,
    branch_name,
    CASE WHEN txn_month = '소계' THEN '9999-99' ELSE txn_month END;
```

---

### 출력 결과 형태 예시

| branch_name | txn_month | total_amount | txn_count | 구분 |
| :--- | :--- | :--- | :--- | :--- |
| 강남지점 | 2024-01 | 15,000,000 | 45 | 지점-월별 상세 |
| 강남지점 | 2024-02 | 18,000,000 | 50 | 지점-월별 상세 |
| 강남지점 | **소계** | **33,000,000** | **95** | **지점별 소계** |
| 종로지점 | 2024-01 | 10,000,000 | 30 | 지점-월별 상세 |
| 종로지점 | **소계** | **10,000,000** | **30** | **지점별 소계** |
| **소계** | 2024-01 | **25,000,000** | **75** | **월별 소계** |
| **소계** | 2024-02 | **18,000,000** | **50** | **월별 소계** |
| **전체(총계)**| **소계** | **43,000,000** | **125** | **전체 총계** |

---

### 참고 및 추가 팁

1. **`GROUPING()` 함수 사용**:
   `ROLLUP` 연산에 의해 생성된 집계 행(NULL)인지, 원래 데이터에 들어있던 NULL인지 구분하기 위해 MySQL 8.0 이상에서 지원하는 `GROUPING()` 함수를 사용하여 안전하게 `'소계'`, `'전체(총계)'` 라벨을 부여했습니다.
2. **거래가 없는 지점/월도 0으로 출력해야 하는 경우**:
   거래가 발생하지 않은 달도 누락 없이 표시해야 한다면, `branches`와 월 달력(또는 `DISTINCT DATE_FORMAT(txn_at, '%Y-%m')`)을 **`CROSS JOIN`**한 뒤 `LEFT JOIN`으로 트랜잭션을 연결해야 합니다.
