# ch07 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T06:20)
- 프롬프트(본문 상자와 같음):

```prompt
별빛농장 레벨별로 경험치가 높은 플레이어 3명씩 뽑아 줘.
테이블: players(player_id, nickname, joined_at, platform, level, exp)
```

## OpenAI — 모델 `gpt-6.2-sol`

레벨별로 경험치(`exp`)가 높은 플레이어를 최대 3명씩 뽑으려면 `ROW_NUMBER()`를 사용하면 됩니다.

```sql
WITH ranked_players AS (
    SELECT
        player_id,
        nickname,
        level,
        exp,
        ROW_NUMBER() OVER (
            PARTITION BY level
            ORDER BY exp DESC, player_id ASC
        ) AS level_rank
    FROM players
)
SELECT level, level_rank, player_id, nickname, exp
FROM ranked_players
WHERE level_rank <= 3
ORDER BY level, level_rank;
```

경험치가 같으면 `player_id`가 작은 플레이어를 우선하고, 플레이어가 3명 미만인 레벨은 전원 반환합니다.

## Google Gemini — 모델 `gemini-3.8-flash`

각 레벨별로 경험치(`exp`)가 높은 상위 3명의 플레이어를 조회하는 SQL 쿼리입니다. 

대부분의 최신 RDBMS(MySQL 8.0+, PostgreSQL, Oracle, SQL Server 등)에서 지원하는 **윈도우 함수(`ROW_NUMBER()`)**를 사용한 표준적인 작성법입니다.

```sql
WITH RankedPlayers AS (
    SELECT 
        player_id,
        nickname,
        platform,
        level,
        exp,
        -- 레벨별로 묶고(PARTITION BY), 경험치 내림차순(ORDER BY)으로 순위를 매김
        ROW_NUMBER() OVER (PARTITION BY level ORDER BY exp DESC) AS rnk
    FROM 
        players
)
SELECT 
    level,
    rnk AS rank_in_level,
    player_id,
    nickname,
    exp,
    platform
FROM 
    RankedPlayers
WHERE 
    rnk <= 3
ORDER BY 
    level ASC, 
    rnk ASC;
```

---

### 💡 참고 사항 (동점자 처리 방식)
경험치가 완전히 같은 플레이어가 있을 때의 처리 기준에 따라 함수를 변경할 수 있습니다.

1. **`ROW_NUMBER()`** (현재 적용):
   - 경험치가 같아도 무조건 고유한 순위(1, 2, 3등)를 부여하여 **레벨당 정확히 최대 3명만** 뽑습니다.
2. **`DENSE_RANK()`**:
   - 3등 경험치가 동점인 경우, **동점자를 모두 포함**하여 3명 이상이 조회될 수 있습니다. (예: 1등, 2등, 3등, 3등...)
   - 동점자를 모두 포함해야 한다면 `ROW_NUMBER()` 대신 `DENSE_RANK()`를 사용하시면 됩니다.
