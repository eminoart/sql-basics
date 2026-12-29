# SQL 개념부터 SQLD·코딩테스트까지 — 예제 묶음

『SQL 개념부터 SQLD·코딩테스트까지: AI가 짠 쿼리를 검증하고 튜닝하는 사람이 되는 한 권』(이민호·이진범)의 예제 쿼리와 실습 데이터입니다.

- 실습 사이트(받는 법·장별 안내·브라우저에서 바로 쳐 보기): https://eminoart.github.io/sql-basics/
- 실습 환경: MySQL 8.4 LTS + MySQL Workbench. 2부의 Oracle 실습은 dbfiddle.uk·FreeSQL 같은 브라우저 서비스에서 합니다.

## 받기

1. 이 쪽 위의 `Code` ▸ `Download ZIP`을 누릅니다.
2. 받은 파일을 풀면 `sql-basics-main` 폴더가 나옵니다. 이름을 `sql-lab`으로 바꿔 **문서** 폴더에 옮깁니다.
3. 책 0장을 따라 `data/load_all.sql`로 네 회사 데이터를 불러오고, `data/check_env.sql`로 16행이 모두 `OK`인지 확인합니다.

## 폴더

| 폴더 | 내용 |
|---|---|
| `ch00/` ~ `ch17/` | 장별 쿼리 파일. 폴더마다 `README.md`에 파일 설명과 자주 겪는 오류 표가 있습니다 |
| `data/` | 네 회사(새싹마켓·다온은행·별빛농장·푸른시) 가상 데이터. `load_all.sql`, `check_env.sql`, 기준 숫자 `reference_numbers.sql` |
| `data/mini/` | 행이 수십 개인 작은 판. 브라우저 실습용이라 **내 PC의 MySQL에서는 실행하지 않습니다**(같은 이름의 표를 지웁니다) |
| `docs/` | 실습 사이트 파일(GitHub Pages) |

## 채점기 (13·16장)

`ch13/test/grade.py`(16장은 `ch16/test/grade.py`, 같은 파일)는 코테 채점을 흉내 냅니다. 기대 출력과 내 출력을 열 이름·순서 → 행 수 → 정렬 → 값 순서로 대 보고, 먼저 걸린 곳 하나를 알려 줍니다. 실제 플랫폼의 채점 방식과 같다는 보장은 없는 연습용입니다.

1. 내 쿼리 결과를 탭으로 구분한 파일(첫 줄 열 이름)로 저장합니다. 예: `mysql --batch -e "쿼리" game > my_13-1.tsv`
2. `python3 ch13/test/grade.py ch13/expected/13-1.tsv my_13-1.tsv`를 실행합니다(파이썬 3 필요, Windows는 `python3` 대신 `py`). 종료 코드 0은 통과, 1은 틀림입니다.

파이썬이 없으면 `expected/` 파일을 열어 행 수 → 첫 행·끝 행 → 정렬 기준 열 순서로 눈으로 대 봅니다.

12장 실전 1회분 해설은 실습 사이트에서도 읽을 수 있습니다: https://eminoart.github.io/sql-basics/answers.html

## 라이선스

- 예제 쿼리·스크립트: MIT(`LICENSE`)
- 실습 데이터(`data/`): CC0 1.0(`data/LICENSE`). 모든 데이터는 가상이며 실존 인물·회사와 관계없습니다.
- 책 본문과 그림은 이 저장소에 싣지 않습니다.

오류를 찾았거나 막히는 곳이 있으면 Issues에 장·쪽과 내 화면을 적어 남겨 줍니다.
