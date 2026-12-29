-- 11장 5절 (선택) 권한 묶음(롤) 만들어 보기
-- root 연결에서만 실행한다(study에는 롤을 만들 권한이 없어 1227).
-- 롤에만 권한을 줬다 거둔다. study의 권한은 바뀌지 않는다.
-- 마지막 줄이 만든 롤을 지운다.

-- 예측: 오류 없음 / 실제: 영향 0행
CREATE ROLE IF NOT EXISTS 'sandbox_reader';

-- 예측: 오류 없음 / 실제: 영향 0행
GRANT SELECT ON sandbox.* TO 'sandbox_reader';

-- 예측: 2행 / 실제: 2행
SHOW GRANTS FOR 'sandbox_reader';

-- 사람에게 주려면 GRANT 'sandbox_reader' TO 계정; 받은 사람은
-- SET ROLE 'sandbox_reader';로 켜야 쓸 수 있습니다.

-- 예측: 오류 없음 / 실제: 영향 0행
REVOKE SELECT ON sandbox.* FROM 'sandbox_reader';

-- 예측: 1행 / 실제: 1행
SHOW GRANTS FOR 'sandbox_reader';

-- 예측: 오류 없음 / 실제: 영향 0행
DROP ROLE 'sandbox_reader';
