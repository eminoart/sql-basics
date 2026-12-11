# ch03 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-09 (UTC 2026-12-09T22:35)
- 프롬프트(본문 상자와 같음, README 후보 1의 연도 넣은 변형):

```prompt
별빛농장에서 2026년 11월 한 달 동안의 접속 기록을 뽑아 줘.
테이블: logins(login_id, player_id, login_at, logout_at)
```

## OpenAI — 모델 `gpt-6.2-sol`

별빛농장의 `logins` 테이블에서 **접속 시작 시각(`login_at`)이 2026년 11월인 기록**을 조회하려면 다음 SQL을 실행하세요.

```sql
SELECT login_id, player_id, login_at, logout_at
FROM logins
WHERE login_at >= '2026-11-01 00:00:00'
  AND login_at <  '2026-12-01 00:00:00'
ORDER BY login_at, login_id;
```

이 쿼리는 11월에 시작한 접속을 조회하므로, 10월에 접속해 11월에 로그아웃한 기록은 포함하지 않습니다. `login_at`이 UTC로 저장되어 있고 한국 시간 기준으로 집계한다면, 조회 범위를 `2026-10-31 15:00:00` 이상, `2026-11-30 15:00:00` 미만으로 바꾸세요.

## Google Gemini — 모델 `gemini-3.8-flash`

2026년 11월 한 달 동안의 접속(로그인) 기록을 조회하는 SQL 쿼리입니다.

```sql
SELECT 
    login_id, 
    player_id, 
    login_at, 
    logout_at
FROM 
    logins
WHERE 
    login_at >= '2026-11-01 00:00:00'
    AND login_at < '2026-12-01 00:00:00'
ORDER BY 
    login_at ASC;
```

---

### 참고 사항
* **날짜 범위 조건:** `BETWEEN` 대신 `>= '2026-11-01'`과 `< '2026-12-01'`을 사용하여 11월 30일의 마지막 밀리초(23:59:59.xxx) 데이터까지 누락 없이 정확하게 포함하도록 작성했습니다.
* **접속 중인 세션 포함 여부:** 만약 "10월에 로그인해서 11월까지 접속을 유지했던 기록"까지 포함해야 한다면 아래와 같이 조건을 변경할 수 있습니다:
  ```sql
  WHERE login_at < '2026-12-01 00:00:00'
    AND (logout_at >= '2026-11-01 00:00:00' OR logout_at IS NULL)
  ```
