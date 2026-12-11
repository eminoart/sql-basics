-- 11장 Oracle 쪽에서 만든 표를 지운다(ch11_oracle.sql 다음에).
-- sqld_check.sql은 끝에서 자기 표를 지운다.
-- PURGE: 휴지통에 남기지 않고 바로 지운다(되살릴 수 없음).
-- 예측: 오류 없음 / 실제: 영향 0행
DROP TABLE IF EXISTS sb_accounts PURGE;

-- 예측: 0 / 실제: 1행 (0)
SELECT COUNT(*) AS table_count
FROM user_tables
WHERE table_name LIKE 'SB\_%' ESCAPE '\';
