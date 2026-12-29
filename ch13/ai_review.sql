-- 13장 AI 검수: 두 AI가 짠 쿼리를 글자 그대로 옮겼습니다(ai_response.md).
-- 둘 다 채점기(test/grade.py, expected/13-1.tsv)에서 15행, 통과.
USE game;

-- ■ OpenAI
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

-- ■ Gemini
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
