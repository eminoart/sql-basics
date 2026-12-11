# SQL 개념부터 SQLD·코딩테스트까지 — 예제 묶음

『SQL 개념부터 SQLD·코딩테스트까지: AI가 짠 쿼리를 검증하고 튜닝하는 사람이 되는 한 권』(이민호·이진범)의 예제 쿼리와 실습 데이터예요.

- 실습 사이트(받는 법·장별 안내·브라우저에서 바로 쳐 보기): https://eminoart.github.io/sql-basics/
- 실습 환경: MySQL 8.4 LTS + MySQL Workbench. 2부의 Oracle 실습은 dbfiddle.uk·FreeSQL 같은 브라우저 서비스에서 해요.

## 받기

1. 이 쪽 위의 `Code` ▸ `Download ZIP`을 눌러요.
2. 받은 파일을 풀면 `sql-basics-main` 폴더가 나와요. 이름을 `sql-lab`으로 바꿔 **문서** 폴더에 옮겨요.
3. 책 0장을 따라 `data/load_all.sql`로 네 회사 데이터를 불러오고, `data/check_env.sql`로 16행이 모두 `OK`인지 확인해요.

## 폴더

| 폴더 | 내용 |
|---|---|
| `ch00/` ~ `ch17/` | 장별 쿼리 파일. 폴더마다 `README.md`에 파일 설명과 자주 겪는 오류 표가 있어요 |
| `data/` | 네 회사(새싹마켓·다온은행·별빛농장·푸른시) 가상 데이터. `load_all.sql`, `check_env.sql`, 기준 숫자 `reference_numbers.sql` |
| `data/mini/` | 행이 수십 개인 작은 판. 브라우저 실습용이라 **내 PC의 MySQL에서는 실행하지 않아요**(같은 이름의 표를 지워요) |
| `docs/` | 실습 사이트 파일(GitHub Pages) |

## 라이선스

- 예제 쿼리·스크립트: MIT(`LICENSE`)
- 실습 데이터(`data/`): CC0 1.0(`data/LICENSE`). 모든 데이터는 가상이며 실존 인물·회사와 관계없어요.
- 책 본문과 그림은 이 저장소에 싣지 않아요.

오류를 찾았거나 막히는 곳이 있으면 Issues에 장·쪽과 내 화면을 적어 남겨 주세요.
