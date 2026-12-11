-- 8장 Oracle 축소판: 새싹마켓 작은 판 + 푸른시 지역·인구
--                    + 다온은행 지점·계좌·거래 작은 판
-- Oracle 23ai 이상(브라우저 실습 서비스, Oracle Database Free)에서
-- 스크립트로 통째로 실행한다. 다시 실행하면 표를 지우고 새로 만든다.
-- 문장마다 칸을 나눠야 하는 서비스(dbfiddle 등)를 위해 표마다
-- INSERT ALL 한 문장으로 넣었다. 빈 줄로 나뉜 덩어리마다 문장이
-- 하나다. 새로 연 dbfiddle에는 표가 없으니 DROP 문은 건너뛴다.
-- 데이터는 MySQL의 *_mini 판과 같다(다온은행 고객 표는 뺐다:
-- 새싹마켓 customers 와 이름이 겹치기 때문).
-- 시각이 있는 열(txn_at)은 Oracle의 DATE에 시·분·초까지 담는다.

DROP TABLE IF EXISTS transactions CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS accounts CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS branches CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS population CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS regions CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS order_items CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS orders CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS customers CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS products CASCADE CONSTRAINTS;

CREATE TABLE products (
  product_id    NUMBER(10)          NOT NULL,
  product_name  VARCHAR2(50 CHAR)   NOT NULL,
  category      VARCHAR2(10 CHAR)   NOT NULL,
  price         NUMBER(10)          NOT NULL,
  CONSTRAINT products_pk PRIMARY KEY (product_id)
);

CREATE TABLE customers (
  customer_id   NUMBER(10)          NOT NULL,
  name          VARCHAR2(20 CHAR)   NOT NULL,
  grade         VARCHAR2(10 CHAR),
  city          VARCHAR2(10 CHAR)   NOT NULL,
  join_date     DATE                NOT NULL,
  CONSTRAINT customers_pk PRIMARY KEY (customer_id)
);

CREATE TABLE orders (
  order_id        NUMBER(10)          NOT NULL,
  customer_id     NUMBER(10)          NOT NULL,
  order_date      DATE                NOT NULL,
  status          VARCHAR2(10 CHAR)   NOT NULL,
  pay_method      VARCHAR2(10 CHAR)   NOT NULL,
  coupon_code     VARCHAR2(20 CHAR),
  total_amount    NUMBER(10)          NOT NULL,
  delivered_date  DATE,
  CONSTRAINT orders_pk PRIMARY KEY (order_id)
);

CREATE TABLE order_items (
  order_item_id  NUMBER(10)  NOT NULL,
  order_id       NUMBER(10)  NOT NULL,
  product_id     NUMBER(10)  NOT NULL,
  quantity       NUMBER(10)  NOT NULL,
  unit_price     NUMBER(10)  NOT NULL,
  CONSTRAINT order_items_pk PRIMARY KEY (order_item_id),
  CONSTRAINT order_items_order_fk FOREIGN KEY (order_id)
    REFERENCES orders (order_id),
  CONSTRAINT order_items_product_fk FOREIGN KEY (product_id)
    REFERENCES products (product_id)
);

CREATE TABLE regions (
  region_id     NUMBER(10)          NOT NULL,
  region_name   VARCHAR2(20 CHAR)   NOT NULL,
  region_level  VARCHAR2(5 CHAR)    NOT NULL,
  parent_id     NUMBER(10),
  CONSTRAINT regions_pk PRIMARY KEY (region_id),
  CONSTRAINT regions_parent_fk FOREIGN KEY (parent_id)
    REFERENCES regions (region_id)
);

CREATE TABLE population (
  region_id   NUMBER(10)  NOT NULL,
  year        NUMBER(4)   NOT NULL,
  population  NUMBER(10)  NOT NULL,
  households  NUMBER(10)  NOT NULL,
  CONSTRAINT population_pk PRIMARY KEY (region_id, year),
  CONSTRAINT population_region_fk FOREIGN KEY (region_id)
    REFERENCES regions (region_id)
);

CREATE TABLE branches (
  branch_id    NUMBER(10)          NOT NULL,
  branch_name  VARCHAR2(20 CHAR)   NOT NULL,
  region       VARCHAR2(10 CHAR)   NOT NULL,
  opened_date  DATE                NOT NULL,
  CONSTRAINT branches_pk PRIMARY KEY (branch_id)
);

CREATE TABLE accounts (
  account_id     NUMBER(10)          NOT NULL,
  customer_id    NUMBER(10)          NOT NULL,
  branch_id      NUMBER(10)          NOT NULL,
  product_type   VARCHAR2(10 CHAR)   NOT NULL,
  interest_rate  NUMBER(4,2),
  opened_date    DATE                NOT NULL,
  closed_date    DATE,
  balance        NUMBER(15)          NOT NULL,
  CONSTRAINT accounts_pk PRIMARY KEY (account_id),
  CONSTRAINT accounts_branch_fk FOREIGN KEY (branch_id)
    REFERENCES branches (branch_id)
);

CREATE TABLE transactions (
  txn_id         NUMBER(10)          NOT NULL,
  account_id     NUMBER(10)          NOT NULL,
  txn_at         DATE                NOT NULL,
  txn_type       VARCHAR2(10 CHAR)   NOT NULL,
  amount         NUMBER(15)          NOT NULL,
  balance_after  NUMBER(15)          NOT NULL,
  transfer_id    NUMBER(10),
  channel        VARCHAR2(10 CHAR)   NOT NULL,
  CONSTRAINT transactions_pk PRIMARY KEY (txn_id),
  CONSTRAINT transactions_account_fk FOREIGN KEY (account_id)
    REFERENCES accounts (account_id)
);

-- shop.products: 40행
INSERT ALL
  INTO products (product_id, product_name, category, price)
    VALUES (101, '기본 반팔 티셔츠', '의류', 12900)
  INTO products (product_id, product_name, category, price)
    VALUES (102, '오버핏 긴팔 티셔츠', '의류', 19900)
  INTO products (product_id, product_name, category, price)
    VALUES (103, '스트라이프 티셔츠', '의류', 17900)
  INTO products (product_id, product_name, category, price)
    VALUES (104, '와이드 데님 팬츠', '의류', 39900)
  INTO products (product_id, product_name, category, price)
    VALUES (105, '코튼 조거 팬츠', '의류', 29900)
  INTO products (product_id, product_name, category, price)
    VALUES (106, '경량 패딩 조끼', '의류', 49900)
  INTO products (product_id, product_name, category, price)
    VALUES (107, '니트 가디건', '의류', 45900)
  INTO products (product_id, product_name, category, price)
    VALUES (108, '후드 집업', '의류', 42900)
  INTO products (product_id, product_name, category, price)
    VALUES (109, '린넨 셔츠', '의류', 34900)
  INTO products (product_id, product_name, category, price)
    VALUES (110, '제주 감귤 3kg', '식품', 18900)
  INTO products (product_id, product_name, category, price)
    VALUES (111, '드립백 커피 20개입', '식품', 16900)
  INTO products (product_id, product_name, category, price)
    VALUES (112, '그래놀라 500g', '식품', 9900)
  INTO products (product_id, product_name, category, price)
    VALUES (113, '견과류 한 줌 30봉', '식품', 24900)
  INTO products (product_id, product_name, category, price)
    VALUES (114, '꿀 유자차 1kg', '식품', 11900)
  INTO products (product_id, product_name, category, price)
    VALUES (115, '유기농 현미 2kg', '식품', 15900)
  INTO products (product_id, product_name, category, price)
    VALUES (116, '올리브유 500ml', '식품', 21900)
  INTO products (product_id, product_name, category, price)
    VALUES (117, '즉석 미역국 10개입', '식품', 13900)
  INTO products (product_id, product_name, category, price)
    VALUES (118, '순면 수건 5장', '생활', 22900)
  INTO products (product_id, product_name, category, price)
    VALUES (119, '스테인리스 텀블러', '생활', 18900)
  INTO products (product_id, product_name, category, price)
    VALUES (120, '규조토 발매트', '생활', 14900)
  INTO products (product_id, product_name, category, price)
    VALUES (121, '세탁 세제 3L', '생활', 16900)
  INTO products (product_id, product_name, category, price)
    VALUES (122, '무선 핸디 청소기', '생활', 89000)
  INTO products (product_id, product_name, category, price)
    VALUES (123, '극세사 행주 10매', '생활', 6900)
  INTO products (product_id, product_name, category, price)
    VALUES (124, '원목 수납 선반', '생활', 34900)
  INTO products (product_id, product_name, category, price)
    VALUES (125, '무선 이어폰', '디지털', 59000)
  INTO products (product_id, product_name, category, price)
    VALUES (126, '무선 마우스', '디지털', 24900)
  INTO products (product_id, product_name, category, price)
    VALUES (127, 'USB-C 충전 케이블', '디지털', 7900)
  INTO products (product_id, product_name, category, price)
    VALUES (128, '블루투스 키보드', '디지털', 39900)
  INTO products (product_id, product_name, category, price)
    VALUES (129, '노트북 거치대', '디지털', 29900)
  INTO products (product_id, product_name, category, price)
    VALUES (130, '보조배터리 10000mAh', '디지털', 32900)
  INTO products (product_id, product_name, category, price)
    VALUES (131, '스마트폰 삼각대', '디지털', 19900)
  INTO products (product_id, product_name, category, price)
    VALUES (132, '블루투스 스피커', '디지털', 49000)
  INTO products (product_id, product_name, category, price)
    VALUES (133, '데이터 문해력 첫걸음', '도서', 16800)
  INTO products (product_id, product_name, category, price)
    VALUES (134, '그림으로 보는 통계', '도서', 18000)
  INTO products (product_id, product_name, category, price)
    VALUES (135, '주말 여행 지도책', '도서', 21000)
  INTO products (product_id, product_name, category, price)
    VALUES (136, '하루 한 장 영어', '도서', 14400)
  INTO products (product_id, product_name, category, price)
    VALUES (137, '처음 만나는 경제', '도서', 17000)
  INTO products (product_id, product_name, category, price)
    VALUES (138, '커피 한 잔의 경제학', '도서', 15800)
  INTO products (product_id, product_name, category, price)
    VALUES (139, '식물 키우는 법', '도서', 16000)
  INTO products (product_id, product_name, category, price)
    VALUES (140, '어린이 과학 퀴즈', '도서', 13500)
SELECT * FROM dual;

-- shop.customers: 41행
INSERT ALL
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (4, '오지경', '실버', '경기', DATE '2024-01-09')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (8, '한윤지', '실버', '인천', DATE '2025-03-23')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (10, '윤하호', '실버', '인천', DATE '2024-06-09')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (14, '전채율', '일반', '서울', DATE '2024-11-12')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (22, '안아현', '실버', '인천', DATE '2024-03-24')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (28, '송혜수', '일반', '경기', DATE '2025-11-07')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (30, '한주서', NULL, '대전', DATE '2025-09-03')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (31, '문태영', '골드', '경기', DATE '2024-05-08')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (37, '김경율', '일반', '서울', DATE '2024-05-17')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (47, '홍현아', '일반', '제주', DATE '2024-10-12')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (48, '권수원', '실버', '서울', DATE '2024-05-02')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (51, '손지도', '골드', '광주', DATE '2024-02-16')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (63, '강진수', '일반', '서울', DATE '2025-11-24')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (65, '한하빈', 'VIP', '서울', DATE '2024-06-29')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (66, '신주경', 'VIP', '경기', DATE '2026-06-15')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (67, '김유아', 'VIP', '광주', DATE '2026-03-17')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (72, '황태연', '실버', '경기', DATE '2026-07-28')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (74, '권우현', '실버', '서울', DATE '2025-06-18')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (83, '고준율', '실버', '경기', DATE '2025-01-23')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (95, '권민빈', '실버', '경기', DATE '2024-11-22')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (99, '조도빈', '일반', '경기', DATE '2025-02-03')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (101, '한주민', '실버', '인천', DATE '2024-08-29')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (108, '김우은', '골드', '대전', DATE '2024-05-27')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (113, '윤서경', '실버', '경기', DATE '2025-08-24')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (115, '안주연', '실버', '서울', DATE '2025-02-22')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (122, '오진예', '실버', '강원', DATE '2025-06-13')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (123, '안채주', '골드', '서울', DATE '2026-06-24')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (135, '송예원', 'VIP', '대전', DATE '2024-04-09')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (138, '임아은', '실버', '서울', DATE '2025-05-03')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (140, '송은태', '일반', '서울', DATE '2024-11-01')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (156, '장하현', '일반', '서울', DATE '2024-07-14')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (163, '황현하', '일반', '경기', DATE '2026-03-22')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (166, '송아연', '일반', '경기', DATE '2024-07-22')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (168, '김은예', '실버', '서울', DATE '2026-07-04')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (176, '권호빈', '일반', '인천', DATE '2026-05-13')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (179, '손수우', '실버', '경기', DATE '2026-06-13')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (181, '최윤도', '일반', '경기', DATE '2024-10-06')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (192, '조태현', '골드', '경기', DATE '2025-05-22')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (197, '서서준', 'VIP', '인천', DATE '2024-10-15')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (198, '송하율', '일반', '강원', DATE '2024-09-13')
  INTO customers (customer_id, name, grade, city, join_date)
    VALUES (200, '안태윤', '실버', '서울', DATE '2024-05-30')
SELECT * FROM dual;

-- shop.orders: 43행
INSERT ALL
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10001, 113, DATE '2026-07-01', '완료', '카드', NULL, 59000,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10002, 72, DATE '2026-07-01', '완료', '계좌이체', NULL, 52700,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10003, 99, DATE '2026-07-01', '취소', '카드', NULL, 12900, NULL)
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10004, 47, DATE '2026-07-01', '완료', '카드', NULL, 45900,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10005, 83, DATE '2026-07-01', '완료', '카드', NULL, 50800,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10006, 163, DATE '2026-07-01', '완료', '카드', NULL, 76400,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10007, 8, DATE '2026-07-01', '완료', '카드', NULL, 29900,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10008, 66, DATE '2026-07-01', '취소', '카드', 'WELCOME10', 64900, NULL)
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10009, 123, DATE '2026-07-01', '완료', '카드', NULL, 57700,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10010, 122, DATE '2026-07-01', '완료', '카드', NULL, 24900,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10011, 51, DATE '2026-07-02', '완료', '간편결제', NULL, 16000,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10012, 101, DATE '2026-07-02', '완료', '간편결제', NULL, 51700,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10013, 101, DATE '2026-07-02', '취소', '간편결제', 'WELCOME10', 43500,
            NULL)
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10014, 179, DATE '2026-07-02', '완료', '간편결제', NULL, 29900,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10015, 37, DATE '2026-07-02', '완료', '카드', NULL, 6900,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10016, 140, DATE '2026-07-02', '환불', '간편결제', NULL, 18900,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10017, 197, DATE '2026-07-02', '완료', '카드', NULL, 18900,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10018, 22, DATE '2026-07-02', '완료', '카드', 'WELCOME10', 78800,
            DATE '2026-07-06')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10019, 176, DATE '2026-07-02', '완료', '간편결제', 'FALL2026', 71800,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10020, 28, DATE '2026-07-02', '완료', '간편결제', 'WELCOME10', 66700,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10021, 166, DATE '2026-07-02', '완료', '카드', NULL, 129200,
            DATE '2026-07-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10022, 4, DATE '2026-07-02', '완료', '계좌이체', NULL, 135700,
            DATE '2026-07-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10023, 138, DATE '2026-07-03', '완료', '카드', NULL, 92600,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10024, 115, DATE '2026-07-03', '완료', '카드', 'FALL2026', 139500,
            DATE '2026-07-05')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10025, 63, DATE '2026-07-03', '완료', '간편결제', NULL, 41800,
            DATE '2026-07-06')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10107, 30, DATE '2026-07-10', '완료', '간편결제', 'WELCOME10', 36800,
            DATE '2026-07-13')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10211, 31, DATE '2026-07-19', '완료', '간편결제', NULL, 91500,
            DATE '2026-07-22')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (10653, 902, DATE '2026-08-23', '완료', '간편결제', 'WELCOME10', 159800,
            DATE '2026-08-25')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11482, 168, DATE '2026-11-01', '완료', '카드', NULL, 138800,
            DATE '2026-11-02')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11483, 181, DATE '2026-11-01', '완료', '계좌이체', 'NOV11', 105900,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11484, 200, DATE '2026-11-01', '완료', '카드', NULL, 43800,
            DATE '2026-11-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11485, 156, DATE '2026-11-01', '완료', '간편결제', 'WELCOME10', 15800,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11486, 198, DATE '2026-11-01', '완료', '간편결제', NULL, 24900,
            DATE '2026-11-02')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11487, 902, DATE '2026-11-01', '완료', '카드', NULL, 103900,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11488, 176, DATE '2026-11-01', '완료', '카드', NULL, 49800,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11489, 192, DATE '2026-11-01', '완료', '카드', NULL, 49900,
            DATE '2026-11-02')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11490, 66, DATE '2026-11-01', '완료', '카드', 'NOV11', 67800,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11491, 95, DATE '2026-11-01', '취소', '간편결제', NULL, 43600, NULL)
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11492, 74, DATE '2026-11-01', '완료', '카드', NULL, 60700,
            DATE '2026-11-02')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11493, 108, DATE '2026-11-01', '환불', '간편결제', NULL, 15800,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11494, 67, DATE '2026-11-01', '완료', '계좌이체', 'VIPONLY', 45900,
            DATE '2026-11-03')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11495, 135, DATE '2026-11-01', '완료', '간편결제', 'WELCOME10', 18000,
            DATE '2026-11-04')
  INTO orders
    (order_id, customer_id, order_date, status, pay_method, coupon_code,
     total_amount, delivered_date)
    VALUES (11496, 51, DATE '2026-11-01', '완료', '카드', 'FALL2026', 89000,
            DATE '2026-11-03')
SELECT * FROM dual;

-- shop.order_items: 86행
INSERT ALL
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (1, 10001, 125, 1, 59000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2, 10002, 121, 2, 16900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (3, 10002, 110, 1, 18900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (4, 10003, 101, 1, 12900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (5, 10004, 107, 1, 45900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (6, 10005, 112, 1, 9900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (7, 10005, 139, 1, 16000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (8, 10005, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (9, 10006, 133, 1, 16800)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (10, 10006, 101, 1, 12900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (11, 10006, 118, 1, 22900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (12, 10006, 114, 2, 11900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (13, 10007, 105, 1, 29900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (14, 10008, 117, 1, 13900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (15, 10008, 137, 3, 17000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (16, 10009, 103, 2, 17900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (17, 10009, 116, 1, 21900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (18, 10010, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (19, 10011, 139, 1, 16000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (20, 10012, 121, 1, 16900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (21, 10012, 103, 1, 17900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (22, 10012, 111, 1, 16900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (23, 10013, 133, 1, 16800)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (24, 10013, 123, 2, 6900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (25, 10013, 101, 1, 12900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (26, 10014, 105, 1, 29900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (27, 10015, 123, 1, 6900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (28, 10016, 110, 1, 18900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (29, 10017, 119, 1, 18900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (30, 10018, 129, 1, 29900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (31, 10018, 139, 1, 16000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (32, 10018, 130, 1, 32900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (33, 10019, 127, 1, 7900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (34, 10019, 140, 1, 13500)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (35, 10019, 133, 3, 16800)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (36, 10020, 115, 2, 15900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (37, 10020, 124, 1, 34900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (38, 10021, 133, 2, 16800)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (39, 10021, 104, 1, 39900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (40, 10021, 129, 1, 29900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (41, 10021, 101, 2, 12900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (42, 10022, 119, 2, 18900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (43, 10022, 123, 1, 6900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (44, 10022, 132, 1, 49000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (45, 10022, 135, 2, 21000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (46, 10023, 110, 1, 18900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (47, 10023, 111, 2, 16900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (48, 10023, 128, 1, 39900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (49, 10024, 103, 3, 17900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (50, 10024, 107, 1, 45900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (51, 10024, 128, 1, 39900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (52, 10025, 115, 1, 15900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (53, 10025, 127, 1, 7900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (54, 10025, 134, 1, 18000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (208, 10107, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (209, 10107, 114, 1, 11900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (390, 10211, 115, 2, 15900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (391, 10211, 117, 1, 13900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (392, 10211, 126, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (393, 10211, 116, 1, 21900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (1125, 10653, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (1126, 10653, 122, 1, 89000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (1127, 10653, 107, 1, 45900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2526, 11482, 125, 2, 59000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2527, 11482, 127, 1, 7900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2528, 11482, 101, 1, 12900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2529, 11483, 118, 1, 22900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2530, 11483, 102, 2, 19900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2531, 11483, 136, 3, 14400)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2532, 11484, 116, 2, 21900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2533, 11485, 127, 2, 7900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2534, 11486, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2535, 11487, 106, 1, 49900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2536, 11487, 134, 3, 18000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2537, 11488, 113, 2, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2538, 11489, 106, 1, 49900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2539, 11490, 108, 1, 42900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2540, 11490, 113, 1, 24900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2541, 11491, 118, 1, 22900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2542, 11491, 123, 3, 6900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2543, 11492, 116, 2, 21900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2544, 11492, 121, 1, 16900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2545, 11493, 138, 1, 15800)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2546, 11494, 107, 1, 45900)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2547, 11495, 134, 1, 18000)
  INTO order_items
    (order_item_id, order_id, product_id, quantity, unit_price)
    VALUES (2548, 11496, 122, 1, 89000)
SELECT * FROM dual;

-- civic.regions: 29행
INSERT ALL
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (1, '푸른시', '시', NULL)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (10, '햇빛구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (101, '달빛동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (102, '이슬동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (103, '솔방울동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (104, '꽃잎동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (105, '새벽동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (106, '노을동', '동', 10)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (20, '강물구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (201, '물결동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (202, '나루동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (203, '조약돌동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (204, '갈대동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (205, '물새동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (206, '모래톱동', '동', 20)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (30, '솔숲구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (301, '도토리동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (302, '산새동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (303, '단풍동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (304, '옹달샘동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (305, '오솔길동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (306, '숲속동', '동', 30)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (40, '바람구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (401, '돌개동', '동', 40)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (402, '구름동', '동', 40)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (403, '연날리기동', '동', 40)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (404, '바람개비동', '동', 40)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (405, '하늬동', '동', 40)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (406, '들바람동', '동', 40)
SELECT * FROM dual;

-- civic.population: 72행
INSERT ALL
  INTO population (region_id, year, population, households)
    VALUES (101, 2024, 22321, 10056)
  INTO population (region_id, year, population, households)
    VALUES (101, 2025, 22546, 10413)
  INTO population (region_id, year, population, households)
    VALUES (101, 2026, 22681, 9812)
  INTO population (region_id, year, population, households)
    VALUES (102, 2024, 23656, 9981)
  INTO population (region_id, year, population, households)
    VALUES (102, 2025, 23783, 10667)
  INTO population (region_id, year, population, households)
    VALUES (102, 2026, 23798, 9928)
  INTO population (region_id, year, population, households)
    VALUES (103, 2024, 18585, 8354)
  INTO population (region_id, year, population, households)
    VALUES (103, 2025, 18642, 7494)
  INTO population (region_id, year, population, households)
    VALUES (103, 2026, 18655, 8249)
  INTO population (region_id, year, population, households)
    VALUES (104, 2024, 16353, 7453)
  INTO population (region_id, year, population, households)
    VALUES (104, 2025, 16440, 7363)
  INTO population (region_id, year, population, households)
    VALUES (104, 2026, 16642, 7050)
  INTO population (region_id, year, population, households)
    VALUES (105, 2024, 13181, 5290)
  INTO population (region_id, year, population, households)
    VALUES (105, 2025, 13291, 5488)
  INTO population (region_id, year, population, households)
    VALUES (105, 2026, 13402, 5795)
  INTO population (region_id, year, population, households)
    VALUES (106, 2024, 20698, 9477)
  INTO population (region_id, year, population, households)
    VALUES (106, 2025, 20927, 8808)
  INTO population (region_id, year, population, households)
    VALUES (106, 2026, 21119, 9244)
  INTO population (region_id, year, population, households)
    VALUES (201, 2024, 24359, 10741)
  INTO population (region_id, year, population, households)
    VALUES (201, 2025, 24402, 11414)
  INTO population (region_id, year, population, households)
    VALUES (201, 2026, 24244, 10754)
  INTO population (region_id, year, population, households)
    VALUES (202, 2024, 20454, 8966)
  INTO population (region_id, year, population, households)
    VALUES (202, 2025, 20026, 8474)
  INTO population (region_id, year, population, households)
    VALUES (202, 2026, 19699, 8361)
  INTO population (region_id, year, population, households)
    VALUES (203, 2024, 11068, 4598)
  INTO population (region_id, year, population, households)
    VALUES (203, 2025, 10800, 4590)
  INTO population (region_id, year, population, households)
    VALUES (203, 2026, 10628, 4885)
  INTO population (region_id, year, population, households)
    VALUES (204, 2024, 20840, 8416)
  INTO population (region_id, year, population, households)
    VALUES (204, 2025, 20495, 8637)
  INTO population (region_id, year, population, households)
    VALUES (204, 2026, 20288, 8340)
  INTO population (region_id, year, population, households)
    VALUES (205, 2024, 31547, 13425)
  INTO population (region_id, year, population, households)
    VALUES (205, 2025, 31268, 14473)
  INTO population (region_id, year, population, households)
    VALUES (205, 2026, 31201, 13943)
  INTO population (region_id, year, population, households)
    VALUES (206, 2024, 24707, 10537)
  INTO population (region_id, year, population, households)
    VALUES (206, 2025, 24430, 10966)
  INTO population (region_id, year, population, households)
    VALUES (206, 2026, 24042, 10804)
  INTO population (region_id, year, population, households)
    VALUES (301, 2024, 18636, 7474)
  INTO population (region_id, year, population, households)
    VALUES (301, 2025, 22035, 9046)
  INTO population (region_id, year, population, households)
    VALUES (301, 2026, 25980, 11345)
  INTO population (region_id, year, population, households)
    VALUES (302, 2024, 28833, 12095)
  INTO population (region_id, year, population, households)
    VALUES (302, 2025, 29774, 12525)
  INTO population (region_id, year, population, households)
    VALUES (302, 2026, 30707, 12429)
  INTO population (region_id, year, population, households)
    VALUES (303, 2024, 22267, 10425)
  INTO population (region_id, year, population, households)
    VALUES (303, 2025, 23108, 9553)
  INTO population (region_id, year, population, households)
    VALUES (303, 2026, 23786, 9588)
  INTO population (region_id, year, population, households)
    VALUES (304, 2024, 8794, 3571)
  INTO population (region_id, year, population, households)
    VALUES (304, 2025, 9050, 3830)
  INTO population (region_id, year, population, households)
    VALUES (304, 2026, 9307, 4149)
  INTO population (region_id, year, population, households)
    VALUES (305, 2024, 19223, 9134)
  INTO population (region_id, year, population, households)
    VALUES (305, 2025, 19748, 9371)
  INTO population (region_id, year, population, households)
    VALUES (305, 2026, 20299, 8474)
  INTO population (region_id, year, population, households)
    VALUES (306, 2024, 9501, 4315)
  INTO population (region_id, year, population, households)
    VALUES (306, 2025, 9753, 4432)
  INTO population (region_id, year, population, households)
    VALUES (306, 2026, 10055, 4109)
  INTO population (region_id, year, population, households)
    VALUES (401, 2024, 14788, 6663)
  INTO population (region_id, year, population, households)
    VALUES (401, 2025, 14750, 6006)
  INTO population (region_id, year, population, households)
    VALUES (401, 2026, 14693, 6302)
  INTO population (region_id, year, population, households)
    VALUES (402, 2024, 19216, 8169)
  INTO population (region_id, year, population, households)
    VALUES (402, 2025, 19320, 8957)
  INTO population (region_id, year, population, households)
    VALUES (402, 2026, 19298, 7768)
  INTO population (region_id, year, population, households)
    VALUES (403, 2024, 21865, 8749)
  INTO population (region_id, year, population, households)
    VALUES (403, 2025, 21651, 9167)
  INTO population (region_id, year, population, households)
    VALUES (403, 2026, 21514, 9984)
  INTO population (region_id, year, population, households)
    VALUES (404, 2024, 9998, 4334)
  INTO population (region_id, year, population, households)
    VALUES (404, 2025, 10008, 4488)
  INTO population (region_id, year, population, households)
    VALUES (404, 2026, 10050, 4573)
  INTO population (region_id, year, population, households)
    VALUES (405, 2024, 16073, 7437)
  INTO population (region_id, year, population, households)
    VALUES (405, 2025, 16058, 7562)
  INTO population (region_id, year, population, households)
    VALUES (405, 2026, 16041, 7122)
  INTO population (region_id, year, population, households)
    VALUES (406, 2024, 12023, 5175)
  INTO population (region_id, year, population, households)
    VALUES (406, 2025, 12135, 5424)
  INTO population (region_id, year, population, households)
    VALUES (406, 2026, 12213, 4893)
SELECT * FROM dual;

-- bank.branches: 8행
INSERT ALL
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (1, '본점', '서울', DATE '2005-03-02')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (2, '한빛지점', '서울', DATE '2009-06-15')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (3, '새솔지점', '경기', DATE '2012-09-03')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (4, '은하수지점', '경기', DATE '2016-04-11')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (5, '파도지점', '부산', DATE '2010-02-22')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (6, '들녘지점', '대구', DATE '2014-11-07')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (7, '솔바람지점', '광주', DATE '2018-08-20')
  INTO branches (branch_id, branch_name, region, opened_date)
    VALUES (8, '디지털지점', '온라인', DATE '2021-01-04')
SELECT * FROM dual;

-- bank.accounts: 14행
INSERT ALL
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10001, 1, 3, '입출금', NULL, DATE '2019-01-03', NULL, 680000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10002, 2, 7, '입출금', NULL, DATE '2026-04-03', NULL, 395300)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10003, 2, 7, '입출금', NULL, DATE '2024-09-07', NULL, 2976900)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10004, 2, 7, '적금', 3.1, DATE '2019-10-20', NULL, 3300000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10007, 4, 7, '입출금', NULL, DATE '2022-03-10', NULL, 240000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10008, 5, 5, '입출금', NULL, DATE '2023-05-20', NULL, 7812500)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10009, 6, 3, '입출금', NULL, DATE '2019-03-08', NULL, 1710600)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10016, 10, 5, '입출금', NULL, DATE '2026-05-23', NULL, 1550000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10017, 11, 4, '입출금', NULL, DATE '2026-03-17', NULL, 484600)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10019, 13, 7, '입출금', NULL, DATE '2025-04-17', NULL, 1450000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10020, 13, 7, '예금', 2.9, DATE '2025-04-13', NULL, 29300000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10024, 15, 3, '입출금', NULL, DATE '2023-07-27', NULL, 3610000)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10025, 16, 3, '입출금', NULL, DATE '2022-04-10', NULL, 3072800)
  INTO accounts
    (account_id, customer_id, branch_id, product_type, interest_rate,
     opened_date, closed_date, balance)
    VALUES (10078, 48, 2, '입출금', NULL, DATE '2025-07-03', DATE '2025-12-05', 0)
SELECT * FROM dual;

-- bank.transactions: 58행
INSERT ALL
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (440, 10004, TIMESTAMP '2026-07-16 09:00:00', '입금', 500000, 1300000,
            NULL, '자동이체')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (474, 10009, TIMESTAMP '2026-07-17 09:29:52', '입금', 100000, 1410000,
            NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (527, 10009, TIMESTAMP '2026-07-18 19:15:36', '입금', 1004700,
            2414700, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (537, 10016, TIMESTAMP '2026-07-19 09:21:25', '출금', 500000, 1340000,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (703, 10001, TIMESTAMP '2026-07-24 10:09:23', '이체출금', 100000,
            3080000, 35, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (725, 10024, TIMESTAMP '2026-07-25 06:21:00', '이체출금', 100000,
            3610000, 37, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (848, 10008, TIMESTAMP '2026-07-28 20:11:52', '출금', 20000, 3830000,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (913, 10025, TIMESTAMP '2026-07-31 09:45:24', '출금', 50000, 3260000,
            NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1133, 10016, TIMESTAMP '2026-08-07 19:45:59', '출금', 20000, 1320000,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1139, 10002, TIMESTAMP '2026-08-08 04:09:03', '출금', 57400, 212600,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1174, 10001, TIMESTAMP '2026-08-09 09:55:56', '이체출금', 3000000,
            80000, 67, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1180, 10008, TIMESTAMP '2026-08-09 11:01:42', '출금', 57200, 3772800,
            NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1222, 10009, TIMESTAMP '2026-08-10 20:36:48', '출금', 500000,
            1914700, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1302, 10019, TIMESTAMP '2026-08-13 12:20:18', '입금', 300000,
            2460000, NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1402, 10004, TIMESTAMP '2026-08-16 09:00:00', '입금', 500000,
            1800000, NULL, '자동이체')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1459, 10025, TIMESTAMP '2026-08-17 14:42:47', '이체입금', 50000,
            3310000, 81, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1638, 10008, TIMESTAMP '2026-08-23 11:37:26', '입금', 1003400,
            4776200, NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1640, 10016, TIMESTAMP '2026-08-23 12:05:30', '이체출금', 100000,
            1220000, 90, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1783, 10008, TIMESTAMP '2026-08-27 22:27:27', '이체입금', 300000,
            5076200, 102, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1871, 10016, TIMESTAMP '2026-08-30 20:46:47', '이체입금', 200000,
            1420000, 109, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1904, 10019, TIMESTAMP '2026-09-01 08:03:59', '출금', 300000,
            2160000, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1952, 10008, TIMESTAMP '2026-09-02 09:37:50', '이체입금', 3000000,
            8076200, 114, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (1963, 10019, TIMESTAMP '2026-09-02 15:24:43', '입금', 10000, 2170000,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2019, 10001, TIMESTAMP '2026-09-03 18:26:58', '이체입금', 100000,
            180000, 117, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2117, 10001, TIMESTAMP '2026-09-06 12:19:00', '이체입금', 300000,
            480000, 123, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2139, 10017, TIMESTAMP '2026-09-07 04:41:43', '이체출금', 1500000,
            620000, 126, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2235, 10017, TIMESTAMP '2026-09-09 15:05:39', '출금', 20000, 600000,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2326, 10008, TIMESTAMP '2026-09-12 10:00:36', '이체출금', 300000,
            7776200, 134, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2359, 10016, TIMESTAMP '2026-09-13 12:03:46', '입금', 100000,
            1520000, NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2457, 10003, TIMESTAMP '2026-09-16 07:14:46', '입금', 500000,
            3150000, NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2461, 10004, TIMESTAMP '2026-09-16 09:00:00', '입금', 500000,
            2300000, NULL, '자동이체')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2683, 10009, TIMESTAMP '2026-09-23 11:33:30', '입금', 500000,
            2414700, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2768, 10019, TIMESTAMP '2026-09-25 17:31:13', '이체출금', 200000,
            1970000, 155, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2772, 10008, TIMESTAMP '2026-09-25 19:08:37', '입금', 36300, 7812500,
            NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2865, 10025, TIMESTAMP '2026-09-28 16:25:15', '입금', 32800, 3342800,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2897, 10009, TIMESTAMP '2026-09-29 18:42:47', '출금', 57300, 2357400,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (2959, 10025, TIMESTAMP '2026-10-01 15:05:19', '이체출금', 200000,
            3142800, 167, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3062, 10003, TIMESTAMP '2026-10-04 08:38:05', '출금', 500000,
            2650000, NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3077, 10025, TIMESTAMP '2026-10-04 12:49:11', '출금', 50000, 3092800,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3138, 10019, TIMESTAMP '2026-10-06 02:52:51', '출금', 20000, 1950000,
            NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3145, 10003, TIMESTAMP '2026-10-06 10:19:54', '입금', 20000, 2670000,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3306, 10001, TIMESTAMP '2026-10-11 09:45:34', '이체입금', 200000,
            680000, 187, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3473, 10004, TIMESTAMP '2026-10-16 09:00:00', '입금', 500000,
            2800000, NULL, '자동이체')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3488, 10025, TIMESTAMP '2026-10-16 13:51:43', '출금', 20000, 3072800,
            NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3666, 10017, TIMESTAMP '2026-10-21 16:57:35', '출금', 15400, 584600,
            NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3866, 10002, TIMESTAMP '2026-10-27 13:43:20', '출금', 20000, 192600,
            NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (3948, 10009, TIMESTAMP '2026-10-30 05:15:41', '이체입금', 50000,
            2407400, 213, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4258, 10009, TIMESTAMP '2026-11-08 14:50:46', '출금', 109000,
            2298400, NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4298, 10009, TIMESTAMP '2026-11-09 16:20:19', '입금', 308700,
            2607100, NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4317, 10009, TIMESTAMP '2026-11-10 09:19:28', '출금', 1000000,
            1607100, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4435, 10017, TIMESTAMP '2026-11-13 09:51:41', '출금', 100000, 484600,
            NULL, '모바일')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4453, 10002, TIMESTAMP '2026-11-13 18:30:13', '입금', 202700, 395300,
            NULL, '인터넷')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4518, 10009, TIMESTAMP '2026-11-15 11:26:35', '입금', 203500,
            1810600, NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4529, 10016, TIMESTAMP '2026-11-15 18:42:43', '입금', 30000, 1550000,
            NULL, '창구')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4537, 10004, TIMESTAMP '2026-11-16 09:00:00', '입금', 500000,
            3300000, NULL, '자동이체')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4669, 10009, TIMESTAMP '2026-11-19 22:33:14', '출금', 100000,
            1710600, NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (4929, 10003, TIMESTAMP '2026-11-26 14:39:39', '입금', 306900,
            2976900, NULL, 'ATM')
  INTO transactions
    (txn_id, account_id, txn_at, txn_type, amount, balance_after,
     transfer_id, channel)
    VALUES (5062, 10019, TIMESTAMP '2026-11-30 18:03:57', '이체출금', 500000,
            1450000, 274, '모바일')
SELECT * FROM dual;

COMMIT;
