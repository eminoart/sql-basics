SET NAMES utf8mb4;
-- excel_formula.md 수식(H열) 결과를 그대로 붙여 넣은 INSERT 문
-- 이 파일 값은 같은 규칙을 파이썬으로 흉내 내 만들었다
-- (test/my_file_formula.py). 실제 엑셀 결과는 출간 전 확인.
USE sandbox;

INSERT INTO my_list VALUES (1, '홍길동', '2026-03-05', '주말반 ''추천''');
INSERT INTO my_list VALUES (2, '김예시', '2026-04-17', NULL);
INSERT INTO my_list VALUES (3, '박샘플', '2026-05-02', '자료는 D:\\메모 폴더');
