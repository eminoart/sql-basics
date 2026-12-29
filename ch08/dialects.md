# 한 쿼리, 두 방언: 1부 쿼리 열 개를 두 DB에서 실행한 대조표

- MySQL 8.4(`dialects_mysql.sql`, 새싹마켓 작은 판 `shop_mini.sql`)와
  Oracle 26ai(`dialects_oracle.sql`, `oracle_setup.sql`)에서 같은 번호의
  쿼리를 실행했습니다. 작은 판이라 숫자가 1부(전체 판)와 다릅니다.
- 결과 칸이 '같음'이면 두 DB의 행과 값이 같습니다.
- 오른쪽 두 칸은 한쪽 쿼리를 고치지 않고 다른 DB에 넣었을 때입니다.

| # | 1부 | 하는 일 | MySQL | Oracle | 실행 결과 | MySQL 쿼리를 Oracle에 | Oracle 쿼리를 MySQL에 |
|---|---|---|---|---|---|---|---|
| D1 | 1장 | 표 없이 계산 | `SELECT 1 + 1` | `SELECT 1 + 1 FROM DUAL` | 같음(2) | 됨(26ai만, 21c는 ORA-00923) | 됨 |
| D2 | 2장 | 금액 상위 3건 | `ORDER BY … LIMIT 3` | `ORDER BY … FETCH FIRST 3 ROWS ONLY` | 같음(10653·10024·11482) | ORA-03049 | 1064 |
| D3 | 2장 | 등급 오름차순 첫 행 | NULL이 맨 앞 → 30번 | NULL이 맨 뒤 → 65번(VIP). `NULLS FIRST`면 30번 | **다름** | ORA-03049(LIMIT) | 1064 |
| D4 | 2·3장 | 빈 문자열 `''` | 값(0글자) | NULL | **다름**(값·0 / NULL·NULL) | ORA-00904(CHAR_LENGTH) | 됨, MySQL 결과 |
| D5 | 3장 | NULL 바꾸기 | `IFNULL(grade, '미정')` | `NVL(grade, '미정')` | 같음(30번 미정) | ORA-00904 | 1305 |
| D6 | 3장 | 글자 잇기 | `CONCAT(name, ' / ', city)` | `name \|\| ' / ' \|\| city` | 같음(한주서 / 대전) | 됨(26ai CONCAT은 인자 셋 이상도) | **오류 없이 0** |
| D7 | 3·4장 | 11월 완료 매출 | `DATE_FORMAT(d, '%Y-%m')`, `d >= '2026-11-01'` | `TO_CHAR(d, 'YYYY-MM')`, `d >= DATE '2026-11-01'` | 같음(2026-11, 13건, 814,200) | ORA-00904, 날짜 글자는 ORA-01861 | 1305 |
| D8 | 5장 | 고객과 이은 완료 매출 | `orders AS o` | `orders o` | 같음(2,115,400) | ORA-03048 | 됨 |
| D9 | 6장 | 주문 없는 고객 | `EXCEPT` | `MINUS`(`EXCEPT`도 됨) | 같음(10·14·48·65번) | 됨 | 1064 |
| D10 | 7장 | 상태별 가장 큰 주문 | `RANK() OVER (PARTITION BY …)` | 같은 문법 | 같음(완료 10653·취소 10008·환불 10016) | 됨 | 됨 |

**3장에서 약속한 CONCAT과 NULL.** D6이 '같음'인 것은 `city`에 NULL이
없어서입니다. 등급이 NULL인 30번(한주서)의 이름과 등급을 이으면 갈립니다
(두 파일 맨 끝 '덧붙임' 쿼리).

- MySQL `CONCAT(name, '/', grade)` → `NULL`(하나라도 NULL이면 NULL)
- Oracle `CONCAT(name, '/', grade)`, `name || '/' || grade` → 둘 다
  `한주서/`(NULL을 빈 글자처럼 이음)

## 열 개 밖에서 실행해 둔 차이

| 하는 일 | MySQL | Oracle 26ai (실행 결과) | 쿼리 |
|---|---|---|---|
| ROWNUM으로 상위 N | 없는 열(1054) | 정렬 **전에** 번호. `WHERE ROWNUM <= 3 ORDER BY 금액 DESC`가 10001·10002·10003(가장 큰 159,800이 빠짐) | `ch08_oracle.sql` 여는 장면 |
| `ROWNUM > 1` | — | 0행 | `exam_traps.sql` |
| 날짜 조건에 글자 | `'2026-11-01'` 됨 | ORA-01861(세션 날짜 형식 DD-MON-RR). `DATE '2026-11-01'`로 | `ch08_oracle.sql` |
| DATE의 시각 | DATE는 날짜만 | DATE에 시·분·초. `txn_at = DATE '2026-11-13'` 0행, 범위로 2행 | `ch08_oracle.sql` |
| 옛 외부 조인 | `(+)` 1064 | 주문 쪽 조건마다 `(+)` 43행(LEFT JOIN … AND와 같음), 빠뜨리면 35행 | `ch08_oracle.sql`, `exam_traps.sql` |
| NATURAL JOIN | 이름이 같은 열 모두 | `branches`·`accounts`는 `branch_id`와 `opened_date`가 같아 0행, `USING (branch_id)` 14행 | `ch08_oracle.sql` |
| 안 묶은 열 | 1055 | ORA-00979 | `exam_traps.sql` |

## SQL Server (문서 기준, 실행하지 않음)

| 하는 일 | SQL Server |
|---|---|
| 상위 N행 | `TOP (n)`, `ORDER BY … OFFSET … FETCH` |
| NULL 바꾸기 | `ISNULL(a, b)` |
| 오름차순의 NULL | 맨 앞(MySQL과 같음) |

근거: Microsoft Learn 「TOP (Transact-SQL)」, 「ORDER BY Clause」,
「ISNULL」(`research/ch08.md` 5-6).
