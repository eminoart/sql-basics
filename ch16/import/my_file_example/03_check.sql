SET NAMES utf8mb4;
-- 02_insert.sql을 실행한 다음 한 문장씩 확인한다.
USE sandbox;

-- 행 수: CSV 데이터 줄(머리글 뺌) 3줄과 같나
-- 예측: 1행 (3) / 실제: 1행 (3)
SELECT COUNT(*) AS row_count
FROM my_list;

-- 빈 칸: CSV에서 메모가 빈 줄 1개가 NULL로 들어갔나
-- 예측: 1행 (1) / 실제: 1행 (1)
SELECT COUNT(*) - COUNT(memo) AS memo_null
FROM my_list;

-- 눈으로 보기: ' 와 \ 가 원본 글자 그대로 들어갔나
-- 메모: 주말반 '추천' / NULL / 자료는 D:\메모 폴더
-- 예측: 3행 / 실제: 3행
SELECT member_no, member_name, join_date, memo
FROM my_list
ORDER BY member_no;

-- 다 봤으면 연습 표를 지운다(주석을 풀고 실행).
-- DROP TABLE my_list;
