# 엑셀 수식으로 행마다 INSERT 문 한 줄 만들기

`my_list.csv`를 엑셀로 열면 A열 번호, B열 이름, C열 가입일, D열 메모입니다.
2행(첫 데이터 행)의 E~H열에 아래 수식을 넣고, 데이터 끝 행까지
아래로 채웁니다.

E열: 이름 속 `\`를 `\\`로, `'`를 `''`로 바꿉니다.

```text
=SUBSTITUTE(SUBSTITUTE(B2,"\","\\"),"'","''")
```

F열: 날짜를 `yyyy-mm-dd` 글자로 바꿉니다. 엑셀은 `2026-03-05` 같은
칸을 날짜 일련번호(숫자)로 들고 있어서, 그대로 이으면 숫자가 나옵니다.

```text
=TEXT(C2,"yyyy-mm-dd")
```

G열: 메모가 비면 `NULL`, 아니면 E열처럼 바꾼 뒤 `'…'`로 감쌉니다.

```text
=IF(D2="","NULL","'"&SUBSTITUTE(SUBSTITUTE(D2,"\","\\"),"'","''")&"'")
```

H열: A·E·F·G열 값을 이어 INSERT 문 한 줄을 만듭니다. 번호는 숫자라
따옴표 없이 잇고, 이름·날짜는 `'…'`로 감쌉니다.

```text
="INSERT INTO my_list VALUES ("&A2&", '"&E2&"', '"&F2&"', "&G2&");"
```

- `\`를 먼저 바꾸고 `'`를 나중에 바꿉니다(안쪽 SUBSTITUTE가 먼저 실행됩니다).
- H열을 모두 복사해 `02_insert.sql`처럼 `USE sandbox;` 아래에 붙여 넣습니다.

## 결과 예 (H2:H4)

```sql
INSERT INTO my_list VALUES (1, '홍길동', '2026-03-05', '주말반 ''추천''');
INSERT INTO my_list VALUES (2, '김예시', '2026-04-17', NULL);
INSERT INTO my_list VALUES (3, '박샘플', '2026-05-02', '자료는 D:\\메모 폴더');
```

