SET NAMES utf8mb4;
-- 16장 불러오기 연습 테이블 두 개 (study 계정으로 실행)
-- 11장 연습장 sandbox에 만든다(0장에서 권한을 이미 줬다).
-- 다시 실행하면 이 두 테이블만 지우고 빈 테이블로 새로 만든다.
CREATE DATABASE IF NOT EXISTS sandbox;
USE sandbox;

DROP TABLE IF EXISTS complaints_raw;
DROP TABLE IF EXISTS order_export;

-- 푸른시 민원 원본형 CSV(civic_complaints_raw.csv) 한 줄 = 민원 1건
CREATE TABLE complaints_raw (
  complaint_no   INT          NOT NULL PRIMARY KEY,
  received_date  DATE         NOT NULL,
  type_name      VARCHAR(20)  NOT NULL,
  address        VARCHAR(100) NULL,
  status         VARCHAR(10)  NOT NULL,
  processed_date DATE         NULL
);

-- 새싹마켓 주문 내보내기형 CSV(shop_orders_export.csv) 한 줄 = 주문 1건
CREATE TABLE order_export (
  order_no     INT         NOT NULL PRIMARY KEY,
  order_date   DATE        NOT NULL,
  customer_no  INT         NOT NULL,
  status       VARCHAR(10) NOT NULL,
  pay_method   VARCHAR(10) NOT NULL,
  coupon_code  VARCHAR(20) NULL,
  total_amount INT         NOT NULL
);
