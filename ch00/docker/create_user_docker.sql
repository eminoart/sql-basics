-- 0장 실습 계정 만들기 (Docker로 MySQL을 띄운 경우)
-- ../create_user.sql 과 같고, 'localhost' 대신 '%' 만 다르다.
-- Docker 밖의 Workbench가 붙으면 서버는 접속한 곳을 localhost가
-- 아니라 Docker 내부 주소로 본다. 그래서 '%'(어디서든)로 만든다.
-- 포트를 127.0.0.1 에만 열었으니 이 PC 밖에서는 붙지 못한다.
-- 'Study_2026' 는 책에서 쓰는 예시 비밀번호다.
-- 내 PC에서는 나만 아는 다른 비밀번호로 바꿔 쓴다.

CREATE USER IF NOT EXISTS 'study'@'%'
  IDENTIFIED BY 'Study_2026';

GRANT ALL PRIVILEGES ON shop.*    TO 'study'@'%';
GRANT ALL PRIVILEGES ON bank.*    TO 'study'@'%';
GRANT ALL PRIVILEGES ON game.*    TO 'study'@'%';
GRANT ALL PRIVILEGES ON civic.*   TO 'study'@'%';
GRANT ALL PRIVILEGES ON sandbox.* TO 'study'@'%';

SHOW GRANTS FOR 'study'@'%';
