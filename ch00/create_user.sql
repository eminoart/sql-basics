-- 0장 실습 계정 만들기
-- root로 접속한 쿼리 창에서 한 번만 실행한다.
-- 'Study_2026' 는 책에서 쓰는 예시 비밀번호다.
-- 내 PC에서는 나만 아는 다른 비밀번호로 바꿔 쓴다.
-- study 계정은 이 책의 DB 다섯 개만 다룰 수 있다
-- (네 회사 DB + 11장 연습장 sandbox). 뜻은 11장에서 설명한다.

CREATE USER IF NOT EXISTS 'study'@'localhost'
  IDENTIFIED BY 'Study_2026';

GRANT ALL PRIVILEGES ON shop.*    TO 'study'@'localhost';
GRANT ALL PRIVILEGES ON bank.*    TO 'study'@'localhost';
GRANT ALL PRIVILEGES ON game.*    TO 'study'@'localhost';
GRANT ALL PRIVILEGES ON civic.*   TO 'study'@'localhost';
GRANT ALL PRIVILEGES ON sandbox.* TO 'study'@'localhost';

SHOW GRANTS FOR 'study'@'localhost';
