# 엑셀 수식으로 행마다 INSERT 문 한 줄 만들기

`my_list.csv`를 엑셀로 열면 A열 번호, B열 이름, C열 가입일, D열 메모예요.
2행(첫 데이터 행)의 E~H열에 아래 수식을 넣고, 데이터 끝 행까지
아래로 채우세요.

E열: 이름 속 `\`를 `\\`로, `'`를 `''`로 바꿔요.

```text
=SUBSTITUTE(SUBSTITUTE(B2,"\","\\"),"'","''")
```

F열: 날짜를 `yyyy-mm-dd` 글자로 바꿔요. 엑셀은 `2026-03-05` 같은
칸을 날짜 일련번호(숫자)로 들고 있어서, 그대로 이으면 숫자가 나와요.

```text
=TEXT(C2,"yyyy-mm-dd")
```

G열: 메모가 비면 `NULL`, 아니면 E열처럼 바꾼 뒤 `'…'`로 감싸요.

```text
=IF(D2="","NULL","'"&SUBSTITUTE(SUBSTITUTE(D2,"\","\\"),"'","''")&"'")
```

H열: A·E·F·G열 값을 이어 INSERT 문 한 줄을 만들어요. 번호는 숫자라
따옴표 없이 잇고, 이름·날짜는 `'…'`로 감싸요.

```text
="INSERT INTO my_list VALUES ("&A2&", '"&E2&"', '"&F2&"', "&G2&");"
```

- `\`를 먼저 바꾸고 `'`를 나중에 바꿔요(안쪽 SUBSTITUTE가 먼저 돌아요).
- H열을 모두 복사해 `02_insert.sql`처럼 `USE sandbox;` 아래에 붙여 넣어요.

## 결과 예 (H2:H4)

```sql
INSERT INTO my_list VALUES (1, '홍길동', '2026-03-05', '주말반 ''추천''');
INSERT INTO my_list VALUES (2, '김예시', '2026-04-17', NULL);
INSERT INTO my_list VALUES (3, '박샘플', '2026-05-02', '자료는 D:\\메모 폴더');
```

> 이 결과는 엑셀에서 낸 값이 아니에요. 이 책 검증 환경(리눅스)에는
> 엑셀이 없어, 같은 규칙을 파이썬으로 흉내 낸 `test/my_file_formula.py`로
> 만들었어요. 실제 엑셀(Windows·macOS)에서 같은 결과가 나오는지는
> 출간 전 작가 확인 항목이에요(`prepub-checklist.md` 16장).
