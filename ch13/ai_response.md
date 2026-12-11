# ch13 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T23:53)
- 프롬프트는 문제 13-1의 출력 명세를 그대로 옮기고 테이블은 `테이블: 이름(열, …)` 줄만 줬다.
- 검산: 두 응답의 SQL을 그대로 `ai_review.sql`에 옮겨 MySQL 8.4.13(0장 데이터, `game`)에서 실행하고 `test/grade.py`로 `expected/13-1.tsv`와 대조 → 둘 다 15행, '통과'.

```prompt
MySQL 8.4 코딩테스트 문제야. 레벨이 20 이상인 플레이어마다 마지막으로 접속한 날짜를 조회하는 SQL을 짜 줘.
테이블: players(player_id, nickname, joined_at, platform, level, exp)
테이블: logins(login_id, player_id, login_at, logout_at)
출력 열(이 순서대로): player_id, nickname, last_login_date
last_login_date: 그 플레이어의 login_at 가운데 가장 늦은 것의 날짜, YYYY-MM-DD 모양
정렬: last_login_date 최근 날짜부터, 날짜가 같으면 player_id 작은 것부터
접속 기록이 없는 플레이어는 출력하지 않아.
```

## OpenAI — 모델 `gpt-6.2-sol`

```sql
SELECT
    p.player_id,
    p.nickname,
    DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM players AS p
INNER JOIN logins AS l
    ON l.player_id = p.player_id
WHERE p.level >= 20
GROUP BY p.player_id, p.nickname
ORDER BY last_login_date DESC, p.player_id ASC;
```

`INNER JOIN`으로 접속 기록이 없는 플레이어를 제외하고, `MAX(l.login_at)`으로 플레이어별 마지막 접속 시각을 구합니다. 같은 날에 접속한 플레이어는 접속 시각과 관계없이 `player_id` 오름차순으로 정렬됩니다.

## Google Gemini — 모델 `gemini-3.8-flash`

요청하신 조건에 맞게 작성한 MySQL 8.4 쿼리입니다.

```sql
SELECT 
    p.player_id,
    p.nickname,
    DATE_FORMAT(MAX(l.login_at), '%Y-%m-%d') AS last_login_date
FROM 
    players p
INNER JOIN 
    logins l ON p.player_id = l.player_id
WHERE 
    p.level >= 20
GROUP BY 
    p.player_id, 
    p.nickname
ORDER BY 
    last_login_date DESC,
    p.player_id ASC;
```

### 설명:
- **`INNER JOIN`**: 접속 기록(`logins`)이 없는 플레이어를 결과에서 제외합니다.
- **`WHERE p.level >= 20`**: 레벨이 20 이상인 플레이어만 필터링합니다.
- **`MAX(l.login_at)` & `DATE_FORMAT(..., '%Y-%m-%d')`**: 플레이어별 가장 최근 접속 시각을 구한 뒤 `YYYY-MM-DD` 형식으로 변환합니다.
- **`GROUP BY p.player_id, p.nickname`**: 플레이어별로 그룹화합니다.
- **`ORDER BY last_login_date DESC, p.player_id ASC`**: 최근 접속 날짜순(내림차순), 날짜가 같으면 `player_id` 오름차순으로 정렬합니다.
