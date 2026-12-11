SET NAMES utf8mb4;
-- 16장 1절 내 파일 불러오기 작은 예: my_list.csv(가짜 3행)
-- 11장 연습장 sandbox에 만든다.
USE sandbox;

-- my_list.csv 한 줄 = 한 사람
CREATE TABLE IF NOT EXISTS my_list (
  member_no   INT         NOT NULL PRIMARY KEY,
  member_name VARCHAR(20) NOT NULL,
  join_date   DATE        NOT NULL,
  memo        VARCHAR(50) NULL
);
