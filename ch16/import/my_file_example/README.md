# 내 파일 불러오기 작은 예 (16장 1절)

`my_list.csv`는 이 책이 지어낸 가짜 3행이에요
(한글·날짜·빈 칸·`'`·`\` 포함).

1. 만들기: `01_create.sql`로 `sandbox`에 빈 표 `my_list`를 만들어요.
2. 수식: CSV를 엑셀로 열고 `excel_formula.md` 수식으로 INSERT 문을 만들어요.
3. INSERT: 만든 문장(또는 같은 결과인 `02_insert.sql`)을 실행해요.
4. 확인: `03_check.sql`로 행 수 3, 메모 NULL 1, `'`·`\`를 보고 표를 지워요.

실행 출력: `../../_output/my_file_example.txt`

자주 겪는 오류: `02_insert.sql`을 두 번 실행하면 `ERROR 1062 ... Duplicate
entry '1'`이 나요(번호가 기본 키라 같은 행을 또 못 넣어요). 확인만 다시
하려면 `03_check.sql`만 실행하고, 처음부터 하려면 `DROP TABLE my_list;` 뒤
01부터 다시 해요.
