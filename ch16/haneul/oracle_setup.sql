-- 16장 하늘 절: 방언 바꾸기 확인용 Oracle 작은 판
-- data/mini/civic_mini.sql의 regions 29행·complaints 80행을
-- Oracle로 옮겼다(값 같음). MySQL의 빈 글자('')는 Oracle에서
-- NULL이 되므로 처음부터 NULL로 적었다(주소 5행, 처리일 3행).
-- dbfiddle Oracle 26ai에 문장 하나씩 칸으로 넣는다.
-- 8장 oracle_setup.sql을 넣은 곳이면 regions를 지우고 새로 만든다.

DROP TABLE IF EXISTS complaints CASCADE CONSTRAINTS;

DROP TABLE IF EXISTS regions CASCADE CONSTRAINTS;

CREATE TABLE regions (
  region_id     NUMBER(10)          NOT NULL,
  region_name   VARCHAR2(20 CHAR)   NOT NULL,
  region_level  VARCHAR2(5 CHAR)    NOT NULL,
  parent_id     NUMBER(10),
  CONSTRAINT regions_pk PRIMARY KEY (region_id),
  CONSTRAINT regions_parent_fk FOREIGN KEY (parent_id)
    REFERENCES regions (region_id)
);

-- received_at은 DATE(시·분·초까지 담김), processed_date는 글자 열
CREATE TABLE complaints (
  complaint_id    NUMBER(10)          NOT NULL,
  received_at     DATE                NOT NULL,
  type_id         NUMBER(10)          NOT NULL,
  region_id       NUMBER(10),
  address         VARCHAR2(100 CHAR),
  channel         VARCHAR2(10 CHAR)   NOT NULL,
  status          VARCHAR2(10 CHAR)   NOT NULL,
  processed_date  VARCHAR2(10 CHAR),
  CONSTRAINT complaints_pk PRIMARY KEY (complaint_id),
  CONSTRAINT complaints_region_fk FOREIGN KEY (region_id)
    REFERENCES regions (region_id)
);

-- regions: 29행
INSERT ALL
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (1, '푸른시', '시', NULL)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (10, '햇빛구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (20, '강물구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (30, '솔숲구', '구', 1)
  INTO regions (region_id, region_name, region_level, parent_id)
    VALUES (40, '바람구', '구', 1)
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

-- complaints: 80행
INSERT ALL
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2188, TIMESTAMP '2026-11-01 02:26:13', 4, 305,
      '솔숲구 오솔길동 173-23', '앱', '완료', '2026-11-02')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2189, TIMESTAMP '2026-11-01 08:18:29', 5, 401,
      '푸른시 바람구 돌개 278-3', '인터넷', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2190, TIMESTAMP '2026-11-01 11:55:37', 6, 101,
      '푸른시햇빛구달빛동', '앱', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2191, TIMESTAMP '2026-11-01 17:15:14', 2, 305,
      '푸른시 솔숲구 오솔길동 104-1', '방문', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2192, TIMESTAMP '2026-11-01 17:25:47', 3, 302,
      '산새동 51-8', '전화', '완료', '2026-11-22')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2193, TIMESTAMP '2026-11-01 19:28:18', 2, 106,
      '햇빛구 노을동 28-14', '전화', '완료', '2026-11-02')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2194, TIMESTAMP '2026-11-02 10:07:31', 7, 301,
      '푸른시 솔숲구 도토리 13-10', '전화', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2195, TIMESTAMP '2026-11-02 11:20:02', 7, 401,
      '푸른시 바람구 돌개동 115-29', '앱', '완료', '2026-11-16')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2196, TIMESTAMP '2026-11-02 12:07:11', 1, 204,
      '갈대동 132-22', '앱', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2197, TIMESTAMP '2026-11-02 13:30:03', 1, 302,
      '푸른시 솔숲구 산새동 28-30', '전화', '완료', '2026-11-03')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2198, TIMESTAMP '2026-11-02 14:24:31', 3, 403,
      '연날리기동 232-10', '전화', '완료', '2026-11-05')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2199, TIMESTAMP '2026-11-02 14:36:32', 3, 404,
      '푸른시바람구바람개비동', '인터넷', '완료', '2026-11-09')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2200, TIMESTAMP '2026-11-02 15:41:14', 1, 305,
      '푸른시 솔숲구 오솔길동 282-26', '전화', '완료', '2026-11-23')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2201, TIMESTAMP '2026-11-02 17:31:29', 3, 201,
      '푸른시 강물구 물결동 112-5', '전화', '완료', '2026-11-02')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2202, TIMESTAMP '2026-11-02 19:41:58', 3, NULL,
      NULL, '앱', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2203, TIMESTAMP '2026-11-02 20:20:22', 1, 404,
      '바람구 바람개비동 290-1', '전화', '완료', '2026-11-02')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2204, TIMESTAMP '2026-11-03 05:59:13', 8, 404,
      ' 바람구  바람개비동 ', '앱', '완료', '2026-11-03')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2205, TIMESTAMP '2026-11-03 14:42:10', 1, 303,
      '푸른시 솔숲구 단풍동 83-6', '앱', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2206, TIMESTAMP '2026-11-03 15:18:25', 6, 104,
      '푸른시 햇빛구 꽃잎동 182-13', '앱', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2207, TIMESTAMP '2026-11-03 20:18:24', 4, 203,
      '푸른시강물구조약돌동', '전화', '완료', '2026-11-06')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2208, TIMESTAMP '2026-11-04 05:21:22', 5, 403,
      '푸른시 바람구 연날리기동 150-29', '인터넷', '완료', '2026-11-05')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2209, TIMESTAMP '2026-11-04 08:33:29', 4, NULL,
      NULL, '전화', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2210, TIMESTAMP '2026-11-04 10:06:37', 3, 402,
      '바람구 구름동 46-27', '방문', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2211, TIMESTAMP '2026-11-04 10:27:27', 1, 105,
      '푸른시 햇빛구 새벽동 261-16', '인터넷', '완료', '2026-11-06')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2212, TIMESTAMP '2026-11-04 19:58:01', 1, 104,
      '꽃잎동 256-5', '전화', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2213, TIMESTAMP '2026-11-04 22:26:38', 1, 204,
      ' 강물구  갈대동 ', '인터넷', '완료', '2026-11-07')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2214, TIMESTAMP '2026-11-05 00:56:58', 3, 402,
      '바람구 구름동 80-19', '앱', '완료', '2026-11-08')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2215, TIMESTAMP '2026-11-05 06:27:59', 5, 103,
      '햇빛구 솔방울동 51-29', '인터넷', '완료', '2026-11-19')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2216, TIMESTAMP '2026-11-05 08:39:43', 4, 203,
      '푸른시 강물구 조약돌동 287-20', '인터넷', '완료', '2026-11-08')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2217, TIMESTAMP '2026-11-05 09:28:23', 4, 205,
      '푸른시강물구물새동', '앱', '완료', '2026-11-26')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2218, TIMESTAMP '2026-11-05 11:44:36', 2, 101,
      '햇빛구 달빛동 3-29', '전화', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2219, TIMESTAMP '2026-11-05 15:22:27', 4, 205,
      '물새동 229-21', '방문', '완료', '2026-11-06')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2220, TIMESTAMP '2026-11-05 17:02:56', 2, 204,
      '강물구 갈대동 128-19', '인터넷', '완료', '2026-11-08')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2221, TIMESTAMP '2026-11-05 17:30:28', 1, 405,
      '바람구 하늬동 250-24', '전화', '완료', '2026-11-08')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2222, TIMESTAMP '2026-11-06 10:51:44', 8, 302,
      '푸른시 솔숲구 산새동 295-28', '앱', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2223, TIMESTAMP '2026-11-06 11:53:44', 2, 304,
      '푸른시 솔숲구 옹달샘동 52-30', '인터넷', '완료', '2026-11-07')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2224, TIMESTAMP '2026-11-06 12:52:59', 1, 406,
      ' 바람구  들바람동 ', '인터넷', '완료', '2026-11-08')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2225, TIMESTAMP '2026-11-06 13:17:45', 3, 206,
      '강물구 모래톱동 21-5', '전화', '완료', '2026-11-16')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2226, TIMESTAMP '2026-11-06 14:19:20', 3, 305,
      '솔숲구 오솔길동 239-12', '인터넷', '완료', '2026-11-20')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2227, TIMESTAMP '2026-11-06 17:54:33', 8, 302,
      '푸른시 솔숲구 산새동 186-23', '앱', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2228, TIMESTAMP '2026-11-06 20:48:51', 8, 103,
      '푸른시 햇빛구 솔방울동 133-17', '앱', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2229, TIMESTAMP '2026-11-07 00:08:42', 2, 104,
      '푸른시 햇빛구 꽃잎동 38-22', '앱', '완료', '2026-11-09')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2230, TIMESTAMP '2026-11-07 01:33:38', 4, 101,
      '햇빛구 달빛동 162-10', '앱', '완료', '2026-11-10')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2231, TIMESTAMP '2026-11-07 19:50:33', 3, 106,
      ' 햇빛구  노을동 ', '전화', '완료', '2026-11-21')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2232, TIMESTAMP '2026-11-08 07:09:40', 2, 403,
      '푸른시 바람구 연날리기동 175-7', '전화', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2233, TIMESTAMP '2026-11-08 09:16:49', 2, 104,
      '꽃잎동 99-6', '인터넷', '완료', '2026-11-15')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2234, TIMESTAMP '2026-11-08 10:23:21', 3, 205,
      '푸른시 강물구 물새동 181-18', '앱', '완료', '2026-11-13')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2235, TIMESTAMP '2026-11-08 18:55:18', 2, NULL,
      NULL, '전화', '완료', '2026-11-15')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2236, TIMESTAMP '2026-11-08 18:57:59', 2, 401,
      '푸른시 바람구 돌개동 66-25', '앱', '완료', '2026-11-18')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2237, TIMESTAMP '2026-11-09 06:10:48', 1, 103,
      '푸른시 햇빛구 솔방울동 230-6', '방문', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2238, TIMESTAMP '2026-11-09 08:12:09', 1, 401,
      ' 바람구  돌개동 ', '인터넷', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2239, TIMESTAMP '2026-11-09 08:37:38', 3, 103,
      '햇빛구 솔방울동 217-15', '인터넷', '완료', '2026-11-09')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2240, TIMESTAMP '2026-11-09 09:57:27', 7, 103,
      ' 햇빛구  솔방울동 ', '인터넷', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2241, TIMESTAMP '2026-11-09 10:08:26', 7, 102,
      '푸른시 햇빛구 이슬동 265-15', '앱', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2242, TIMESTAMP '2026-11-09 17:40:53', 3, NULL,
      NULL, '인터넷', '완료', '2026-11-16')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2243, TIMESTAMP '2026-11-10 08:22:12', 1, 201,
      '강물구 물결동 205-10', '인터넷', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2244, TIMESTAMP '2026-11-10 09:12:18', 2, 104,
      '꽃잎동 63-27', '전화', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2245, TIMESTAMP '2026-11-10 09:28:32', 2, 106,
      '푸른시 햇빛구 노을 4-2', '앱', '완료', '2026-11-24')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2246, TIMESTAMP '2026-11-10 12:02:31', 8, 402,
      '푸른시바람구구름동', '인터넷', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2247, TIMESTAMP '2026-11-10 12:29:42', 2, NULL,
      NULL, '인터넷', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2248, TIMESTAMP '2026-11-10 13:20:00', 3, 303,
      '솔숲구 단풍동 256-11', '인터넷', '완료', '2026-11-10')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2249, TIMESTAMP '2026-11-10 14:28:20', 8, 405,
      '푸른시 바람구 하늬동 231-24', '전화', '완료', '2026-11-11')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2250, TIMESTAMP '2026-11-11 08:03:18', 2, NULL,
      NULL, '인터넷', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2251, TIMESTAMP '2026-11-11 10:00:09', 3, 103,
      '푸른시 햇빛구 솔방울동 45-24', '앱', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2252, TIMESTAMP '2026-11-11 10:45:53', 7, 303,
      '푸른시 솔숲구 단풍동 51-7', '전화', '완료', '2026-11-16')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2253, TIMESTAMP '2026-11-11 12:41:37', 7, 101,
      '푸른시 햇빛구 달빛동 23-10', '앱', '완료', '2026-11-21')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2254, TIMESTAMP '2026-11-11 15:41:38', 7, 303,
      '푸른시 솔숲구 단풍동 42-1', '인터넷', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2255, TIMESTAMP '2026-11-11 16:55:25', 6, 106,
      '햇빛구 노을동 274-20', '전화', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2256, TIMESTAMP '2026-11-12 07:24:22', 2, 305,
      ' 솔숲구  오솔길동 ', '인터넷', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2257, TIMESTAMP '2026-11-12 09:46:20', 5, 404,
      ' 바람구  바람개비동 ', '앱', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2258, TIMESTAMP '2026-11-12 10:18:39', 2, 303,
      '단풍동 169-30', '방문', '완료', '2026-11-19')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2259, TIMESTAMP '2026-11-12 11:29:35', 6, 304,
      '푸른시 솔숲구 옹달샘 121-1', '방문', '완료', '2026-11-19')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2260, TIMESTAMP '2026-11-12 11:53:30', 7, 404,
      '푸른시 바람구 바람개비동 113-1', '인터넷', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2261, TIMESTAMP '2026-11-12 14:16:20', 7, 204,
      '푸른시 강물구 갈대동 92-2', '인터넷', '접수', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2262, TIMESTAMP '2026-11-12 14:29:36', 7, 304,
      '솔숲구 옹달샘동 255-13', '전화', '처리중', NULL)
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2263, TIMESTAMP '2026-11-12 14:31:31', 3, 106,
      '푸른시 햇빛구 노을동 115-10', '인터넷', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2264, TIMESTAMP '2026-11-12 15:06:16', 7, 201,
      '푸른시 강물구 물결동 103-4', '전화', '완료', '2026-11-14')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2265, TIMESTAMP '2026-11-12 16:06:10', 7, 203,
      '푸른시 강물구 조약돌동 39-16', '전화', '완료', '2026-11-17')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2266, TIMESTAMP '2026-11-12 18:34:06', 6, 201,
      ' 강물구  물결동 ', '전화', '완료', '2026-11-12')
  INTO complaints (complaint_id, received_at, type_id, region_id,
    address, channel, status, processed_date)
    VALUES (2267, TIMESTAMP '2026-11-13 04:00:28', 1, 202,
      '나루동 65-14', '앱', '접수', NULL)
SELECT * FROM dual;
