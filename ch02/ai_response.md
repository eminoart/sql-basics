# ch02 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-09 (UTC 2026-12-09T15:31)
- 프롬프트(본문 상자와 같음):

```prompt
새싹마켓에서 VIP가 아닌 고객 목록을 뽑아 줘.
테이블: customers(customer_id, name, grade, city, join_date)
```

## OpenAI — 모델 `gpt-6.2-sol`

```sql
SELECT customer_id, name, grade, city, join_date
FROM customers
WHERE grade <> 'VIP';
```

이 쿼리는 등급이 `VIP`가 아닌 고객을 조회합니다. 등급이 미지정된 고객(`NULL`)도 포함하려면 조건을 `WHERE grade <> 'VIP' OR grade IS NULL`로 바꾸세요.

## Google Gemini — 모델 `gemini-3.8-flash`

새싹마켓에서 **VIP 등급이 아닌 고객 목록**을 조회하는 SQL 쿼리입니다.

```sql
SELECT customer_id, name, grade, city, join_date
FROM customers
WHERE grade != 'VIP' OR grade IS NULL;
```

---

### 💡 설명
* `grade != 'VIP'` (또는 `grade <> 'VIP'`): 등급이 'VIP'가 아닌 고객을 필터링합니다.
* `OR grade IS NULL`: 신규 가입 등으로 인해 아직 등급(`grade`)이 부여되지 않아 빈 값(`NULL`)인 고객도 함께 포함하기 위해 추가했습니다. (등급이 반드시 입력되어 있는 환경이라면 `WHERE grade != 'VIP'`만 작성하셔도 됩니다.)
