# 12장. SQLD 실전 1회분: 90분을 재고 풀고, 결과는 실행해서 확인하기

실습 장소: 종이와 시계, 채점은 내 PC의 MySQL 8.4

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `answers.md`
- `exam.md`
- `exam_check.sql`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ORA-00942: table or view "…"."ORDER_ITEMS" does not exist` | 새 fiddle·새 사용자에서 8장 `oracle_setup.sql`을 넣지 않고 ■ 묶음을 실행. 12-47 묶음의 CREATE를 건너뛰고 INSERT부터 넣어도 같은 오류(`"EXAM_TCL"`) | 8장 setup 19칸을 먼저. 표 만드는 문항은 묶음 첫 줄부터 차례로 |
| `ORA-00955: name is already used by an existing object` | 12-46~49 묶음을 두 번 실행하면서 첫 `DROP TABLE IF EXISTS`를 건너뜀 | 묶음 첫 DROP부터 다시 |
| `ERROR 1064 (42000) … near 'FETCH FIRST 3 ROWS ONLY'`(MySQL) | `exam_check.sql`을 Workbench(MySQL)에 붙여 넣음. MINUS·CONNECT BY·PIVOT도 같은 1064 | Oracle 실습 서비스에서 실행. MySQL 쪽 뜻은 `test/exam_check_mysql.sql` |
