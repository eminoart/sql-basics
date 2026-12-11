# 11장. 관리 구문: 테이블을 만들고, 고치고, 되돌리기

실습 장소: 내 PC의 MySQL 8.4(sandbox DB) + Oracle

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `ai_response.md` — 책에 실린 AI 답 원문
- `ch11.sql` — 이 장 본문의 쿼리 전체(위에서부터 차례로 실행)
- `ch11_cleanup.sql`
- `ch11_oracle.sql`
- `ch11_oracle_cleanup.sql`
- `ch11_oracle_dbfiddle.sql`
- `ch11_role_root.sql`
- `sqld_check.sql` — 「SQLD 맛보기」 문제

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1049 (42000): Unknown database 'sandbox'` | 아직 DB가 없음 | 파일 맨 위 `CREATE DATABASE IF NOT EXISTS sandbox;`부터 |
| `ERROR 1050 (42S01): Table 'accounts' already exists` | 앞에서 만든 표가 남아 있음 | `ch11_cleanup.sql`을 먼저 실행 |
| `ERROR 1175 (HY000): You are using safe update mode …` | 안전장치는 WHERE가 있어도 키(인덱스) 열을 쓰지 않으면 막는다 | 같은 WHERE로 SELECT해 대상 키를 확인하고 키로 WHERE를 쓴다. `LIMIT`을 붙이면 통과하지만(research #9) 권하지 않음 |
| `ERROR 1305 (42000): SAVEPOINT first_done does not exist` | COMMIT·ROLLBACK이 세이브포인트를 지움. 묶지 않은 상태에서도 같은 오류 | `START TRANSACTION`부터 차례로 |
