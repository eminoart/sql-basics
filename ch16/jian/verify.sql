SET NAMES utf8mb4;
-- 지안(금융) 검증 다섯 가지: answer.sql 결과를 무엇에 대 봤나
USE bank;

-- ① 행 수: 상품 3가지 × 7~11월 5달 = 15행이어야 합니다
-- 예측: 1행 (3) / 실제: 1행 (3)
SELECT COUNT(DISTINCT product_type) AS product_types
FROM accounts;

-- ② 기준 숫자: 누적 순입금 11월 값의 합 = 거래 표 전체 순입금
--    (59,900,000 + 78,304,400 + 153,040,000)
-- 예측: 1행 (291244400) / 실제: 1행 (291244400)
SELECT SUM(CASE WHEN txn_type IN ('입금', '이체입금')
                THEN amount ELSE -amount END) AS net_total
FROM transactions;

-- ② 기준 숫자: 11월 말 열린 계좌 77 + 323 + 107 = 해지 안 한 계좌 수
-- 예측: 1행 (507) / 실제: 1행 (507)
SELECT COUNT(*) AS open_now
FROM accounts
WHERE closed_date IS NULL;

-- ③ 경계값: 11월 30일 낮·밤 거래. 날짜만 쓴 BETWEEN이면 빠집니다(3장)
-- 예측: 1행 (35, 1372900) / 실제: 1행 (35, 1372900)
SELECT COUNT(*) AS txn_count,
       SUM(CASE WHEN txn_type IN ('입금', '이체입금')
                THEN amount ELSE -amount END) AS net_amount
FROM transactions
WHERE txn_at >= '2026-11-30'
  AND txn_at < '2026-12-01';

-- ③ 경계값: 말일에 연 계좌가 있어 opened_date <= 말일('<'가 아님)
-- 예측: 1행 / 실제: 1행
SELECT account_id, product_type, opened_date
FROM accounts
WHERE opened_date IN ('2026-07-31', '2026-08-31', '2026-09-30',
                      '2026-10-31', '2026-11-30');

-- ④ NULL: 거래가 한 건도 없는 상품·달. COALESCE가 없으면 NULL
-- 예측: 1행 / 실제: 1행 (예금, 2026-11)
SELECT p.product_type, m.ym
FROM (SELECT DISTINCT product_type FROM accounts) AS p
CROSS JOIN (SELECT '2026-07' AS ym UNION ALL SELECT '2026-08'
            UNION ALL SELECT '2026-09' UNION ALL SELECT '2026-10'
            UNION ALL SELECT '2026-11') AS m
WHERE NOT EXISTS (
  SELECT 1
  FROM transactions AS t
  JOIN accounts AS a ON a.account_id = t.account_id
  WHERE a.product_type = p.product_type
    AND DATE_FORMAT(t.txn_at, '%Y-%m') = m.ym
);

-- ④ NULL: 해지 계좌는 해지일이 있고, 이 기간 거래는 0건
-- 예측: 1행 (29, 0) / 실제: 1행 (29, 0)
SELECT COUNT(DISTINCT a.account_id) AS closed_accounts,
       COUNT(t.txn_id) AS txn_count
FROM accounts AS a
LEFT JOIN transactions AS t ON t.account_id = a.account_id
WHERE a.closed_date IS NOT NULL;

-- ⑤ 중복: 이체는 두 줄(이체출금·이체입금)이라 합쳐서 0이 됩니다
-- 예측: 2행 / 실제: 2행
SELECT txn_type, COUNT(*) AS txn_count, SUM(amount) AS amount_sum
FROM transactions
WHERE transfer_id IS NOT NULL
GROUP BY txn_type
ORDER BY txn_type;

-- ⑤ 중복: 계좌를 거래와 이은 뒤 세면 거래 줄 수가 됩니다(5장 부풀림)
--    11월 입출금 계좌: 거래 줄 944, 계좌 265, 열린 계좌는 323
-- 예측: 2행 / 실제: 2행
SELECT a.product_type,
       COUNT(*) AS joined_rows,
       COUNT(DISTINCT a.account_id) AS accounts_with_txn
FROM accounts AS a
JOIN transactions AS t ON t.account_id = a.account_id
WHERE t.txn_at >= '2026-11-01'
  AND t.txn_at < '2026-12-01'
GROUP BY a.product_type
ORDER BY a.product_type;
