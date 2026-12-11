SET NAMES utf8mb4;
-- 10단계: 143번 한 명의 접속을 가입일부터 며칠째인지와 함께 보기
-- 10월 31일 23시 48분 가입, 자정을 넘긴 첫 접속, 8일째 접속
USE game;

-- 예측: 5행 / 실제: 5행
SELECT p.player_id,
       l.login_at,
       l.logout_at,
       DATEDIFF(l.login_at, p.joined_at) AS day_no
FROM players AS p
JOIN logins AS l ON l.player_id = p.player_id
WHERE p.player_id = 143
ORDER BY l.login_at;
