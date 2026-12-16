# 8주차 실습 자료 (교수용 — 정답 포함)

**TICKET-041 후반전 — 판 결과가 DB 에 남게 하라**

7주차에 Workbench 로 쳤던 SQL 을 C# 코드로 옮겨서, 게임 서버가 직접 MySQL 을 쓰게 만듭니다.
학생에게는 `W8_Student.zip` 을 배포하세요.

---

## 구성

| 폴더 | 내용 | 학생이 고치나 |
|---|---|---|
| `Database/00_setup.sql` | DB `battlearena_game` + 테이블 3개 + 샘플 + 서버 전용 계정 `ba_server` | 실행만 |
| `Database/01_check.sql` | 저장이 제대로 됐는지 보는 쿼리 (검산 포함) | 실행만 |
| `SqlLab` | **예제 I** — SQL 을 C# 으로 옮기는 9단계 (완성본) | 읽기만 |
| `BattleArenaServer` | 게임 서버. DB 부분에 TODO 8개 | ★ |
| `CheatClient` | **예제 G** — 7번 SQL 인젝션 추가 | 실행만 |
| `TestClient` | 콘솔 클라이언트 — 판 시작·끝 표시 추가 | 실행만 |
| `BattleArenaClient_v5` | Unity 클라이언트 — 판을 서버가 진행 | 실행만 |

---

## 수업 전 준비 (교수 PC · 실습실 PC 공통)

1. Workbench 에서 **root** 로 `Database/00_setup.sql` 전체 실행
2. `BattleArenaServer/dbsettings.sample.json` 을 복사해서 `dbsettings.json` 으로 만들고 비밀번호 칸에 `ba-server-2026`
   (교수용 zip 에는 이미 들어 있습니다)
3. Visual Studio 에서 `BattleArena.sln` 열기 → NuGet 복원 (MySqlConnector 2.4.0, Newtonsoft.Json 13.0.3)
4. SqlLab 실행 → 1번 메뉴에서 `ba_server@localhost` 가 나오면 준비 끝

> 실습실 PC 가 재부팅 때 초기화된다면 1번을 매 수업 다시 해야 합니다. 7주차에 만든 DB 와 이름이 겹치지 않습니다 (`battlearena_game`).

---

## TODO 8개와 정답 위치

| # | 파일 | 내용 | SQL → C# | 난이도 |
|---|---|---|---|---|
| 1 | `Db/Db.cs` | 연결 확인 | `SELECT VERSION()` → `ExecuteScalarAsync` | ★ |
| 2 | `Db/PlayerRepository.cs` | 닉네임으로 찾기 | `SELECT ... WHERE nickname = @nick` → `ExecuteReaderAsync` + `GetInt32/GetString` | ★★ |
| 3 | 〃 | 새 플레이어 | `INSERT` → `ExecuteNonQueryAsync` + `LastInsertedId` | ★★ |
| 4 | 〃 | 로그인 흐름 | 찾기 → 없으면 만들기 → **1062 잡기** → 접속 시각 | ★★ |
| 5 | `Db/MatchRepository.cs` | 판 저장 | `START TRANSACTION … COMMIT / ROLLBACK` → `BeginTransactionAsync` | ★★★ |
| 6 | `Db/SaveQueue.cs` | 저장 작업자 | `await foreach` + 재시도 + try/catch | ★★ |
| 7 | `GameLoop.cs` `EndRound` | 결과를 큐에 넣기 | **await 하지 않고** `Enqueue` | ★★ |
| 8 | `Db/RankingRepository.cs` | 랭킹 (보너스) | 여러 줄 읽기 → `List<RankRow>` | ★ |

정답은 이 폴더의 같은 파일에 그대로 있습니다. TODO 주석 바로 아래가 정답입니다.

학생 버전은 TODO 를 비워 둔 상태로도 **빌드되고 실행됩니다.** DB 를 못 쓰면 손님으로 입장해서 게임은 계속됩니다.
TODO 1 → 2·3·4 → 5·6·7 순서로 채우면 단계마다 콘솔 로그가 달라집니다.

| 채운 것 | 서버 로그에서 보이는 것 |
|---|---|
| 없음 | `[DB] TODO 1 이 아직 비어 있습니다` |
| 1 | `[DB] 연결 성공 — MySQL 8.4.x` / 로그인은 `TODO 4 … 손님으로 입장` |
| 1~4 | `[로그인] 홍길동 (접속번호 1 · DB id 1)` |
| 1~7 | `[판] 결과를 저장 큐에 넣었습니다` → `[저장] 3판 → matches.id 7` |

---

## 시연 스위치 (교수용에만 있음)

실행 인자로 켭니다. 소스를 고치지 마세요. (VS : 프로젝트 속성 → 디버그 → 명령줄 인수)

| 인자 | 하는 일 | 언제 |
|---|---|---|
| `--unsafesql` | 로그인 SQL 을 문자열로 붙입니다 | 예제 G 7번이 **뚫리는** 것 (남의 계정으로 로그인) |
| `--slowdb` | 판 저장을 틱 안에서 기다립니다 (+2초 지연) | 판이 끝날 때 **전원이 2초 멈추는** 것 |
| `--round 15` | 한 판을 15초로 | 저장 확인을 빨리 하고 싶을 때 (학생 버전에도 있음) |
| `--nodefense` | 6주차 속도핵 방어 끄기 | (6주차와 같음) |

---

## 서버 콘솔 명령

서버 창에 입력합니다.

- `rank` — 랭킹 TOP 10 (DB 에서 읽음)
- `who` — 접속자 (접속번호 · DB id · 점수)

---

## 실제로 돌려서 확인한 것

MySQL 8.0.46 + MySqlConnector 2.4.0 + .NET 8 에서 확인했습니다. (8.4 에서 직접 돌려보지는 못했습니다. 쓰는 SQL 이 기본이라 차이는 없을 것으로 봅니다)

| 확인 | 결과 |
|---|---|
| 봇 3명 × 2판 (`--round 8`) | 2판 모두 저장. `01_check.sql` 검산 diff 전부 0, 결과 없는 판 0 |
| 판 도중 접속 | 남은 시간으로 ROUND_START 수신 |
| CheatClient 7 · 정상 서버 | **차단** — `' OR 1=1 #` 라는 이름의 새 플레이어로 가입됨 |
| CheatClient 7 · `--unsafesql` | **뚫림** — 홍길동 계정으로 로그인 ("최고 점수 23점") |
| 판 도중 MySQL 중지 | 새 접속은 손님으로 입장, 판 저장은 3번 재시도 후 `[저장 실패]`. **게임은 안 멈춤** (STATE 간격 최대 53ms) |
| `--slowdb` | 판 끝마다 STATE 간격 **2,070ms** (평소 50ms) |
| 같은 닉네임 동시 접속 2개 | 1명만 들어가고 1명 거부. 나간 뒤 다시 들어오면 정상 |
| 학생 버전 (TODO 전부 빈 상태) | 빌드 · 실행 · 손님 입장 · 판 진행 정상 |
| SqlLab 1~9 | 전 단계 실행. 8번 두 번째 입력으로 홍길동 best_score 9999 조작됨 (`00_setup.sql` 로 복구) |

---

## 수업 중 나올 만한 함정

- **외래키 에러 번호가 1452 가 아니라 1216** — `ba_server` 처럼 권한을 줄인 계정은 자세한 내용을 숨긴 1216 을 받습니다. 7주차(root)와 번호가 다르다고 당황하는 학생이 있습니다.
- **`(int)cmd.ExecuteScalarAsync()` → InvalidCastException** — `COUNT(*)` 는 long, `SUM` 은 decimal 입니다. `Convert.ToInt64()`. (SqlLab 4번)
- **`'@nick'` 처럼 따옴표를 붙임** — 그러면 "@nick" 이라는 글자 그대로 검색합니다. 0줄이 나옵니다.
- **`new MySqlCommand(sql, conn)` 에 `tx` 를 안 넘김** — 트랜잭션 안에서 실행되지 않거나 에러가 납니다. 반드시 `(sql, conn, tx)`.
- **`SslMode=None` 을 넣었더니 `caching_sha2_password` 에러** — 기본값(SSL 사용)을 그대로 두면 아무 설정도 필요 없습니다. 굳이 끄려면 `AllowPublicKeyRetrieval=True` 도 넣어야 합니다.
- **시간이 9시간 어긋남** — `started_at` 은 C# 의 `DateTime.Now`, `last_login_at` 은 MySQL 의 `NOW()` 입니다. 같은 PC 면 둘 다 한국 시간이라 같습니다. MySQL 서버가 UTC 인 클라우드면 어긋납니다. (실무는 UTC 로 통일)

---

## 6주차 자료에서 고친 것 (중요)

6주차 배포본에 두 가지 빌드 오류가 있었습니다. 8주차 자료에서는 고쳐져 있습니다.

1. **Unity 클라이언트 v4** — `GameManager.StartGame()` 에 정의되지 않은 `SpawnItem()` 호출이 남아 있어서 Unity 에서 컴파일 에러가 납니다. v5 에서 지웠습니다.
   6주차 v4 를 계속 쓰려면 `GameManager.cs` 383번째 줄 `for (int i = 0; i < 5; i++) SpawnItem();` 을 지우면 됩니다.
2. **TestClient** — `.csproj` 에 Newtonsoft.Json 참조가 빠져 있어서 빌드가 안 됩니다. 8주차에서 추가했습니다.

---

## 클라이언트 v5 에서 바뀐 것

- 60초 타이머를 클라이언트가 세지 않습니다. 서버의 ROUND_START(40) 로 시작하고 ROUND_END(41) 로 끝납니다. 남은 시간 표시는 보여주기용입니다.
- `EndGame()` 의 `SendGameResult(_localPlayer.Score)` 안내 주석을 지웠습니다. 클라이언트가 점수를 보내면 6주차에 막은 "클라를 믿는" 구조로 돌아갑니다. (대본에 설명 있음)
- 결과 화면에 서버가 보낸 순위가 나옵니다.
- 아이템이 코인(노랑)과 보석(하늘색, 큼)으로 구분됩니다. `ITEMS|id,x,y,종류`
- 닉네임 : 에디터에서는 한 번 정한 이름을 계속 씁니다 (DB 의 같은 플레이어). 빌드 exe 는 `-nick 홍길동` 인자로 정할 수 있습니다.
- R 키는 "재접속" 입니다. 판은 서버가 다시 시작해 줍니다.

Unity 실제 빌드는 못 해봤고, Unity API 껍데기를 만들어 C# 컴파일만 확인했습니다. 실습실 PC 에서 한 번 열어 보세요.
