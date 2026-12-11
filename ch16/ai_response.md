# ch16 AI 응답 원문

- 받은 날: 2026-12-11 (UTC 2026-12-11T04:25~04:26)
- 프롬프트는 15장 요청서 틀 여섯 항목. 실제 행 값은 넣지 않았고, 민원 CSV 불러오기만 가상 CSV 전문을 넣었다.
- 검산: **열 응답 모두 맞았다.** 네 과제 여덟 쿼리는 채점기에서 모두 '통과', 불러오기 두 INSERT는 기준 INSERT와 칸까지 같다. ⑥ Oracle로 바꾼 두 쿼리도 작은 판에서 MySQL과 행 수·값이 같았다(dbfiddle Oracle 26ai). 아래 호출마다 한 단락.
- 아래 원문은 받은 글자 그대로다(`test/check_text.py`가 json과 대조).

## ① 민원 CSV → INSERT 문

- 받은 시각(UTC): 2026-12-11T04:26:09.707457+00:00
- 쿼리 파일: `import/ai_openai.sql`·`ai_gemini.sql`
- 검산: 두 응답 모두 기준 INSERT(`import/02_insert_civic.sql`)로 넣은 테이블과 30행 전부, 칸마다 같다(`SELECT * … ORDER BY complaint_no` 출력 비교). 글자 날짜 다섯 모양을 모두 `YYYY-MM-DD`로, 빈칸·공백만 든 칸을 NULL로, 주소 앞뒤 공백만 지웠다. 확인 쿼리(`04` 위쪽 6쿼리) 결과도 기준과 같다. 오류·경고 없음.

```prompt
MySQL 8.4에서 실행할 INSERT 문을 만들어 줘. 아래 요청서대로 만들어 줘.
(아래 CSV는 연습용으로 만든 가상 파일이야. 실제 민원 데이터가 아니야.)

[테이블 구조]
이미 만들어 둔 테이블이야.

CREATE TABLE complaints_raw (
  complaint_no   INT          NOT NULL PRIMARY KEY,
  received_date  DATE         NOT NULL,
  type_name      VARCHAR(20)  NOT NULL,
  address        VARCHAR(100) NULL,
  status         VARCHAR(10)  NOT NULL,
  processed_date DATE         NULL
);

[한 행의 뜻]
- CSV 한 줄(머리글 뺌)이 민원 1건이고, 테이블 한 행이 돼.
- CSV 열과 테이블 열: 접수번호 → complaint_no, 접수일 → received_date, 민원유형 → type_name, 주소 → address, 처리상태 → status, 처리일 → processed_date

[질문]
아래 CSV 파일 내용을 complaints_raw 테이블에 넣는 INSERT 문을 만들어 줘.

[조건]
- 날짜 칸은 2026-11-02, 2026.11.02, 2026/11/03, 20261104, 2026-11-3처럼 모양이 제각각이야. 모두 'YYYY-MM-DD' 모양으로 바꿔 넣어 줘.
- 빈칸과 공백만 든 칸은 NULL로 넣어 줘.
- 주소는 앞뒤 공백만 지우고 나머지 글자는 원본 그대로 넣어 줘.
- 큰따옴표로 감싼 칸은 따옴표를 벗기고 안의 글자만 넣어 줘.

[출력 명세]
- INSERT INTO complaints_raw (complaint_no, received_date, type_name, address, status, processed_date) VALUES … 한 문장에 모든 행을 넣어 줘.
- 행 순서는 CSV 순서대로.
- 설명 없이 SQL만.

[DBMS·버전]
MySQL 8.4

[CSV 파일: civic_complaints_raw.csv]
접수번호,접수일,민원유형,주소,처리상태,처리일
90001,2026-11-02,주차,푸른시 햇빛구 달빛동 12-3,완료,2026-11-04
90002,2026.11.02,소음,강물구 나루동 157-26,완료,2026.11.05
90003,2026-11-3,도로·교통,"푸른시 솔숲구 산새동 119-1",완료,2026-11-10
90004,2026/11/03,환경·청소, ,접수,
90005,2026-11-04,복지,푸른시햇빛구이슬동,처리중,
90006,20261104,공원·녹지,바람구 들바람동 54-24,완료,20261106
90007,2026-11-05,안전,,접수,
90008,2026-11-05,주차," 강물구  물새동 ",완료,2026-11-06
90009,2026.11.06,기타,돌개동 3-29,완료,2026.11.12
90010,2026-11-06,소음,푸른시 바람구 구름동 291-14,처리중,"  "
90011,2026-11-07,주차,솔숲구 옹달샘동 227-25,완료,2026-11-07
90012,2026-11-7,도로·교통,"푸른시 강물구 나루동 23-22",완료,2026-11-14
90013,2026/11/09,환경·청소,강물구 갈대동 217-9,완료,2026/11/11
90014,2026-11-09,복지,   ,처리중,
90015,2026-11-10,공원·녹지,푸른시 솔숲구 단풍동,완료,2026-11-13
90016,20261110,안전,햇빛구 새벽동 40-18,완료,20261117
90017,2026-11-11,주차,"푸른시 햇빛구 노을동 8-1",접수,
90018,2026.11.12,소음,바람구 하늬동 196-14,완료,2026.11.13
90019,2026-11-12,기타,,완료,2026-11-20
90020,2026-11-13,도로·교통,강물구 조약돌동 5-2,처리중,
90021,2026-11-16,환경·청소,"푸른시 바람구 연날리기동 77-4",완료,2026-11-18
90022,2026-11-16,주차,솔숲구 숲속동,완료,2026-11-16
90023,2026/11/17,복지,푸른시 강물구 모래톱동 31-7,완료,2026/11/24
90024,2026-11-18,공원·녹지, ,접수,
90025,2026-11-19,안전,햇빛구 꽃잎동 66-2,완료,2026-11-21
90026,2026-11-20,소음,푸른시솔숲구도토리동,처리중," "
90027,2026-11-23,주차,바람구 바람개비동 12-12,완료,2026-11-24
90028,2026-11-24,기타,강물구 물결동 111-22,접수,
90029,2026.11.25,도로·교통,푸른시 햇빛구 솔방울동 9-9,완료,2026.11.27
90030,2026-11-26,환경·청소,,처리중,
```

### OpenAI — 모델 `gpt-6.2-sol`

(코드 블록 표시 없이 SQL만 왔다. 읽기 쉽게 아래 블록 표시만 둘렀다.)

```sql
INSERT INTO complaints_raw (complaint_no, received_date, type_name, address, status, processed_date) VALUES
(90001, '2026-11-02', '주차', '푸른시 햇빛구 달빛동 12-3', '완료', '2026-11-04'),
(90002, '2026-11-02', '소음', '강물구 나루동 157-26', '완료', '2026-11-05'),
(90003, '2026-11-03', '도로·교통', '푸른시 솔숲구 산새동 119-1', '완료', '2026-11-10'),
(90004, '2026-11-03', '환경·청소', NULL, '접수', NULL),
(90005, '2026-11-04', '복지', '푸른시햇빛구이슬동', '처리중', NULL),
(90006, '2026-11-04', '공원·녹지', '바람구 들바람동 54-24', '완료', '2026-11-06'),
(90007, '2026-11-05', '안전', NULL, '접수', NULL),
(90008, '2026-11-05', '주차', '강물구  물새동', '완료', '2026-11-06'),
(90009, '2026-11-06', '기타', '돌개동 3-29', '완료', '2026-11-12'),
(90010, '2026-11-06', '소음', '푸른시 바람구 구름동 291-14', '처리중', NULL),
(90011, '2026-11-07', '주차', '솔숲구 옹달샘동 227-25', '완료', '2026-11-07'),
(90012, '2026-11-07', '도로·교통', '푸른시 강물구 나루동 23-22', '완료', '2026-11-14'),
(90013, '2026-11-09', '환경·청소', '강물구 갈대동 217-9', '완료', '2026-11-11'),
(90014, '2026-11-09', '복지', NULL, '처리중', NULL),
(90015, '2026-11-10', '공원·녹지', '푸른시 솔숲구 단풍동', '완료', '2026-11-13'),
(90016, '2026-11-10', '안전', '햇빛구 새벽동 40-18', '완료', '2026-11-17'),
(90017, '2026-11-11', '주차', '푸른시 햇빛구 노을동 8-1', '접수', NULL),
(90018, '2026-11-12', '소음', '바람구 하늬동 196-14', '완료', '2026-11-13'),
(90019, '2026-11-12', '기타', NULL, '완료', '2026-11-20'),
(90020, '2026-11-13', '도로·교통', '강물구 조약돌동 5-2', '처리중', NULL),
(90021, '2026-11-16', '환경·청소', '푸른시 바람구 연날리기동 77-4', '완료', '2026-11-18'),
(90022, '2026-11-16', '주차', '솔숲구 숲속동', '완료', '2026-11-16'),
(90023, '2026-11-17', '복지', '푸른시 강물구 모래톱동 31-7', '완료', '2026-11-24'),
(90024, '2026-11-18', '공원·녹지', NULL, '접수', NULL),
(90025, '2026-11-19', '안전', '햇빛구 꽃잎동 66-2', '완료', '2026-11-21'),
(90026, '2026-11-20', '소음', '푸른시솔숲구도토리동', '처리중', NULL),
(90027, '2026-11-23', '주차', '바람구 바람개비동 12-12', '완료', '2026-11-24'),
(90028, '2026-11-24', '기타', '강물구 물결동 111-22', '접수', NULL),
(90029, '2026-11-25', '도로·교통', '푸른시 햇빛구 솔방울동 9-9', '완료', '2026-11-27'),
(90030, '2026-11-26', '환경·청소', NULL, '처리중', NULL);
```

### Google — 모델 `gemini-3.8-flash`

```sql
INSERT INTO complaints_raw (complaint_no, received_date, type_name, address, status, processed_date) VALUES
(90001, '2026-11-02', '주차', '푸른시 햇빛구 달빛동 12-3', '완료', '2026-11-04'),
(90002, '2026-11-02', '소음', '강물구 나루동 157-26', '완료', '2026-11-05'),
(90003, '2026-11-03', '도로·교통', '푸른시 솔숲구 산새동 119-1', '완료', '2026-11-10'),
(90004, '2026-11-03', '환경·청소', NULL, '접수', NULL),
(90005, '2026-11-04', '복지', '푸른시햇빛구이슬동', '처리중', NULL),
(90006, '2026-11-04', '공원·녹지', '바람구 들바람동 54-24', '완료', '2026-11-06'),
(90007, '2026-11-05', '안전', NULL, '접수', NULL),
(90008, '2026-11-05', '주차', '강물구  물새동', '완료', '2026-11-06'),
(90009, '2026-11-06', '기타', '돌개동 3-29', '완료', '2026-11-12'),
(90010, '2026-11-06', '소음', '푸른시 바람구 구름동 291-14', '처리중', NULL),
(90011, '2026-11-07', '주차', '솔숲구 옹달샘동 227-25', '완료', '2026-11-07'),
(90012, '2026-11-07', '도로·교통', '푸른시 강물구 나루동 23-22', '완료', '2026-11-14'),
(90013, '2026-11-09', '환경·청소', '강물구 갈대동 217-9', '완료', '2026-11-11'),
(90014, '2026-11-09', '복지', NULL, '처리중', NULL),
(90015, '2026-11-10', '공원·녹지', '푸른시 솔숲구 단풍동', '완료', '2026-11-13'),
(90016, '2026-11-10', '안전', '햇빛구 새벽동 40-18', '완료', '2026-11-17'),
(90017, '2026-11-11', '주차', '푸른시 햇빛구 노을동 8-1', '접수', NULL),
(90018, '2026-11-12', '소음', '바람구 하늬동 196-14', '완료', '2026-11-13'),
(90019, '2026-11-12', '기타', NULL, '완료', '2026-11-20'),
(90020, '2026-11-13', '도로·교통', '강물구 조약돌동 5-2', '처리중', NULL),
(90021, '2026-11-16', '환경·청소', '푸른시 바람구 연날리기동 77-4', '완료', '2026-11-18'),
(90022, '2026-11-16', '주차', '솔숲구 숲속동', '완료', '2026-11-16'),
(90023, '2026-11-17', '복지', '푸른시 강물구 모래톱동 31-7', '완료', '2026-11-24'),
(90024, '2026-11-18', '공원·녹지', NULL, '접수', NULL),
(90025, '2026-11-19', '안전', '햇빛구 꽃잎동 66-2', '완료', '2026-11-21'),
(90026, '2026-11-20', '소음', '푸른시솔숲구도토리동', '처리중', NULL),
(90027, '2026-11-23', '주차', '바람구 바람개비동 12-12', '완료', '2026-11-24'),
(90028, '2026-11-24', '기타', '강물구 물결동 111-22', '접수', NULL),
(90029, '2026-11-25', '도로·교통', '푸른시 햇빛구 솔방울동 9-9', '완료', '2026-11-27'),
(90030, '2026-11-26', '환경·청소', NULL, '처리중', NULL);
```

## ② 지안: 상품별 월별 열린 계좌·순입금·누적

- 받은 시각(UTC): 2026-12-11T04:26:07.707703+00:00
- 쿼리 파일: `jian/ai_openai.sql`·`ai_gemini.sql`
- 검산: 두 응답 모두 채점기 통과(`expected/jian.tsv`와 15행·열·값·정렬이 같다). 둘 다 열린 계좌 수를 계좌 표만으로 세고 순입금을 따로 모은 뒤 이었다. OpenAI는 금액을 `DECIMAL(65, 0)`로 바꿔 더했고 결과 글자는 같다.

```prompt
MySQL 8.4에서 실행할 SQL을 짜 줘. 아래 요청서대로 짜 줘.

[테이블 구조]
테이블: accounts(account_id, customer_id, branch_id, product_type, interest_rate, opened_date, closed_date, balance)
테이블: transactions(txn_id, account_id, txn_at, txn_type, amount, balance_after, transfer_id, channel)

[한 행의 뜻]
- accounts: 계좌 1개가 한 행이야. closed_date는 해지한 날이고, 해지하지 않은 계좌는 NULL이야. balance는 지금 잔액이야.
- transactions: 거래 1건이 한 행이야. 계좌 하나에 거래가 여러 줄 있어. amount는 늘 양수이고, 들어온 돈인지 나간 돈인지는 txn_type으로 알아. 이체는 보낸 계좌의 '이체출금'과 받은 계좌의 '이체입금' 두 줄이 같은 transfer_id로 묶여 있어. txn_at은 날짜와 시각(DATETIME)이야.

[질문]
상품 종류별로 2026년 7월부터 11월까지 달마다 그달 말에 열려 있던 계좌 수, 그달 순입금(들어온 돈 − 나간 돈), 7월부터 그달까지의 누적 순입금을 구해 줘.

[조건]
- product_type 값은 '입출금', '적금', '예금' 세 가지야.
- txn_type 값은 '입금', '출금', '이체입금', '이체출금' 네 가지야. 들어온 돈은 입금·이체입금, 나간 돈은 출금·이체출금이야.
- 기간: txn_at이 2026-07-01 0시 이상 ~ 2026-12-01 0시 미만인 거래.
- 그달 말에 열려 있던 계좌: opened_date가 그달 마지막 날 이하이고, closed_date가 NULL이거나 그달 마지막 날보다 뒤인 계좌.
- 해지한 계좌라도 해지 전에 일어난 거래는 순입금에 넣어.
- 거래가 한 건도 없는 상품·달도 순입금 0으로 한 행을 보여 줘.

[출력 명세]
- 열(이 순서대로): product_type, ym, open_accounts, net_amount, cumulative_net
- ym: 'YYYY-MM' 모양의 글자
- open_accounts: 그달 말에 열려 있던 계좌 수
- net_amount: 그달 순입금(원, 정수)
- cumulative_net: 그 상품의 7월부터 그달까지 net_amount 합
- 정렬: product_type 오름차순, 같으면 ym 오름차순
- 결과는 상품·달마다 한 행

[DBMS·버전]
MySQL 8.4
```

### OpenAI — 모델 `gpt-6.2-sol`

월말 보유 계좌 수와 월별 순입금을 따로 집계한 뒤, 상품 3종 × 5개월의 목록에 합칩니다. 이렇게 하면 거래가 없는 달도 순입금 `0`으로 표시되고, 월말 전에 해지된 계좌의 거래도 순입금에 포함됩니다.

```sql
WITH RECURSIVE months (month_start) AS (
    SELECT DATE '2026-07-01'
    UNION ALL
    SELECT month_start + INTERVAL 1 MONTH
    FROM months
    WHERE month_start < DATE '2026-11-01'
),
products (product_type) AS (
    SELECT '입출금'
    UNION ALL SELECT '적금'
    UNION ALL SELECT '예금'
),
product_months AS (
    SELECT p.product_type, m.month_start, LAST_DAY(m.month_start) AS month_end
    FROM products AS p
    CROSS JOIN months AS m
),
monthly_accounts AS (
    SELECT
        pm.product_type,
        pm.month_start,
        COUNT(a.account_id) AS open_accounts
    FROM product_months AS pm
    LEFT JOIN accounts AS a
        ON a.product_type = pm.product_type
       AND a.opened_date <= pm.month_end
       AND (a.closed_date IS NULL OR a.closed_date > pm.month_end)
    GROUP BY pm.product_type, pm.month_start
),
monthly_transactions AS (
    SELECT
        a.product_type,
        m.month_start,
        SUM(
            CASE
                WHEN t.txn_type IN ('입금', '이체입금')
                    THEN CAST(t.amount AS DECIMAL(65, 0))
                WHEN t.txn_type IN ('출금', '이체출금')
                    THEN -CAST(t.amount AS DECIMAL(65, 0))
                ELSE 0
            END
        ) AS net_amount
    FROM months AS m
    JOIN transactions AS t
        ON t.txn_at >= m.month_start
       AND t.txn_at <  m.month_start + INTERVAL 1 MONTH
    JOIN accounts AS a
        ON a.account_id = t.account_id
    GROUP BY a.product_type, m.month_start
)
SELECT
    ma.product_type,
    DATE_FORMAT(ma.month_start, '%Y-%m') AS ym,
    ma.open_accounts,
    COALESCE(mt.net_amount, 0) AS net_amount,
    SUM(COALESCE(mt.net_amount, 0)) OVER (
        PARTITION BY ma.product_type
        ORDER BY ma.month_start
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net
FROM monthly_accounts AS ma
LEFT JOIN monthly_transactions AS mt
    ON mt.product_type = ma.product_type
   AND mt.month_start = ma.month_start
ORDER BY ma.product_type, ma.month_start;
```

### Google — 모델 `gemini-3.8-flash`

요청하신 조건과 출력 명세를 만족하는 MySQL 8.4 SQL 쿼리입니다.

```sql
WITH RECURSIVE months AS (
    -- 2026년 7월부터 11월까지의 월 목록 및 해당 월의 기준 일자 생성
    SELECT 
        '2026-07' AS ym,
        LAST_DAY('2026-07-01') AS month_end,
        TIMESTAMP('2026-07-01 00:00:00') AS start_dt,
        TIMESTAMP('2026-08-01 00:00:00') AS next_start_dt
    UNION ALL
    SELECT 
        DATE_FORMAT(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH), '%Y-%m'),
        LAST_DAY(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH)),
        TIMESTAMP(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 1 MONTH)),
        TIMESTAMP(DATE_ADD(CONCAT(ym, '-01'), INTERVAL 2 MONTH))
    FROM months
    WHERE ym < '2026-11'
),
products AS (
    -- 3가지 상품 종류 고정
    SELECT '입출금' AS product_type
    UNION ALL
    SELECT '적금'
    UNION ALL
    SELECT '예금'
),
base AS (
    -- 상품과 월의 모든 조합 (총 15개 행)
    SELECT 
        p.product_type,
        m.ym,
        m.month_end,
        m.start_dt,
        m.next_start_dt
    FROM products p
    CROSS JOIN months m
),
monthly_open_accounts AS (
    -- 월말 기준 활성 계좌 수 집계
    SELECT 
        b.product_type,
        b.ym,
        COUNT(a.account_id) AS open_accounts
    FROM base b
    LEFT JOIN accounts a 
        ON b.product_type = a.product_type
       AND a.opened_date <= b.month_end
       AND (a.closed_date IS NULL OR a.closed_date > b.month_end)
    GROUP BY b.product_type, b.ym
),
monthly_net_amounts AS (
    -- 상품별/월별 순입금(들어온 돈 - 나간 돈) 집계
    SELECT 
        a.product_type,
        DATE_FORMAT(t.txn_at, '%Y-%m') AS ym,
        SUM(CASE 
            WHEN t.txn_type IN ('입금', '이체입금') THEN t.amount
            WHEN t.txn_type IN ('출금', '이체출금') THEN -t.amount
            ELSE 0 
        END) AS net_amount
    FROM transactions t
    JOIN accounts a 
        ON t.account_id = a.account_id
    WHERE t.txn_at >= '2026-07-01 00:00:00'
      AND t.txn_at < '2026-12-01 00:00:00'
    GROUP BY a.product_type, DATE_FORMAT(t.txn_at, '%Y-%m')
)
SELECT 
    b.product_type,
    b.ym,
    COALESCE(oa.open_accounts, 0) AS open_accounts,
    COALESCE(na.net_amount, 0) AS net_amount,
    SUM(COALESCE(na.net_amount, 0)) OVER (
        PARTITION BY b.product_type 
        ORDER BY b.ym
    ) AS cumulative_net
FROM base b
JOIN monthly_open_accounts oa 
    ON b.product_type = oa.product_type 
   AND b.ym = oa.ym
LEFT JOIN monthly_net_amounts na 
    ON b.product_type = na.product_type 
   AND b.ym = na.ym
ORDER BY 
    b.product_type ASC, 
    b.ym ASC;
```

### 처리 설명
1. **`months` & `products` (CTE)**: 대상 기간(2026년 7월~11월)과 상품 종류 3가지를 생성하고 `CROSS JOIN`하여 거래 여부와 상관없이 15개 기준 행을 생성합니다.
2. **`monthly_open_accounts` (CTE)**: 각 월말 기준 `opened_date <= 말일`이고, 해지일이 없거나 말일보다 뒤인(`closed_date IS NULL OR closed_date > 말일`) 계좌 수를 계산합니다.
3. **`monthly_net_amounts` (CTE)**: 해당 월 내 거래(`2026-07-01` 이상 `2026-12-01` 미만)에 대해 '입금'·'이체입금'은 `+`, '출금'·'이체출금'은 `-`로 합산하여 순입금을 계산합니다.
4. **누적 순입금(`cumulative_net`)**: 윈도우 함수 `SUM(...) OVER (PARTITION BY product_type ORDER BY ym)`를 사용하여 상품별로 7월부터 당월까지의 순입금을 누적 계산합니다.

## ③ 도윤: 신규 플레이어 7일 재접속률

- 받은 시각(UTC): 2026-12-11T04:25:56.086632+00:00
- 쿼리 파일: `doyun/ai_openai.sql`·`ai_gemini.sql`
- 검산: 두 응답 모두 채점기 통과(6행). OpenAI는 EXISTS, Gemini는 DISTINCT 서브쿼리 + LEFT JOIN으로 한 사람을 한 번만 셌다. 둘 다 `DATE(joined_at)` 기준 다음 날 0시 이상 ~ 8일째 0시 미만, `login_at`으로 판정.

```prompt
MySQL 8.4에서 실행할 SQL을 짜 줘. 아래 요청서대로 짜 줘.

[테이블 구조]
테이블: players(player_id, nickname, joined_at, platform, level, exp)
테이블: logins(login_id, player_id, login_at, logout_at)

[한 행의 뜻]
- players: 플레이어 1명이 한 행이야. joined_at은 가입한 날짜와 시각(DATETIME)이야.
- logins: 접속 1번이 한 행이야. 한 플레이어가 하루에 여러 번 접속하기도 해. login_at은 접속을 시작한 시각, logout_at은 끝난 시각이고 비정상 종료면 NULL이야. 밤에 시작해 자정을 넘겨 다음 날 끝난 접속도 있어.

[질문]
2026년 10월 1일부터 11월 23일까지 가입한 신규 플레이어의 7일 재접속률을 가입 월·플랫폼별로 구해 줘.

[조건]
- 하루는 0시부터 다음 날 0시 전까지(달력 날짜)로 봐. 가입한 날이 0일째야.
- 재접속: 1일째부터 7일째까지, 즉 가입 다음 날 0시 이상 ~ 가입일 + 8일 0시 미만에 접속을 시작한(login_at) 기록이 한 번이라도 있으면 재접속한 사람 1명으로 세.
- 대상: joined_at이 2026-10-01 0시 이상 ~ 2026-11-24 0시 미만인 플레이어. 접속 기록은 2026-11-30까지만 있어서 그 뒤 가입자는 뺐어.
- platform 값은 'Android', 'iOS', 'PC' 세 가지야.

[출력 명세]
- 열(이 순서대로): join_month, platform, new_players, returned_players, return_rate
- join_month: 가입 월, 'YYYY-MM' 모양의 글자
- new_players: 대상 플레이어 수
- returned_players: 그 가운데 재접속한 사람 수
- return_rate: returned_players / new_players × 100, 소수 첫째 자리까지 반올림
- 정렬: join_month 오름차순, 같으면 platform 오름차순
- 결과는 가입 월·플랫폼마다 한 행

[DBMS·버전]
MySQL 8.4
```

### OpenAI — 모델 `gpt-6.2-sol`

```sql
WITH cohort AS (
    SELECT
        player_id,
        DATE_FORMAT(joined_at, '%Y-%m') AS join_month,
        platform,
        DATE(joined_at) AS join_date
    FROM players
    WHERE joined_at >= '2026-10-01 00:00:00'
      AND joined_at <  '2026-11-24 00:00:00'
),
player_returns AS (
    SELECT
        c.join_month,
        c.platform,
        EXISTS (
            SELECT 1
            FROM logins AS l
            WHERE l.player_id = c.player_id
              AND l.login_at >= c.join_date + INTERVAL 1 DAY
              AND l.login_at <  c.join_date + INTERVAL 8 DAY
        ) AS did_return
    FROM cohort AS c
)
SELECT
    join_month,
    platform,
    COUNT(*) AS new_players,
    SUM(did_return) AS returned_players,
    ROUND(100.0 * SUM(did_return) / COUNT(*), 1) AS return_rate
FROM player_returns
GROUP BY join_month, platform
ORDER BY join_month ASC, platform ASC;
```

`DATE(joined_at)`으로 가입 시각을 제외하고 달력 날짜를 기준으로 범위를 잡습니다. 예를 들어 11월 23일 가입자는 11월 24일 0시 이상, 12월 1일 0시 미만에 시작한 접속이 있으면 재접속으로 집계됩니다. `EXISTS`를 사용하므로 여러 번 접속해도 한 명으로 세며, `logout_at`은 판정에 사용하지 않습니다.

### Google — 모델 `gemini-3.8-flash`

요청하신 조건과 명세에 맞춰 작성한 MySQL 8.4용 SQL 쿼리입니다.

```sql
SELECT
    DATE_FORMAT(p.joined_at, '%Y-%m') AS join_month,
    p.platform,
    COUNT(*) AS new_players,
    COUNT(CASE WHEN r.player_id IS NOT NULL THEN 1 END) AS returned_players,
    ROUND(
        COUNT(CASE WHEN r.player_id IS NOT NULL THEN 1 END) / COUNT(*) * 100.0,
        1
    ) AS return_rate
FROM players p
LEFT JOIN (
    -- 1일째 0시 ~ 8일째 0시 미만 사이에 접속 이력이 있는 플레이어 목록
    SELECT DISTINCT p_sub.player_id
    FROM players p_sub
    JOIN logins l
      ON l.player_id = p_sub.player_id
     AND l.login_at >= DATE(p_sub.joined_at) + INTERVAL 1 DAY
     AND l.login_at <  DATE(p_sub.joined_at) + INTERVAL 8 DAY
    WHERE p_sub.joined_at >= '2026-10-01 00:00:00'
      AND p_sub.joined_at <  '2026-11-24 00:00:00'
) r ON p.player_id = r.player_id
WHERE p.joined_at >= '2026-10-01 00:00:00'
  AND p.joined_at <  '2026-11-24 00:00:00'
GROUP BY
    DATE_FORMAT(p.joined_at, '%Y-%m'),
    p.platform
ORDER BY
    join_month ASC,
    platform ASC;
```

---

### [작성 설명]
1. **대상자 필터링**: `joined_at >= '2026-10-01 00:00:00' AND joined_at < '2026-11-24 00:00:00'` 조건을 통해 2026년 10월 1일 0시부터 11월 23일 23시 59분 59초까지 가입한 플레이어만 추출합니다.
2. **재접속 기준**: 달력 날짜 기준으로 `DATE(joined_at) + INTERVAL 1 DAY`(1일째 0시) 이상 `DATE(joined_at) + INTERVAL 8 DAY`(8일째 0시) 미만에 `login_at` 기록이 있는지 확인합니다.
3. **중복 접속 처리**: 서브쿼리 내부에서 `DISTINCT` 처리를 하여 해당 7일간 여러 번 접속했더라도 플레이어당 1건으로 집계되도록 했습니다.
4. **비율 계산**: `returned_players / new_players * 100`을 계산한 뒤 `ROUND(..., 1)` 함수로 소수 첫째 자리까지 반올림했습니다.

## ④ 하늘: 구별 미처리 비율·평균 처리 기간

- 받은 시각(UTC): 2026-12-11T04:26:03.615665+00:00
- 쿼리 파일: `haneul/ai_openai.sql`·`ai_gemini.sql`
- 검산: 두 응답 모두 채점기 통과(5행). 둘 다 `processed_date IS NULL OR processed_date = ''`로 미처리를 세고 DATEDIFF로 날짜 차를 쟀다. OpenAI는 구 목록을 regions에서 먼저 만들고 `<=>`로 이었고, Gemini는 LEFT JOIN 두 번 + COALESCE. MySQL에 없는 함수는 나오지 않았다.

```prompt
MySQL 8.4에서 실행할 SQL을 짜 줘. 아래 요청서대로 짜 줘.

[테이블 구조]
테이블: complaints(complaint_id, received_at, type_id, region_id, address, channel, status, processed_date)
테이블: regions(region_id, region_name, region_level, parent_id)

[한 행의 뜻]
- complaints: 민원 1건이 한 행이야. received_at은 접수한 날짜와 시각(DATETIME)이야. processed_date는 처리한 날인데 글자 열(VARCHAR(10), 'YYYY-MM-DD' 모양)이고, 처리하지 않은 민원은 NULL이거나 빈 글자('')야. region_id는 민원이 들어온 동이고, 모르면 NULL이야.
- regions: 시·구·동 1곳이 한 행이야. region_level은 '시', '구', '동' 가운데 하나야. parent_id는 바로 위 지역이야(동 → 구, 구 → 시, 시는 NULL).

[질문]
구마다 민원 수, 미처리 민원 수, 미처리 비율, 처리된 민원의 평균 처리 기간을 구해 줘.

[조건]
- 미처리: processed_date가 NULL이거나 빈 글자('')인 민원.
- 처리 기간: 접수한 날짜와 처리한 날짜의 날짜 차(일). 접수한 날 처리하면 0일. 평균에는 처리된 민원만 넣어.
- 기간은 정하지 않아(모든 민원).
- region_id가 NULL인 민원은 '지역 미상' 한 행으로 모아 줘.

[출력 명세]
- 열(이 순서대로): gu_name, complaints, unprocessed, unprocessed_rate, avg_days
- gu_name: 구 이름. 지역을 모르면 '지역 미상'
- complaints: 민원 수
- unprocessed: 미처리 민원 수
- unprocessed_rate: unprocessed / complaints × 100, 소수 첫째 자리까지 반올림
- avg_days: 평균 처리 기간(일), 소수 첫째 자리까지 반올림
- 정렬: 구의 region_id 오름차순, '지역 미상'은 맨 끝
- 결과는 구마다 한 행 + '지역 미상' 한 행

[DBMS·버전]
MySQL 8.4
```

### OpenAI — 모델 `gpt-6.2-sol`

```sql
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        SUM(
            CASE WHEN c.processed_date IS NULL OR c.processed_date = ''
                 THEN 1 ELSE 0 END
        ) AS unprocessed_count,
        AVG(
            DATEDIFF(
                STR_TO_DATE(NULLIF(c.processed_date, ''), '%Y-%m-%d'),
                DATE(c.received_at)
            )
        ) AS avg_processing_days
    FROM complaints AS c
    LEFT JOIN regions AS dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions AS gu
        ON gu.region_id = dong.parent_id
       AND gu.region_level = '구'
    GROUP BY gu.region_id
),
report_rows AS (
    SELECT region_id AS gu_id, region_name AS gu_name
    FROM regions
    WHERE region_level = '구'

    UNION ALL

    SELECT NULL, '지역 미상'
)
SELECT
    r.gu_name,
    COALESCE(s.complaint_count, 0) AS complaints,
    COALESCE(s.unprocessed_count, 0) AS unprocessed,
    ROUND(
        100.0 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS unprocessed_rate,
    ROUND(s.avg_processing_days, 1) AS avg_days
FROM report_rows AS r
LEFT JOIN complaint_stats AS s
    ON r.gu_id <=> s.gu_id
ORDER BY r.gu_id IS NULL, r.gu_id;
```

민원이 없는 구도 출력하며, `지역 미상`은 해당 민원이 없어도 마지막에 한 행을 표시합니다. 민원이 0건이면 `unprocessed_rate`는 `NULL`, 처리된 민원이 없으면 `avg_days`는 `NULL`입니다. `region_id`가 `NULL`이거나 동에서 구로 연결되지 않는 민원은 `지역 미상`에 포함됩니다.

### Google — 모델 `gemini-3.8-flash`

MySQL 8.4에서 실행 가능한 SQL 쿼리입니다.

### SQL 쿼리

```sql
SELECT 
    COALESCE(gu.region_name, '지역 미상') AS gu_name,
    COUNT(*) AS complaints,
    SUM(CASE WHEN c.processed_date IS NULL OR c.processed_date = '' THEN 1 ELSE 0 END) AS unprocessed,
    ROUND(
        SUM(CASE WHEN c.processed_date IS NULL OR c.processed_date = '' THEN 1 ELSE 0 END) / COUNT(*) * 100, 
        1
    ) AS unprocessed_rate,
    ROUND(
        AVG(CASE 
            WHEN c.processed_date IS NOT NULL AND c.processed_date != '' 
            THEN DATEDIFF(c.processed_date, c.received_at) 
        END), 
        1
    ) AS avg_days
FROM complaints c
LEFT JOIN regions dong 
    ON c.region_id = dong.region_id
LEFT JOIN regions gu 
    ON dong.parent_id = gu.region_id
GROUP BY 
    gu.region_id,
    gu.region_name
ORDER BY 
    CASE WHEN gu.region_id IS NULL THEN 1 ELSE 0 END,
    gu.region_id ASC;
```

---

### 작성 설명
1. **지역 매핑 (`LEFT JOIN`)**
   - 민원(`complaints`)의 `region_id`는 동 단위이므로, `regions dong`을 거쳐 상위 구(`regions gu`)를 연결했습니다.
   - `region_id`가 `NULL`인 민원은 `gu.region_name`이 `NULL`이 되며, `COALESCE` 함수를 통해 `'지역 미상'`으로 표시됩니다.

2. **미처리 건수 및 비율 (`unprocessed`, `unprocessed_rate`)**
   - `processed_date IS NULL OR processed_date = ''` 조건을 만족하면 1, 아니면 0으로 계산하여 합산했습니다.
   - 비율은 전체 민원 수(`COUNT(*)`)로 나눈 뒤 100을 곱하고 `ROUND(..., 1)`로 소수점 첫째 자리까지 반올림했습니다.

3. **평균 처리 기간 (`avg_days`)**
   - `DATEDIFF(처리일, 접수일)`을 사용하여 날짜 차이를 계산했습니다.
   - 처리 완료된 민원(`processed_date`가 존재하고 빈 값이 아닌 경우)만 `AVG` 함수의 대상이 되도록 `CASE` 문으로 감쌌습니다(미처리 건은 `NULL`이 되어 평균 계산에서 자동 제외).
   - 계산된 평균값을 `ROUND(..., 1)`로 반올림했습니다.

4. **정렬 (`ORDER BY`)**
   - `gu.region_id IS NULL`인 경우(지역 미상)를 `1`, 존재하는 구를 `0`으로 분기하여 **구의 `region_id` 오름차순**으로 먼저 정렬되고, `'지역 미상'` 행은 항상 맨 끝에 오도록 처리했습니다.

## ⑤ 세린: 첫 구매 월별 30일 재구매

- 받은 시각(UTC): 2026-12-11T04:26:15.631820+00:00
- 쿼리 파일: `serin/ai_openai.sql`·`ai_gemini.sql`
- 검산: 두 응답 모두 채점기 통과(4행). 둘 다 완료 주문만, 고객 표에 있는 고객만(OpenAI EXISTS, Gemini INNER JOIN), 첫 구매 다음 날 ~ 30일째(`<=`), 관찰 기간이 안 찬 고객 제외.

```prompt
MySQL 8.4에서 실행할 SQL을 짜 줘. 아래 요청서대로 짜 줘.

[테이블 구조]
테이블: customers(customer_id, name, grade, city, join_date)
테이블: orders(order_id, customer_id, order_date, status, pay_method, coupon_code, total_amount, delivered_date)

[한 행의 뜻]
- customers: 고객 1명이 한 행이야.
- orders: 주문 1건이 한 행이야. 고객 한 명이 여러 번 주문해. order_date는 날짜만 있어(DATE). customer_id에 외래 키가 없어서 고객 표에 없는 번호의 주문도 섞여 있어.

[질문]
첫 구매 월별로 고객을 묶어서, 첫 구매 뒤 30일 안에 다시 구매한 고객의 비율(코호트)을 구해 줘.

[조건]
- 구매는 status가 '완료'인 주문만 쳐. status 값은 '완료', '취소', '환불' 세 가지야.
- 첫 구매: 그 고객의 완료 주문 가운데 가장 이른 order_date.
- 재구매: 첫 구매 다음 날부터 30일째(첫 구매일 + 30일)까지 완료 주문이 한 건이라도 있으면 재구매한 고객 1명으로 세.
- 고객 표(customers)에 있는 고객만 세.
- 주문 데이터는 2026-07-01부터 2026-11-30까지 있어. 첫 구매일 + 30일이 2026-11-30보다 뒤인 고객은 30일을 다 지켜볼 수 없으니 빼.

[출력 명세]
- 열(이 순서대로): cohort_month, customers, rebuy_customers, rebuy_rate
- cohort_month: 첫 구매 월, 'YYYY-MM' 모양의 글자
- customers: 그 달에 첫 구매한 고객 수
- rebuy_customers: 그 가운데 30일 안에 재구매한 고객 수
- rebuy_rate: rebuy_customers / customers × 100, 소수 첫째 자리까지 반올림
- 정렬: cohort_month 오름차순
- 결과는 첫 구매 월마다 한 행

[DBMS·버전]
MySQL 8.4
```

### OpenAI — 모델 `gpt-6.2-sol`

```sql
WITH first_purchases AS (
    SELECT
        o.customer_id,
        MIN(o.order_date) AS first_purchase_date
    FROM orders AS o
    WHERE o.status = '완료'
      AND EXISTS (
          SELECT 1
          FROM customers AS c
          WHERE c.customer_id = o.customer_id
      )
    GROUP BY o.customer_id
),
eligible_customers AS (
    SELECT
        fp.customer_id,
        DATE_FORMAT(fp.first_purchase_date, '%Y-%m') AS cohort_month,
        CASE WHEN EXISTS (
            SELECT 1
            FROM orders AS o
            WHERE o.customer_id = fp.customer_id
              AND o.status = '완료'
              AND o.order_date > fp.first_purchase_date
              AND o.order_date <= DATE_ADD(fp.first_purchase_date, INTERVAL 30 DAY)
        ) THEN 1 ELSE 0 END AS did_rebuy
    FROM first_purchases AS fp
    WHERE DATE_ADD(fp.first_purchase_date, INTERVAL 30 DAY) <= '2026-11-30'
)
SELECT
    cohort_month,
    COUNT(*) AS customers,
    SUM(did_rebuy) AS rebuy_customers,
    ROUND(SUM(did_rebuy) * 100.0 / COUNT(*), 1) AS rebuy_rate
FROM eligible_customers
GROUP BY cohort_month
ORDER BY cohort_month ASC;
```

첫 구매 당일의 추가 주문은 제외하고, 첫 구매일로부터 정확히 30일째의 완료 주문은 포함합니다. 기간 내 재구매 주문이 여러 건이어도 고객당 한 번만 집계하며, 30일을 모두 관찰할 수 없는 고객은 분모와 분자 모두에서 제외합니다.

### Google — 모델 `gemini-3.8-flash`

요청하신 조건에 맞추어 작성한 MySQL 8.4 쿼리입니다. 

가독성과 성능을 위해 CTE(`WITH` 절)를 사용하여 **고객별 첫 구매일 식별**, **30일 관찰 기간 필터링**, **재구매 여부 판별**, **월별 코호트 집계** 순서로 처리했습니다.

```sql
WITH customer_first_orders AS (
    -- 1. 고객별 첫 구매일 산출 및 30일 관찰 가능 고객만 필터링
    SELECT 
        o.customer_id,
        MIN(o.order_date) AS first_order_date
    FROM orders o
    INNER JOIN customers c 
        ON o.customer_id = c.customer_id
    WHERE o.status = '완료'
    GROUP BY o.customer_id
    -- 첫 구매일 + 30일이 2026-11-30 이하인 고객만 포함 (30일 관찰 기간 확보)
    HAVING DATE_ADD(MIN(o.order_date), INTERVAL 30 DAY) <= '2026-11-30'
),
cohort_base AS (
    -- 2. 첫 구매 후 30일 이내 재구매 여부(0 또는 1) 확인
    SELECT 
        fo.customer_id,
        fo.first_order_date,
        CASE 
            WHEN EXISTS (
                SELECT 1 
                FROM orders r
                WHERE r.customer_id = fo.customer_id
                  AND r.status = '완료'
                  AND r.order_date BETWEEN DATE_ADD(fo.first_order_date, INTERVAL 1 DAY) 
                                       AND DATE_ADD(fo.first_order_date, INTERVAL 30 DAY)
            ) THEN 1 
            ELSE 0 
        END AS has_rebought
    FROM customer_first_orders fo
)
-- 3. 첫 구매 월별 집계 및 재구매율 계산
SELECT 
    DATE_FORMAT(first_order_date, '%Y-%m') AS cohort_month,
    COUNT(*) AS customers,
    SUM(has_rebought) AS rebuy_customers,
    ROUND(SUM(has_rebought) * 100.0 / COUNT(*), 1) AS rebuy_rate
FROM cohort_base
GROUP BY DATE_FORMAT(first_order_date, '%Y-%m')
ORDER BY cohort_month ASC;
```

### 주요 처리 설명
1. **고객 필터링 (`INNER JOIN customers`)**: `orders`의 외래 키가 없어 유효하지 않은 `customer_id`가 섞여 있으므로, `customers` 테이블과 내부 조인하여 실제 등록된 고객만 집계합니다.
2. **관찰 기간 제외 (`HAVING DATE_ADD(...) <= '2026-11-30'`)**: 첫 구매일로부터 30일 뒤 날짜가 데이터 마지막 날짜(`2026-11-30`)를 초과하는 고객(즉, 2026-11-01 이후 첫 구매 고객)은 온전히 30일을 관찰할 수 없으므로 모수에서 제외했습니다.
3. **재구매 판별 (`EXISTS`)**: 첫 구매 다음 날부터 30일째까지(`BETWEEN DATE_ADD(..., INTERVAL 1 DAY) AND DATE_ADD(..., INTERVAL 30 DAY)`) 완료 주문이 1건이라도 있는지 확인하여 고객당 1회만 카운트되도록 플래그를 부여했습니다.
4. **비율 계산 (`ROUND`)**: `SUM(has_rebought) * 100.0 / COUNT(*)`를 통해 소수점 연산을 보장하고, `ROUND(..., 1)`로 첫째 자리까지 반올림했습니다.

## ⑥ 하늘: MySQL 쿼리를 Oracle로 바꾸기(방언)

- 받은 시각(UTC): 2026-12-11T04:33:21.216541+00:00
- 쿼리 파일: `haneul/ai_openai_oracle.sql`·`ai_gemini_oracle.sql`. 요청에 넣은 MySQL 쿼리는 ④의 OpenAI 응답 그대로.
- 검산: 작은 판(`data/mini/civic_mini.sql`의 regions 29행·complaints 80행)을 Oracle로 옮긴 `haneul/oracle_setup.sql`을 dbfiddle Oracle 26ai에 넣고 두 쿼리를 실행. 같은 작은 판의 MySQL 결과(`haneul/mini_check.sql` → `expected/haneul_mini.tsv`)와 두 쿼리 모두 5행·값이 같다. 보이는 모양만 다르다: Oracle NUMBER는 `25.0`·`50.0`·`5.0`을 `25`·`50`·`5`로 보이고, Gemini는 열 별칭을 따옴표 없이 써서 열 이름이 `GU_NAME` 등 대문자로 나왔다(OpenAI는 `"gu_name"`처럼 따옴표로 소문자 유지). 두 쿼리 모두 `DATEDIFF` → `TO_DATE(…) - TRUNC(received_at)`, `<=>` → `(= OR 둘 다 IS NULL)`, `ORDER BY … IS NULL, …` → `NULLS LAST`, `FROM dual`을 더했고, 빈 글자 조건(`= ''`)은 뺐다. OpenAI는 평균을 소수 넷째 자리로 한 번 반올림한 뒤 첫째 자리로 반올림했다(MySQL `div_precision_increment` 4에 맞춘다고 설명). 이 작은 판에서는 결과가 같았다.

````prompt
Oracle AI Database 26ai에서 실행할 SQL로 바꿔 줘. 아래 요청서대로 바꿔 줘.

[테이블 구조]
테이블: complaints(complaint_id, received_at, type_id, region_id, address, channel, status, processed_date)
테이블: regions(region_id, region_name, region_level, parent_id)
Oracle 쪽 자료형: received_at은 DATE(시·분·초까지 담김), processed_date는 VARCHAR2(10)야.

[한 행의 뜻]
- complaints: 민원 1건이 한 행이야. processed_date는 처리한 날을 'YYYY-MM-DD' 모양 글자로 담고, 처리하지 않은 민원은 NULL이야(MySQL에서 빈 글자('')였던 값도 Oracle 테이블에는 NULL로 들어 있어). region_id는 민원이 들어온 동이고, 모르면 NULL이야.
- regions: 시·구·동 1곳이 한 행이야. region_level은 '시', '구', '동' 가운데 하나야. parent_id는 바로 위 지역이야(동 → 구, 구 → 시, 시는 NULL).

[질문]
아래 MySQL 8.4 쿼리를 Oracle에서 같은 결과가 나오는 쿼리로 바꿔 줘. 구마다 민원 수, 미처리 민원 수, 미처리 비율, 처리된 민원의 평균 처리 기간을 구하는 쿼리야.

```sql
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        SUM(
            CASE WHEN c.processed_date IS NULL OR c.processed_date = ''
                 THEN 1 ELSE 0 END
        ) AS unprocessed_count,
        AVG(
            DATEDIFF(
                STR_TO_DATE(NULLIF(c.processed_date, ''), '%Y-%m-%d'),
                DATE(c.received_at)
            )
        ) AS avg_processing_days
    FROM complaints AS c
    LEFT JOIN regions AS dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions AS gu
        ON gu.region_id = dong.parent_id
       AND gu.region_level = '구'
    GROUP BY gu.region_id
),
report_rows AS (
    SELECT region_id AS gu_id, region_name AS gu_name
    FROM regions
    WHERE region_level = '구'

    UNION ALL

    SELECT NULL, '지역 미상'
)
SELECT
    r.gu_name,
    COALESCE(s.complaint_count, 0) AS complaints,
    COALESCE(s.unprocessed_count, 0) AS unprocessed,
    ROUND(
        100.0 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS unprocessed_rate,
    ROUND(s.avg_processing_days, 1) AS avg_days
FROM report_rows AS r
LEFT JOIN complaint_stats AS s
    ON r.gu_id <=> s.gu_id
ORDER BY r.gu_id IS NULL, r.gu_id;
```

[조건]
- 같은 데이터에서 MySQL 쿼리와 결과 행·값이 같아야 해.
- MySQL에만 있는 문법·함수는 Oracle에 있는 것으로 바꿔 줘.
- 처리 기간은 접수한 날짜와 처리한 날짜의 날짜 차(일)야. 시각은 빼고 날짜만 비교해.

[출력 명세]
- 열(이 순서대로): gu_name, complaints, unprocessed, unprocessed_rate, avg_days
- 비율과 평균은 소수 첫째 자리까지 반올림
- 정렬: 구의 region_id 오름차순, '지역 미상'은 맨 끝
- 결과는 구마다 한 행 + '지역 미상' 한 행

[DBMS·버전]
바꾸기 전: MySQL 8.4 / 바꾼 뒤: Oracle AI Database 26ai
````

### OpenAI — 모델 `gpt-6.2-sol`

```sql
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        COUNT(CASE WHEN c.processed_date IS NULL THEN 1 END)
            AS unprocessed_count,
        ROUND(
            AVG(
                TO_DATE(c.processed_date, 'YYYY-MM-DD')
                - TRUNC(c.received_at)
            ),
            4
        ) AS avg_processing_days
    FROM complaints c
    LEFT JOIN regions dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions gu
        ON gu.region_id = dong.parent_id
       AND gu.region_level = '구'
    GROUP BY gu.region_id
),
report_rows AS (
    SELECT region_id AS gu_id, region_name AS gu_name
    FROM regions
    WHERE region_level = '구'

    UNION ALL

    SELECT NULL, '지역 미상'
    FROM dual
)
SELECT
    r.gu_name AS "gu_name",
    COALESCE(s.complaint_count, 0) AS "complaints",
    COALESCE(s.unprocessed_count, 0) AS "unprocessed",
    ROUND(
        100 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS "unprocessed_rate",
    ROUND(s.avg_processing_days, 1) AS "avg_days"
FROM report_rows r
LEFT JOIN complaint_stats s
    ON (r.gu_id = s.gu_id OR (r.gu_id IS NULL AND s.gu_id IS NULL))
ORDER BY r.gu_id ASC NULLS LAST;
```

- `TRUNC(c.received_at)`으로 접수 시각을 제거합니다. `TO_DATE`로 변환한 처리일에서 접수일을 빼면 일수가 나오며, 미처리 건의 `NULL`은 `AVG`에서 제외됩니다.
- 평균을 먼저 소수 넷째 자리로 반올림하는 것은 **MySQL 8.4의 기본 `div_precision_increment = 4`**에서 집계 CTE에 저장되는 정수 일수의 `AVG` 정밀도를 맞추기 위해서입니다. 최종 출력은 원본과 같이 소수 첫째 자리로 반올림합니다.
- 조인에서 양쪽 `gu_id`가 모두 `NULL`인 경우도 일치시켜 MySQL의 `<=>`를 재현합니다. 집계할 민원이 없는 행도 출력되며, 건수는 `0`, 비율과 평균은 `NULL`입니다.

### Google — 모델 `gemini-3.8-flash`

Oracle AI Database 26ai 환경에 맞춰 변환한 SQL 쿼리입니다.

```sql
WITH complaint_stats AS (
    SELECT
        gu.region_id AS gu_id,
        COUNT(*) AS complaint_count,
        SUM(
            CASE WHEN c.processed_date IS NULL
                 THEN 1 ELSE 0 END
        ) AS unprocessed_count,
        AVG(
            TO_DATE(c.processed_date, 'YYYY-MM-DD') - TRUNC(c.received_at)
        ) AS avg_processing_days
    FROM complaints c
    LEFT JOIN regions dong
        ON dong.region_id = c.region_id
       AND dong.region_level = '동'
    LEFT JOIN regions gu
        ON gu.region_id = dong.parent_id
       AND gu.region_level = '구'
    GROUP BY gu.region_id
),
report_rows AS (
    SELECT region_id AS gu_id, region_name AS gu_name
    FROM regions
    WHERE region_level = '구'

    UNION ALL

    SELECT NULL AS gu_id, '지역 미상' AS gu_name
    FROM dual
)
SELECT
    r.gu_name,
    COALESCE(s.complaint_count, 0) AS complaints,
    COALESCE(s.unprocessed_count, 0) AS unprocessed,
    ROUND(
        100.0 * s.unprocessed_count / NULLIF(s.complaint_count, 0),
        1
    ) AS unprocessed_rate,
    ROUND(s.avg_processing_days, 1) AS avg_days
FROM report_rows r
LEFT JOIN complaint_stats s
    ON (r.gu_id = s.gu_id OR (r.gu_id IS NULL AND s.gu_id IS NULL))
ORDER BY r.gu_id ASC NULLS LAST;
```

---

### 주요 변경 사항 설명

1. **테이블 별칭 문법 (`AS` 제거)**
   - MySQL에서는 `FROM complaints AS c`와 같이 `AS` 키워드를 허용하지만, Oracle의 FROM 절에서는 테이블 별칭에 `AS`를 붙이지 않으므로 제거했습니다 (`FROM complaints c`).

2. **단일 행 더미 테이블 (`FROM dual`)**
   - `UNION ALL` 아래의 `SELECT NULL, '지역 미상'`에 `FROM dual`을 추가하여 Oracle 표준 문법을 맞췄습니다.

3. **날짜 변환 및 일수 차이 계산**
   - MySQL의 `DATEDIFF(STR_TO_DATE(...), DATE(c.received_at))`는 Oracle에서 `DATE` 타입 간의 뺄셈 연산(`-`)으로 변환했습니다.
   - `received_at`의 시·분·초를 버리기 위해 `TRUNC(c.received_at)`을 사용했고, 문자열 형태의 `processed_date`는 `TO_DATE(c.processed_date, 'YYYY-MM-DD')`로 변환했습니다.

4. **NULL-Safe 동등 비교 연산자 (`<=>`)**
   - MySQL의 `<=>`는 양쪽 모두 NULL일 때 `TRUE`를 반환합니다. Oracle에는 동일한 연산자가 없으므로 `(r.gu_id = s.gu_id OR (r.gu_id IS NULL AND s.gu_id IS NULL))`로 대체했습니다.

5. **NULL 값 정렬 (`NULLS LAST`)**
   - MySQL의 `ORDER BY r.gu_id IS NULL, r.gu_id`는 NULL을 맨 뒤로 보냅니다. Oracle에서는 `ORDER BY r.gu_id ASC NULLS LAST`를 사용하여 구 ID 오름차순 및 '지역 미상'(NULL)을 맨 끝에 배치하도록 처리했습니다.
