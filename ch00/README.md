# 0장. 실습 환경: 내 노트북에 MySQL을 차리고 네 회사 데이터 불러오기

실습 장소: 내 PC의 MySQL 8.4(MySQL Workbench)

책을 따라 하다 막히면 이 폴더의 정답 파일과 내 코드를 비교해 보세요.

## 이 폴더

- `_steps/` — 본문 단계마다의 중간 쿼리
- `docker/` — Docker로 MySQL을 띄우는 길(Windows on ARM·인텔 Mac)
- `check_env.sql` — 불러오기가 끝났는지 확인(16행 OK)
- `create_user.sql`

## 자주 겪을 오류

오류는 오류 번호(예: ERROR 1054)와 맨 끝 문구부터 읽습니다. 표에 없으면 오류 메시지 전체와 쿼리를 AI에게 붙여 물어보세요.

| 증상 | 원인 | 해결 |
|---|---|---|
| `ERROR 1045 (28000): Access denied for user 'study'@'localhost' (using password: YES)` | 3단계(계정 만들기)를 건너뛰었거나 비밀번호를 다르게 입력 | root 연결에서 `create_user.sql`을 먼저 실행, 비밀번호 확인 |
| `ERROR 1227 (42000): Access denied; you need (at least one of) the CREATE USER privilege(s) for this operation` | `create_user.sql`을 `study` 연결에서 실행 | root 연결 탭으로 바꿔 다시 실행 |
| `ERROR 1049 (42000): Unknown database 'shop'` (버전 결과는 나온 뒤) | 5단계(`load_all.sql`)를 하기 전에 확인부터 실행 | `load_all.sql`을 먼저 실행 |
