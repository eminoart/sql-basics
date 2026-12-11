# 0장 Docker 상자: 인텔 Mac·Windows on ARM

MySQL 8.4 공식 설치 파일이 없는 PC에서 Docker 공식 이미지
`mysql:8.4`로 서버를 띄운다. 그 뒤는 본문 3~4절과 같다.
다만 실습 계정은 `create_user.sql` 대신 이 폴더의
`create_user_docker.sql`로 만든다(아래 "왜 파일이 하나 다른가").

- 태그는 꼭 `8.4`. `lts`는 9.7 계열, `latest`는 26.10 계열을 가리킨다.
- 버전: 이미지 `mysql:8.4` → 서버 `8.4.13`(`MYSQL_VERSION=8.4.13.1-1.el9`).

## 파일

| 파일 | 내용 |
|---|---|
| `mac-terminal.txt` | 인텔 Mac 터미널에 칠 명령(줄 끝 `\`로 이어 쓰기) |
| `windows-powershell.txt` | Windows on ARM PowerShell에 칠 명령(줄 끝 `` ` ``) |
| `create_user_docker.sql` | 실습 계정 `study`를 `'%'`로 만들기 |

두 명령 파일은 이어 쓰기 기호만 다르다. `#`으로 시작하는 줄은
설명이라 복사하지 않는다(macOS 기본 셸 zsh는 붙여 넣은 `#` 줄을
명령으로 읽을 수 있다. 이 환경에 zsh가 없어 재현은 못 했다).

## 실행 방법(독자)

1. Docker Desktop을 설치하고 켠다(관리자 권한 필요).
2. 명령 파일의 1)~3)을 차례로 친다.
3. Workbench에서 root 연결: Host `127.0.0.1`, Port `3306`, User
   `root`, 비밀번호 `Root_2026`(또는 바꾼 값).
4. root 연결에서 `docker/create_user_docker.sql` 실행.
5. `study` 연결: Host `127.0.0.1`, Port `3306`, User `study`.
   여기서 `data/load_all.sql` → `ch00/check_env.sql` 실행.

환경 변수: 독자는 없음. `MYSQL_ROOT_PASSWORD`는 `docker run`의
`-e`로 넘긴다(값은 책 예시값 `Root_2026`).

## 앞 장 대비 바뀐 파일

0장 안에 새 폴더 `ch00/docker/`를 더했다(위 파일 표). 본문 3~4절의
`create_user.sql`·`check_env.sql`·`data/load_all.sql`은 그대로 쓴다.

## 단계표

| 단계 | 무엇을 왜 하는가 | 파일·행 | 실행 | 독자가 보게 될 결과 |
|---|---|---|---|---|
| 1 | 공식 이미지를 받는다(태그 8.4로 버전을 못 박는다) | `mac-terminal.txt` 4행 / `windows-powershell.txt` 4행 | `docker pull mysql:8.4` | 끝줄 `docker.io/library/mysql:8.4` |
| 2 | 서버 상자를 띄운다: 포트를 이 PC(127.0.0.1)에만 열고, 데이터는 볼륨 `sqlbook-data`에 둔다 | `mac-terminal.txt` 8~12행 / `windows-powershell.txt` 9~13행(다섯 줄을 한 번에) | 붙여 넣고 Enter | 64자리 컨테이너 ID 한 줄 |
| 3 | 서버가 준비됐는지 본다 | `mac-terminal.txt` 15~16행 / `windows-powershell.txt` 16~17행 | `docker ps`, `docker logs --tail 3 sqlbook` | `STATUS` `Up …`, `PORTS` `127.0.0.1:3306->3306/tcp, 33060/tcp`. 로그 끝줄 `… ready for connections. Version: '8.4.13' … port: 3306 …`. 처음 띄울 때는 초기화 시간이 걸린다(검증 환경 9초) |
| 4 | root로 처음 말을 건다(본문 2단계와 같은 쿼리) | `../_steps/02-first-query/first_query.sql` | Workbench root 연결(Host `127.0.0.1`)에서 번개 아이콘 | `VERSION()` → `8.4.13`, 시스템 DB 4개. 서버는 접속한 곳을 `root@172.17.0.1`처럼 Docker 내부 주소로 본다(`docker-out_localhost.txt`) |
| 5 | 실습 계정을 만든다 | `create_user_docker.sql` 전체 | root 연결에서 번개 아이콘 | `SHOW GRANTS` 6줄, 계정 표기가 `` `study`@`%` `` |
| 6 | study 연결로 네 회사 데이터를 불러온다 | `../../data/load_all.sql` 전체 | Workbench `study` 연결(Host `127.0.0.1`, Port `3306`)에서 번개 아이콘 | 본문 5단계와 같다(Workbench 화면은 이 경로로 따로 캡처하지 않았다) |
| 7 | 결과가 책과 같은지 확인한다 | `../check_env.sql` 전체 | 번개 아이콘 | `mysql_version` 8.4.13, 16행 `result` 모두 OK |
| 8 | 멈추고 다시 켜도 데이터가 남는지 안다 | `mac-terminal.txt` 19~20행 / `windows-powershell.txt` 20~21행 | `docker stop sqlbook` → `docker start sqlbook` | 각각 `sqlbook` 한 줄. 다시 켜면 `Up …`, 확인 결과 그대로 16행 OK. Docker Desktop을 끄거나 PC를 껐다 켜면 `docker start sqlbook`부터 |
| 9 | 다 쓰면 지운다(데이터도 사라진다) | `mac-terminal.txt` 23~24행 / `windows-powershell.txt` 24~25행 | `docker rm -f sqlbook`, `docker volume rm sqlbook-data` | 각각 이름 한 줄(`sqlbook`, `sqlbook-data`) |

- 4·6·7단계는 Workbench 대신 같은 버전 명령줄 `mysql` 8.4.13으로
  `-h127.0.0.1 -P3306` TCP 접속해 확인했다.
  컨테이너 안 클라이언트로 한 확인은 `docker-in_create.txt`,
  `docker-in_check.txt`.
- 검증 환경의 호스트 포트는 3306.
- 서버 문자셋은 이미지 기본값이 이미 `utf8mb4`·
  `utf8mb4_0900_ai_ci`라서
  `--character-set-server` 옵션을 붙이지 않았다.

## 왜 파일이 하나 다른가 (`create_user_docker.sql`)

본문의 `create_user.sql`은 `'study'@'localhost'`를 만든다. Docker
밖의 Workbench가 `127.0.0.1:3306`으로 붙으면 서버는 접속한 곳을
Docker 내부 주소(검증 환경 `172.17.0.1`)로 본다. 그래서 study
접속이 거부된다. Docker
상자에서는 같은 내용에 호스트만 `'%'`로 바꾼 파일을 쓴다. 포트를
`127.0.0.1`에만 열었으므로 이 PC 밖에서는 붙지 못한다.

## 독자가 자주 겪을 오류

| 오류 문구 | 언제 | 원인 | 해결 |
|---|---|---|---|
| `ERROR 1045 (28000): Access denied for user 'study'@'172.17.0.1' (using password: YES)` | 6단계 | 본문 `create_user.sql`(study@localhost)로 계정을 만듦 | root 연결에서 `create_user_docker.sql` 실행 |
| `ERROR 2013 (HY000): Lost connection to MySQL server at 'reading initial communication packet', system error: 2` | 띄운 직후 4단계 | 첫 기동 초기화가 아직 안 끝남 | `docker logs --tail 3 sqlbook` 끝줄에 `port: 3306`이 보인 뒤 다시 접속 |
| `docker: Error response from daemon: Conflict. The container name "/sqlbook" is already in use by container "…"` | 2단계를 다시 할 때 | 같은 이름 컨테이너가 이미 있음 | 이미 있으면 `docker start sqlbook`. 새로 하려면 9단계 뒤 2단계 |

- 덧붙임(재현함): 3306을 이미 다른 프로그램이 쓰면 2단계에서
  `Bind for 127.0.0.1:3306 failed: port is already allocated`.
  설치형 MySQL이 이미 돌고 있는 경우다. 그 서버를 쓰거나 끈다.
- 덧붙임(재현함): `docker rm -f sqlbook`만 하고 볼륨을 남긴 채
  다른 root 비밀번호로 2단계를 다시 하면, 새 비밀번호로는
  `ERROR 1045 … 'root'@'172.17.0.1'`, 처음 비밀번호로는 접속된다.
  `MYSQL_ROOT_PASSWORD`는 빈 볼륨으로 처음 띄울 때만 쓰이기 때문이다.

## 단순화한 점

- root 예시 비밀번호 `Root_2026`을 명령에 그대로 적었다. 책
  예제라서다. 실무에서는 명령줄에 비밀번호를 두지 않고(셸 기록에
  남는다) 비밀 파일이나 `MYSQL_ROOT_PASSWORD_FILE`을 쓴다.
- study 계정을 `'%'`로 만들었다. 포트를 127.0.0.1에만 열었기 때문에
  괜찮다. 포트를 `-p 3306:3306`처럼 모든 주소에 열면 같은 네트워크의
  다른 PC도 붙을 수 있으니 그렇게 바꾸지 않는다.

## 확인하지 못한 것

- 인텔 Mac·Windows on ARM 실기기, Docker Desktop, zsh·PowerShell에서
  명령을 붙여 넣는 동작(이 환경은 Linux x86_64 + Docker Engine 29.9.3).
  `mysql:8.4`에 `linux/arm64/v8` 이미지가 있는 것만 확인했다.
- Workbench로 컨테이너에 붙는 화면(명령줄 클라이언트로 같은 TCP 길만
  확인). Docker Desktop에서 서버가 보는 접속 주소는 `172.17.0.1`과
  다를 수 있다(원인과 해결은 같다).
