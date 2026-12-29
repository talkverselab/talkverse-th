- **유료 문장 막기(12-29, 다음 빌드부터)**: ①「오늘의 컷·이어서 읽기」는 열린 편만(`TodayCut.pick`) ②정규과정 문제의 틀린 보기는 열린 편에서만(`openPool`) — ①②는 라오어도 같음 ③찾기에서 잠긴 문법 스텝(어말조사)의 예문은 이용권이 있을 때만. 문장 카드·말하기는 유료 회화를 읽지 않아 그대로. 시험 `test/paid_lines_test.dart`(태국어 124 · 라오어 90 통과).
- **폴더 정리(12-29, 사용자 지시)**: 두 앱의 build·빌드 캐시, 라오어 폴더의 장면 그림 사본 216장, 공개 말뭉치 1개를 지움. 장면 그림 원본(`data/review/scene`)은 사용자 결정 「대조 뒤 지우기」 — 서버 그림과 한 장씩 맞는 것만 지운다.
- **재개(12-29, world 계정)**: 새 화면 문구를 서버에 올림 — 태국어 rev 48(문구 13개 더함), 라오어 rev 37(1개 더함). 서버를 다시 읽어 앱과 같은 것을 확인. **필수 회화 1~5편 줄 풀이도 끝**: 풀이 54개(Fable 작성, 줄마다 확인), 뜻 6줄에서 괄호 풀이를 뺌, 20개 언어 번역(원어민 검수 없음), 서버 rev 49. 태국어 대사는 그대로. ⚠ `tools/newdlg/tv_to_app.py` 를 이미 있는 편에 다시 돌리지 말 것(12-26 에 고친 낱말 뜻·읽기가 옛것으로 돌아감).
  - **통합 앱 빌드**: 사용자가 12-29 「빌드해서 올리기」를 고름 → uk 에 부탁함. uk 는 사용자에게 직접 확인을 받은 뒤 시작한다. 빌드 뒤 할 일 = 태국어·라오어 이용권이 보이고 불러와지는지 확인.
- **지금(12-27 밤): 이 세션이 태국어·라오어 두 앱을 맡는다**(사용자 「앱을 합친다는게 아니라 세션을 합친다는 의미야」). 앱·번들 ID·상품·버전·서버 주소는 둘 그대로, 빌드도 각 폴더에서 따로.
  - 사용자 결정(고르는 창): **공통 코드 한 벌** · **라오어 안드로이드 전용 키를 새로 만듦**.
  - **공통 코드 55개** = `tools/shared_lo.txt`. 태국어 폴더에서 고치고 `python3 tools/sync_lo.py`(보기만 = `--check`). 라오어 폴더에서 공통 파일을 고치지 말 것. 언어 값은 `lib/core/lang.dart`, 언어별 시작 준비는 `lib/core/startup_extra.dart`(두 앱에 같은 이름). 공통 파일에는 태국·라오 글자를 쓰지 않는다. 어긋나면 `test/shared_lo_test.dart` 가 실패한다.
  - 언어마다 따로인 파일 21개(메뉴·낱말·글자·배지 화면 등)는 같은 목록의 아래쪽.
  - 태국어가 새로 얻은 것: 원고를 받다 끊겨도 섞이지 않음, 받기를 멈추면 바로 멈춤, 연결 하나로 받음, 내려받기 화면의 「연결 실패·모두 받음」, 문제 풀다 뒤로 가면 물음, 시작 때 설정 하나가 깨져도 계속, 「매월·매년」 문구. 라오어가 얻은 것: 그림은 같은 낱말만, 구독 바꾼 뒤 옛 구독 정리, 뜻 자르기, 성별을 바꿔도 다시 묻지 않음.
  - 시험: 태국어 120 · 라오어 88 통과, 통합 앱 코드 검사 오류 없음. **두 앱의 iOS(서명 없이)·안드로이드 릴리스 빌드도 통과**(12-27 21:32, 올리지 않음). 아직 안 한 것: 기기 확인.
  - 되돌릴 자리: 두 저장소의 태그 `before-merge-20261227`(이 기계에만).
  - **출시는 통합 앱으로 한다**(사용자 12-27 「통합앱으로 출시할건데」·「통합 앱만 등록하면 되지」). 단독 앱 둘에는 스토어 상품을 만들지 않는다.
  - 통합 앱에 태국어·라오어 이용권 11개(lang_th_1m·3m·1y·life, lang_th_exam_1m·3m·1y, lang_lo_1m·3m·1y·life) 등록 끝(12-27 밤, 사용자 승인, uk 가 함 — 기록 talkverse-uk `tools/asc/products_20261227.json`). 심사 제출 안 함, 상태는 모두 「메타데이터 누락」: 심사에 낼 때 심사용 스크린샷·메모를 채워야 한다. 샌드박스에서 실제로 불러와지는지는 확인 안 함.
- **멈춤(12-27, 사용자 지시 — debug 계정으로 옮김, 「재개」 오면 이어서)**: 하던 일 없음, 돌던 작업 없음. 마지막 커밋 19fa11f(푸시됨), 서버 rev 47. 앱에 아직 안 들어간 것(다음 빌드부터): 403bafc·19fa11f(단어장 넷째 회·힌트 검토판). 빌드는 사용자가 「빌드」라고 할 때만.
  - 재개하면: 새 지시 대기. 날짜가 된 일 = tv_01~05 줄 메모(12-29 06:00 뒤, Fable, `data/review/tv/tv_01_05_fix_notes.md`). 다른 쪽을 기다리는 일 = 20줄 재녹음(「PC 다시」), 그림 다시 그리기(uk 차례), APK 의 PC 백업(PC 재개 뒤).
  - 「태국어 필수 회화」 페이지(slug 213a4d0f-be4f-4edd-9277-6952cfdc2da1)는 lab 계정 것이라 debug 에서는 안 열릴 수 있다. 커밋 안 한 pubspec.lock·tone_loose.json·review_shots_test.dart·.claude/ 는 그대로 둔다.
- **최신 iOS 빌드: TestFlight 2612261448 (0898e64, 서버 원고 rev 47)** — 안드로이드는 이번에 올리지 않음(uk 전달), 기기 확인 전.
- **단어장 이상 낱말 넷째 회 + 힌트 검토판(12-26, uk `WORDFIX4_20261226.md`) — 빌드 전, 커밋만(TestFlight 2612261448 에는 없음)**: กล้องวงจรปิด 읽기 끌렁웡쩐삣, ทางเพศ(성적인)는 카드에서 뺌(`build_cliff_words.py` OUT). ยืนยัน 「은얀」은 앱의 적는 법(ยืน 은·ยืม 음)과 같아 그대로. 성조표 규칙(`thai_phon.py`)에서 짧은 ว+「오」가 「옹·온」으로 적히던 것과 ห่วง·หวง·หวย 를 「우아」로 읽지 않던 것을 고쳐 26항목을 바로잡음(กังวล 깡원, 문장 속 ห่วง 후앙). 힌트 파일은 검토 끝난 판(1,244낱말, ทางเพศ 뺌)으로 바꿈. ขี้ 카드는 「똥」을 지우고 「~하는 버릇이 있는(접두)」만 남김 — 20개 언어 번역은 서버에 올림(되읽기 같음, 옛 열쇠 유지, rev 47 그대로), 옛 묶음 `~/.cache/th_tr_work/server_backup_wf4/`.
- **iOS TestFlight 용으로 모은 일(12-26, 사용자 「다하고 바로 testflight 올려」)**: ①uk WORDCHECK2 바·사·자·차 — 줄에 없는 `new` 93개와 메모 머리말 138곳 고침(20개 언어 번역은 같은 조각을 옮겨 만듦), 뜻으로 찾기는 화면에 보이는 뜻도 봄(`meaningHas`), 장면의 A 는 번역한 뒤 이름으로(`sceneShown`), `showText` 는 앞 그림 글자만 먼저 뗌. ②WORDFIX3 — 감탄사 วาว 를 ว้าว 로(겹친 카드 하나 뺌), หมูกรอบ 읽기 무끄럽. ③CUT_SPLIT — `ArtService.cutNo`(줄을 컷 수로 고르게), 단 네 장을 「1~2·3~4·5~6·7~끝」으로 주문해 그린 99편은 `lib/data/pair_cut_episodes.dart` 목록대로 두 줄에 한 컷 유지. 그 편 그림을 다시 그리면 목록에서 뺀다. ④단어 힌트 1,245낱말 `assets/data/wordsets/th_hints.json`(`HintService`·`WordHint`, 단어 카드 뜻 아래·플래시카드 뒷면, 한국어 화면 ko·나머지 en). ⑤회화 한글 읽기 100곳 + 낱말 칩 읽기 101곳(사용자 「응」). ⑥「태국어 필수 회화」 페이지는 옛 것이 world 계정 것이라 lab 계정에 새로 만듦(slug 213a4d0f-be4f-4edd-9277-6952cfdc2da1). `ios_release.sh` 에 `--no-backup`, 업로드 성공은 EXPORT SUCCEEDED 로만 판정.
- **기다리는 것**: 다시 녹음 20줄(`~/talkverse/READY/rerecord/th.tsv`, 사용자가 「PC 다시」 할 때) · 그림 다시 그리기(uk 차례).

- **낱말 뜻을 20개 화면 언어에서 전부 확인(12-26, uk `MEANING_ALL_LANGS_20261226.md`) — 빌드 전, 번역은 서버에 올림(되읽기 같음)**: 낱말 3,937줄(절벽·단어장·교육부·외래어·어근·성조 연습·글자)을 언어마다 끝까지 읽어 번역 1,855개를 고침. 뜻 14개를 가르거나 바로잡음(ควรจะ ~하는 게 좋다 · ปฏัก 작살 → 소몰이 막대 · ทุกัง 듀공 → 바다메기 …, `gloss_split.json`), 낱말이 아닌 조각 ว่ายาก·ลงรัก 은 뺌. 글자 소리는 `th_alphabet.json` 의 `ipa` 를 한국어가 아닌 화면에서 보인다(「여」가 「여성」, 「어」가 「낱말」로 나왔음) — 설치된 앱은 다음 빌드부터. 낱말과 뜻을 이어 붙일 때는 `showJoin`(조각마다 옮김). 그대로 둔 것: แล้วไป(회화에서는 「그러고 나서」가 맞음)·เซลล์(회화의 「세일하는 날」). 옛 묶음 `~/.cache/th_tr_work/server_backup_allmeaning/`, 언어별 결과 `~/.cache/th_tr_work/meaning_all/out/`.
- **글자가 같은 한국어 뜻 때문에 섞인 번역 가르기(12-26, uk `HOMOGRAPH_20261226.md`) — 빌드 전, 번역은 서버에 올림**: 25개 뜻을 가름(병 → 병(담는 병), 타다 → 타다(불에), 친구 → 친구(한 사람) …). 표는 `tools/vocab_pipeline/gloss_split.json` 한 곳, `fix_readings.py` 가 단어표·어근·성조 연습에 넣는다. 새 뜻을 적을 때 화면 문구(`data/i18n/ui_src.json`)와 글자가 같으면 화면 문구 번역이 이긴다 — 뜻을 갈라 적을 것. 옛 열쇠는 남겼고, 뜻이 하나뿐인데 번역만 틀렸던 것(es 정부, id 피아노 등)은 그 자리에서 고침. 그림 문자도 ขวด 🍾·ไหม้ 🔥 로. 번역 빠진 낱말 0(20개 언어). 교육부 단어 283개는 한국어 뜻부터 없어 화면에 안 나온다.
- **단어표 틀린 읽기·뜻 고침 + 거친 말 빼기(12-26, uk `WORDTABLE_FIX_20261226.md` · 사용자 「모두 고치기」·「모두 빼기」) — 빌드 전, 커밋만**: 읽기는 목록 밖까지 전체를 대조해 낱말 155개(절벽·단어장·교육부)와 화면 기본값인 성조표 64개를 함께 고침. 고칠 읽기는 `tools/vocab_pipeline/word_respell.json` 한 곳, 넣는 도구 `~/.venvs/th/bin/python tools/vocab_pipeline/fix_readings.py`(build_cliff_words 뒤에도 돌린다, build_tones 는 스스로 부름, rd_th 도 이 파일을 읽음). 뜻 11(ถูก·คืน·หลาน·ป้า·เชิญ·ไอ·ผู้กอง·มิ·รา·โค·ทิม)은 20개 언어 번역까지 서버에 올림. 뺌: 조각 นิ·รี·เห(절벽만)·เดอะ, 거친 말 โรคจิต, 교육부 กู·มึง·ห่า·ไอ้·ตูด(`age_hidden.dart`). 철자: แอ→แอป, นคะ→นะคะ(기록·칩은 `lib/data/renamed_words.dart` 로 이어짐). 시험 `test/word_fix_test.dart`. **남은 것: 회화 줄의 읽기(rd)에도 같은 잘못이 101줄(57편, โทร·แก้ว·เอกสาร·ญาติ 등) — 서버 원고라 따로 정해야 함.**
- **자료를 다시 채워도 학습 기록 유지(12-26, uk `KEEP_PROGRESS_20261226.md` · 사용자 「모두 고치기」) — 빌드 전, 커밋만**: `seed_loader.dart` 가 같은 턴(단계·편·번호)에 쓰던 id 를 그대로 주므로 `user_progress` 와 문장 카드의 마지막 묶음(`flash_last_ids_rand`, 턴 id 로 저장)이 함께 남는다. 없어진 턴의 기록만 버림. 낱말·턴 채우기는 한 트랜잭션, 회화 파일을 못 읽으면 되돌리고 다음에 켤 때 다시 함. 낱말 외움·아는 단어는 태국어 글자로, L0 는 문장 id 로 저장돼 고칠 것 없음. `version.json` 번호는 올리지 않음. 시험 `test/seed_progress_test.dart`. `startup_test`·`ui_lang_test` 는 맥이 바쁠 때 한 번 실패했다가 그대로 다시 돌려 통과(시간 한도 시험으로 보임, 원인 확정 안 함).
- **낱말 그림은 정확히 같은 낱말만(12-26, uk 공지 00:05 · 사용자 「모두 고치기」) — 빌드 전, 커밋만**: `ArtService` 에서 순위로 찾던 길을 없앰(그림 목록과 낱말표의 순위가 달라 남의 그림이 붙음). 순위표로 어긋날 수 있던 것 150개 중 화면에 실제로 붙을 수 있던 낱말 92개(단어장 10·교육부 5·새 낱말 익히기 85, 겹침 뺌). 장면 컷이 없는 편의 문장 그림도 글자 겹침 대신 쪼갠 낱말로 찾음(글자만 겹쳐 붙던 줄 143). 절벽 단어에서 사람 이름 39·낱말 조각 16, 회화 낱말에서 조각 1, 교육부 단어에서 인명 5를 뺌(순위 번호는 그대로). 생성 도구에도 넣음. 시험 `test/word_art_test.dart`.
- **내려받기 덧고침(12-25, uk 공지 23:50) — 서버 원고 rev 44, 빌드 전**: 받기·멈춤을 빨리 눌러도 마지막이 멈춤이면 더 받지 않음(`ContentSync._gen`) · 앞선 받기가 늦게 끝나도 화면을 안 바꿈 · 버전 번호를 남·여 음성 모두로 만들어 성별을 바꿔도 다시 안 물음 · 크기는 서버 파일 150개씩 잰 평균(폰 남 약 171MB·여 185MB, 태블릿 331·345MB, 전에는 235MB) · 음성도 받으므로 문구를 「그림·음성」으로(옛 문구는 `extra_keys.json` 에 남겨 옛 앱용으로 둠) · L0·언어감각·OPI·문법 짚기도 원고 번호가 바뀌면 다시 읽음.
- **그림 내려받기는 먼저 묻는다(12-25, uk 전달·사용자 승인) — 빌드 전, 커밋만**: `SyncScreen` 이 개수·크기·와이파이 권장을 보이고 「지금 받기 / 나중에」. 누르기 전에는 받지 않고 「나중에」는 받기를 멈추고 그 그림 버전은 다시 묻지 않는다(그림이 새로 나오면 한 번 물음). 프로필 설정에 「그림·음성 내려받기」 줄 — 상태 표시·이어 받기. 새 문구 10개를 20개 언어에 넣음(`data/i18n/tr`, 앱 묶음). 서버 원고 rev 43 으로 올리고 되읽어 확인(12-25). 화면 문구를 더하면 앱 묶음만이 아니라 서버에도 올릴 것 — 서버 번호가 더 높으면 앱이 서버 묶음을 통째로 쓴다(확인 `python3 ~/talkverse-uk/tools/i18n_server_diff.py`). 시험 `test/sync_screen_test.dart`.
- **켤 때 첫 화면 먼저(12-25, uk 공지 20:45) — 빌드 전, 커밋만**: `BootScreen`(ภาษาไทย + 도는 표시)을 바로 그리고, 낱말 저장·서버 원고(3초까지)·그림 목록(5초까지, 전에는 전체 한도 없음)은 `embed.dart` `_startupWork` 에서 함께 한다. 단독·통합 앱 같은 길. 그림 목록이 5초를 넘기면 내려받기 화면은 다음에 켤 때 뜬다. 시험 `test/startup_test.dart`(망이 멈춘 통합 앱 꼴 포함). 이어서 고침: `ScriptSync.init` 은 읽는 중이면 끝나기를 기다림(전에는 나란히 부르면 옛 원고를 읽을 수 있었음), 화면 언어 묶음은 다 읽고 한꺼번에 바꿈, 늦게 온 원고가 열린 회화 화면·편 목록·커리큘럼에 바로 보임. 실제 기기에서는 아직 안 봄.
- **필수 회화 1·3편 고침 — 서버 rev 42(12-25)**: tv_01 11·14줄 전화번호는 여덟 자리까지만 말함(사용자 결정 「끝자리를 말하지 않게」, 전 언어 — 앞서 고른 「없는 번호로」를 대신함) · tv_03 2·4줄 노란 옷 → 월요병, 화요일은 「분홍색 날」. Fable 작성, 제미나이 네 줄 모두 「그대로 좋음」(`data/review/tv/gemini/tv_01_03_fix_20261225.md`), 20개 언어 번역. 재녹음 목록에 4줄 더함(모두 20줄). 빌드 없음 — 129 에서 새 글 + 기기 음성, 128 이하는 재녹음 전까지 옛 번호가 들리고 보임. 남은 곳: 「태국어 필수 회화」 아티팩트는 옛 대사 그대로. 필수 회화 10편은 성조 자료(`th_tones.json`)에 줄이 없음.
- world 계정에서 Fable 됨(12-25 확인) — 01~05 풀이 다는 일도 12-29 를 기다리지 않아도 된다.
- **빌드(12-25)**: 안드 Zealot 129 https://apps.talkverse.uk/ys3pY/1520 · iOS TestFlight 2612251631 (둘 다 5b9be4a, 새 Gradle 첫 빌드 성공, 서명 fa0e4ef9 그대로). APK 의 PC 백업은 PC 재개 뒤.
- **문화 점검의 녹음된 16줄도 넣음 — 서버 rev 41(12-25)**, 20개 언어 번역 빈 곳 0. 129 부터 이 줄은 새 글 + 기기 음성, 재녹음은 PC 재개 뒤(`~/talkverse/READY/rerecord/th.tsv`). 128 이하 빌드는 그 줄에 옛 녹음의 글이 그대로 보인다. 새 줄의 성조(`th_tones.json`)는 다음 빌드부터. 옛 서버 목록 `~/.cache/th_tr_work/server_backup_culture16/`. 남은 것: 재녹음 · 그림.
- **계정(12-25)**: 이 세션은 world 계정으로 옮김 — 번역 도구의 CLAUDE_CONFIG_DIR 은 `~/.claude-world`. 도구 사본 `~/.cache/th_tr_work/culture16/`.
# 2026-12-14 메모 — 토크버스 필수 회화 5편 + 서버 태그 빌드 (uk TV_ESSENTIAL_ROLLOUT_20261214.md)

## 12-25 이어서 할 일
- **필수 회화 1~5편 줄 풀이**: 끝(12-29, 맨 위).
- **녹음 재개 때 함께 바꿀 대사 후보(음성이 있어 그대로 둠, 까닭은 같은 메모)**: tv_01 11·14줄(전화번호, 사용자 결정), 12~13줄(โท, 사용자 결정) · tv_02 14줄(아침 시각) · tv_03 2·4줄(요일 색 ต้อง), 첫머리(วันนี้วันอะไร·พรุ่งนี้) · tv_04 13~14줄(지폐) · tv_05 3~4줄(ค่าส่วนกลาง).
- **문화 점검 고치기(사용자 12-25 고르는 창 답)**: 목록 `~/talkverse/READY/culture/th.md` 의 상 10건·중 26건을 **모두** 고친다(그림 다시 그리기·다시 녹음 포함, 하 25건은 묻지 않음). tv_01 전화번호 = 없는 번호로, tv_03 노란 옷 = 색 이야기를 빼고 다른 핑계로(둘 다 필수 회화라 12-29 뒤 Fable).
- **문화 점검 진행(12-25)**: 글은 고침 — 「내 코스」 술 대화 전부(표시 19묶음, 숨겼던 5편도 다시 보임)·툭툭·호객·끈질긴 DM, L1 이야기 4·6편, 문법·언어감각 예문, 실전 말하기의 나라·도시 칸과 「내 나라 소개」, 낱말 7개 뺌(`lib/data/age_hidden.dart`), 이모지 6편, สินสอด·แขก 뜻. 녹음된 16줄(7편)은 rev 41 로 넣음 — 새 대사 `data/review/culture_lines.json`, 재녹음 목록 `~/talkverse/READY/rerecord/th.tsv`. 그림 요청 `~/talkverse/READY/th_culture_art_request_20261225.md`(서버 낱말 목록 연결 끊기는 uk). tv_01·tv_03 은 12-29 뒤. **서버 rev 40 으로 올림(12-25), 20개 언어 번역 빈 곳 0.** 옛 서버 목록 `~/.cache/th_tr_work/server_backup_culture1225/`.
- 테스트는 `flutter test -j 6` 한 번으로(3초). 둘로 나눠 동시에 돌리면 build/native_assets 가 부딪혀 한쪽이 시작도 못 한다.
- **녹음 글 견주기(129 부터)**: `audioFitsScript` — 녹음 글이 지금 원고와 다르면 녹음 대신 새 글 + 기기 음성, 뜻은 원고 것. 지금 녹음 회화 6,110개·L0 408개·언어감각 198개 모두 맞음(잘못 꺼지는 것 0). 옛 빌드(128 이하)는 녹음의 글을 화면에 보이므로 녹음된 줄은 재녹음 뒤에 올린다.
- **조연 이름 122편(ed9f862)**: 서버 rev 39 로 올림(12-25). 이름표를 화면 언어 글자로 보이는 코드는 다음 일괄 빌드부터. 올리기 전 서버 목록 사본 `~/.cache/th_tr_work/server_backup_names1225/`.

- **빌드**: 안드 Zealot 128 https://apps.talkverse.uk/ys3pY/1438 (22121aa, CI 통과), PC 백업함. iOS 안 올림. 서버 원고 rev 37(뱃지 문구 맞춤 00bde2c).
- **5편**: `assets/data/dialogues/R1/<주제>/tv_01~05.json`, 태그 `"series": "토크버스 필수 회화"`, 무료. 원고 `data/review/tv/tv_th_draft.json` → `tools/newdlg/tv_to_app.py`(독음 틀린 낱말은 그 안 FIX 표). 학습자 = อเล็กซ์(A). 검수 모델 1회 반영(답 `data/review/tv/gemini/all_gemini.md`). 1편 12~13줄 「โท」(전화번호의 2)는 검수가 「드물다」 했으나 남김 — 사용자 답 대기.
- **앱**: `Dialogue.series`·`essential`, `DialogueService.essentials`(편 id 없음) → 회화 목록 맨 위 줄 「★ 필수」(`dialogue_screen.dart`). 태그 달린 편은 주제 목록·편 수에서 빠진다. 태그를 빼면 내려가는지는 실제로 빼 보지 않음(코드만).
- **화면 컷**: `~/talkverse/READY/th_tv_shots_20261214/`(ko·en), 테스트 `integration_test/tv_essential_test.dart` — `flutter test <대상> -d <TV-iPhone UDID>`, 줄은 `READY/shots/wait_turn.sh th`.
- **번역 남음(사용자 12-14 「말하기 전에는 번역하지 마」)**: 5편 제목·장면·뜻 20개 언어. 뱃지 두 문구는 vi 묶음 것.
- **그림**: 1·2·4·5편 30컷 통과(`~/talkverse/READY/th_tv_scene_20261213/`), 3편 7컷은 문법 세션 차례 대기 — 오면 서버에서 붙임(아직 안 붙임).
- **음성**: 새 회화 53편 GB10 MOSS 올림 끝(12-14 06:48, 조각 891·미달 58). 깨진 8조각 재생성은 uk 가 `~/tts_work/th_moss1213/redo_low.sh` 를 GB10 차례에 검. 필수 5편 음성은 GPU 차례 때(지금 기기 음성).
- **Gemini**: 사용자 12-14 「베트남어 크롬 앞으로도」 — M6 9226 에 탭만 열어 자동 모드(`GEMINI_CDP_PORT=9226 GEMINI_AUTO=1 GEMINI_RAW=1`). PC 9259 는 구글 로그아웃 — 크롬·터널 끔.

# 2026-12-13 메모 — 외부 앱 리뷰(26개 언어) 수정 + L0 상황 지도 (uk RELAY_from_uk_20261213.md)

- **빌드**: 안드 Zealot 127 https://apps.talkverse.uk/ys3pY/1372 (3c1cdde, CI 통과 — Gradle 그대로), PC 백업함. iOS 는 올리지 않음(통합 앱은 uk). 서버 원고 rev 35.
- **고친 것(high·mid)**: 구매·복원 예외·20초 제한 · 기한 지난 구독 복원으로 안 셈 · 영수증 400 만 버림 · 종합 이용권 칸 합침 · 로그인·탈퇴 시간 제한 · 로그아웃·탈퇴 때 usage_log 비움(공용 원본 복사) · 탈퇴 창 구독 해지 안내 · 결제창 X·「설정」·혜택 줄 기호 풀어 씀 · 환불 문구 스토어 정책 · REQUEST_INSTALL_PACKAGES·FileProvider·앱 안 업데이트 코드 삭제 · iOS 권한 창 영어 기본+ko.lproj · 홈 불꽃·프로필 실제값 · 진행 탭 새 회화 · 이름 없으면 Alex/Stella · 시작 받기 시간 제한·main try · 뒤로 가면 소리·녹음 멈춤 · 듀오 좌우 여백(vi 틀) · 태국어 음성 없음 안내 · ContentStore 해시 확인 · 스토어 개인정보 답 문서에 제품 상호작용.
- **L0 상황 지도**: 서버 그림 art/map/th/l0_town.jpg → assets/images/map/(종교 건물·국기·글자 없음 확인), 장소 10곳 ko 자리 그대로, 17묶음은 빈도순 묶음 그대로 두고 장소·상황 이름만 붙임(문장·진도 그대로). 새 문구 21개는 Sonnet 번역(my·km·lo·kk·mn 원어민 확인 권장).
- **해당 없음 1**: Gradle/AGP(이 조합으로 CI 빌드 성공).
- **남김 7(사용자 결정)**: ① 이메일 로그인 상시 노출(심사 데모 계정용) ② 첫 실행 묻지 않고 내려받기·「나중에」도 계속(사용자 11-04 지시와 충돌) ③ 키 파일 없으면 디버그 키 서명(키·CI 결정) ④ PrivacyInfo.xcprivacy(스토어 답과 함께) ⑤ 스토어 콘솔 개인정보 답 반영 ⑥ 진행 중 화면 PopScope(어느 화면인지) ⑦ ScriptSync 한 번에 바꾸기(원고 구조).
- **화면 확인 못 함**: 공용 시뮬레이터 F31F852B 가 없어졌고 지금 켜진 CL-iPhone/iPad 는 다른 세션 것일 수 있어 안 씀 → `integration_test/l0_map_check_test.dart`(지도·핀 시트·결제창 컷)로 다음에 찍기.
- 미커밋 `tools/tone_pipeline/tone_loose.json`·`ios/Flutter/AppFrameworkInfo.plist` 는 이 일과 무관(그대로).

# 2026-12-10 저녁 메모 — 영어 네 곳 확인(uk EN_SCREEN_CHECK) 끝, 세션 닫음

- **빌드**: 안드 Zealot 126 https://apps.talkverse.uk/ys3pY/1319 · iOS TestFlight 2612101744 (f407cb4).
- **고친 것**: 어근 분해식(아니다 + … ⇒ …)·머리 한글 독음, 성조 탭·성조 시트 문구, 언어감각 회차 제목, 영상 아래 「The video is in Korean」(번역 화면만), 독음 단추 번역 화면은 ABC(로마자↔숨김), 영어 1 episode 단수·every month. 홈 메뉴 언어 전환은 KeyedSubtree 로 이미 다시 그려짐(컷 00 확인).
- **남은 것(uk 12-10 18:50 「토큰 아끼기」로 안 함)**: 고친 뒤 다시 찍기 — `integration_test/en_check_test.dart`(커밋됨)로 `HANGUL:` 줄이 0 인지 확인. 컷 `~/talkverse/READY/shots/th/en_check/` 는 고치기 전 것.
- `tools/tone_pipeline/tone_loose.json`·`ios/Flutter/AppFrameworkInfo.plist` 미커밋 변경은 이 일과 무관(출처 미확인, 그대로 둠).

# 2026-12-10 메모 — 세션 닫음(uk 「화면 리뷰 끝난 세션은 닫기」)

- **최종 빌드**: 안드 Zealot 125 https://apps.talkverse.uk/ys3pY/1254 · iOS TestFlight 2612101108 (둘 다 18f6e88). 서버 원고 rev 34(script_rev.json).
- **12-10 낮 추가(uk 재요청)**: 커리큘럼 단계 설명 4문장·문장 단계 응원 5문장·성과 단위(회·편)가 번역 화면에 한국어로 나오던 것 고침 — `extract_ui.py` 가 assets/curriculum_th.json 단계 제목·설명을 직접 읽고, 변수로 넘기는 문구는 data/i18n/extra_keys.json. 자료 파일 전체를 훑어 다른 빠짐 없음 확인. 4차 확인 컷(READY/shots/th/check_4th.jpg) 통과.
- **화면 리뷰**: uk 3차 통과(`~/talkverse/READY/shots/th/`, REVIEW.md). 3차 지적(소리표 비교 칸·언어감각 제목 번역 7cb52ea, Reference 줄바꿈, OPI 제목 대문자 d37cbd5) — 4차 확인 컷으로 확인함.
- **번역**: 학습 글 전 갈래 × 20개 언어 빠짐 0(42f0591 · 05bba71). 작업판 `build/tr_work` → `~/.cache/th_tr_work`(지침 EXTRA_BRIEF.md, 검사 check.py). 새 줄이 생기면 `TR_AREAS=… content_work.py split|merge <코드>` → `pack_content.py --upload`.
- **코스 원문 오류 14줄 고침**(fe45875): 시각(สี่ทุ่ม·ห้าทุ่ม·ตีหนึ่ง)·이름(มิว·มินจี)·오타. 코스는 기기 음성만 써서 음성 재생성 없음.
- **남은 작은 것**: ① 원문 의심 줄 목록 `~/.cache/th_tr_work/SOURCE_ISSUES_recovered.txt`(회화 해설 메모 섞임 등, 급하지 않음) ② OPI 「조용함」 보기에 「~다」 꼴 없음(번역 화면에서 낱말 뜻이 들어감) ③ `integration_test/review_shots_test.dart` 는 미커밋 화면 찍기 시험(필요하면 커밋) ④ 권한 설정 새 파일은 사용자가 아직 설치 안 함.
- **다시 열면**: `~/logs/rc/start_th_lab.sh` → CHANGES.md·VI_STANDARD.md 읽기 → uk 지시 대기.

# 2026-11-23 메모

- **음성 끝**: 회화 250/250(53편 11-23 01:50~05:45, uk 「지금 시작」) + 언어감각 10편. uk 에 「GPU 끝」 보냄(다음 ko). `audio_th.json` 커밋.
- **커리큘럼**(uk 전달 사용자 지시, `~/talkverse/CURRICULUM_SPEC.md`): df3349b → 19d11ac(일본어 ja ceb91c3 기준 맞춤, 저장 키 `th_curriculum_v1`) → 1a3340d(칩 줄 Row→Wrap, 300px 폭 테스트). 홈 「오늘의 학습」 아래 `CurriculumHomeCard` — 심사 빌드에 **보임**. AI 회화 작성(`custom_script_screen.dart`)은 `kCustomScriptLive=false` 숨김(사용자 결정 전까지).
- **문법 서버 받기**(78f79bc, 사용자 지시 「스텝 15까지·DB 업데이트로·늘고 줄 수 있게」): 언어감각 급·문법 과 목록·순서·제목을 데이터(서버 원고 먼저, 없으면 묶음)에서, 빈 스텝 숨김, 개수 고정 없음. lessons·sfp 도 `script_publish.py` 대상 → 원고 rev 9. 내용 있는 스텝 10/15.
- **빌드**: 안드 Zealot 89(78f79bc) · iOS TestFlight 2611222346. build/ 는 올린 뒤 지움(M6 디스크 부족 — uk 규칙: iOS 빌드는 한 번에 한 세션, `pgrep -x xcodebuild` 로 확인, 끝나면 build/ 삭제).
- **qa 재검사·목록 정리**(uk 기준): 캐시 열쇠 내용 해시로(d32e2ea). 로컬 98편 불합격 251 중 134조각(174행·53편)을 D1 `audio_lines` 에서 뺌(6c80ca7, 백업 `data/tts/removed_th_20261123.json`, R2 파일 유지) — 앱은 그 줄을 기기 TTS. **재생성 134조각 = uk 「th 재생성 시작」(es 다음) 뒤**: 백업의 segs 로 moss 작업 → qa → pack.py --upload(그 편 줄을 다시 넣음). 원본 없는 162편 검사는 그때.
- **커리큘럼 §12**(7820aaa·2113501): 1~5단계, 단계·편 목록·pick·pass·daily 는 데이터(`talkverse.uk/api/curriculum/th` rev 우선 → 묶음 `assets/curriculum_th.json` rev 1 → R 대응). 빌드 안드 Zealot 91 · iOS 2611231215.
- **심사 수정·이용권**(9beb81f, 원고 rev 10): 무료 = 커리큘럼 1단계·회화 R0/R1·문법 1~2스텝·언어감각 1급, 그 밖 자물쇠 → 결제(PAYWALL_SPEC). 회화 JSON 작업 기록은 `data/review/dialogue_review_index.json` 으로(공개 원고에 AI 이름 금지, script_publish 가 막음). 개발자 메모 = kDebugMode 만. 안드 Zealot 92. **단독 iOS 빌드 중지(uk 11-23 — 통합 앱 1.0.0+15 로 출시, M6 디스크 부족)**.
- 언어감각은 이제 Claude 전용(기존 Grok 문장은 그대로). Gemini 검수 대상 없음.

# 2026-11-22 메모

- **음성**: 회화 197/250 · 언어감각 sense_L1~L10 완료(11-21 03:40~04:18, b963778). 남은 회화 53편(725조각) = **11-23 02:30 부터 3090 먼저**(uk 배정, scratchpad `tts_53c.sh` — 02:30 뒤 3090 < 8GB 확인, 06:30 PAUSE). 끝나면 uk·중국어앱에 「GPU 끝」+남은 편, `data/tts/audio_th.json` 커밋 [skip ci]. 못 끝내면 11-24 00:01 중국어 다음 차례.
- 속도 실측: 두 편 묶음 8~9분 = 시간당 약 14편.
- **스스로 정한 것(11-22 「막힌 것 각자 판단대로 완료」)**: ① CLAUDE.md §1 서명 SHA-1 을 실측값 `fa0e4ef9…6353e56` 으로 고침(10-11 메모 1번 — 옛 값 9cc4… 는 이 앱 것 아님, 빌드 46~84 모두 fa0e). ② `ios/Podfile`·`Podfile.lock`·swiftpm 은 커밋하지 않음 — 커밋하면 안드 CI 빌드가 헛되이 돌고, `ios_release.sh` 가 pod install 로 다시 만든다. ③ `data/review/course/*_write_old.md`(Grok 첫 답, 화자 순서 틀린 8편)는 미커밋 보관 — 지워도 됨.
- 크롬 규칙(11-22): Grok 크롬 PC 9259 는 작업 때만 켜고 끝나면 끔, 터널도 닫음(지금 둘 다 꺼짐).

# 2026-11-19 밤 메모(「1 2 3 모두 진행」)

- **ja-parity §2 완료**(2218a61·1b35924): 언어감각 10급(`sense_course_screen.dart`, 외울 대화 Grok 10편 = `tools/sense_import.py`, 서버 원고 rev 7 에 `grammar/sense_course.json` 포함) · 외래어 3단계+퀴즈(`loanword_quiz_screen.dart`) · 장면 글 A → 이름(`sceneShown`).
- **빌드**: pubspec 에 R0~R4 하위 폴더 38개 추가(90f2d65 — 없으면 APK 에 회화가 안 들어감). CI Flutter 3.47.7 고정(최신 stable 은 Gradle 9.3.1 요구). 안드 81(Zealot·PC 백업, 서명 fa0e4ef9…) · iOS 2611192202(TestFlight 처리 확인 안 함). pod install 이 남긴 ios/Podfile·Podfile.lock·swiftpm 은 미커밋.
- **장면 컷**: R3·R4 24편(남·여 48) Grok 그림 → th-art 75d2a59, 서버 192편 게시.
- **내 코스 86편 Grok**(f3aee49): `tools/course_regrok.py prompts|apply` + `tools/grok/batch_course.sh`(25편마다 새 방). variants.json overrides 19건 비움(옛 대사 덮어씀). content_manifest 무선 갱신 = push 가 배포(공개 manifest 확인). 생성 음성 없음.
- **음성 남은 것**: 11-20 03:40 r4_work_b4·r4_work_c1(scratchpad tts_window24.sh, 끝나면 uk 에 「GPU 끝」 — 뒤에 베트남어). 11-21 03:40 언어감각 외울 대화 10편 100조각(uk 배정, 아직 음성 계획 파일 없음).

# 2026-11-10 마감 메모(허브 정리 지시로 세션 종료)

- **원고 서버 받기(11/18, 일본어앱 113·114 와 같게)**: f9503ac — `ScriptSync`(켤 때마다 15초 상한) · R2 `script/th` rev 1(226편) · 턴 잠금 `data/review/turn_lock_th.json`. 원고를 고치면 `python3 tools/script_publish.py --publish` 후 `assets/data/script_rev.json` 커밋. **심사 준비 기준(11/18 사용자: 회화 급마다 30%·단어 그림 공용 DB·장면 컷 10장·원고 서버) 충족** — 회화 226(R0 53·R1 70·R2 65·R3 20·R4 18), 장면 344편, uk 에 보고함. 남은 것: 일본어앱 수준 맞추기(전달문 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md` §2 — 언어감각 과정 외울 대화 꼴·외국어 단어 퀴즈·〇〇 → 이름), 안드+iOS 빌드, uk 에 해시·패키지·rev 보고.
- **회화 원칙(11/18 사용자)**: Claude 는 초안까지만, 대사는 Grok(빠른 모드)이 전부 새로 쓰고 그대로 붙여 넣기 — Claude 는 형식·검사만. Grok 시작 전 uk 에 「Grok 대사 작성 N편」 알리고 순서 받기. Grok 안 거친 편: 회화 6편(r1_love_a1·r1_love_c1·r1_survival_s1·r1_survival_s2·r2_love_b1·r3_love_b1)과 내 코스 86편 — uk 에 보고함. 사용자(11/18): 섞인 건 괜찮고 줄 50% 이상이 Grok 것이면 됨 → **Grok 다시 쓰기 11편**(기록 없는 6편 + 50% 미만 r1_friends_a1·r1_love_a8·r1_friends_a5·r2_study_b2·r1_culture_a4). uk 순서표 5번째(de→pt→my→es→th) — **11/19 완료**(9b7bb08, 서버 원고 rev 2, Grok 줄 100%). **음성 11편 다시 만들기 완료(11/19 03:40~04:42, 11/11 생성·업로드, uk 에 「GPU 끝」 보냄)** — 앱은 이제 새 대사와 새 음성이 맞음. 옛 조각은 PC `D:\tts_test\job\out\th_old_20261119`(지워도 됨).
- **회화 집필(Grok)**: R_next 72편 **전부 완료**(11/19 04:06 남은 R3·R4 24편 — a49d156, 서버 원고 rev 3 = 250편, Grok 줄 100%, uk 에 보고). 24편 음성 22편 완료(11/19 04:43~06:31, uk 에 「GPU 끝」) — **남은 2편 r4_work_b4·r4_work_c1** 은 uk 「지금 시작」 받으면(시간창 없음 — 12/02 폐지, `~/tts_work/th/PAUSE` 지우고 run_all.py, 전체 197편). 메모 칸 정리 11/19: 작업 표시 44줄 삭제·다시 쓴 편 메모 3줄 맞춤, 서버 원고 rev 6, build_from_write 칸 수 경고 추가. 그 밖 뒷일 · 장면 컷(batch_scene.sh, Grok 이라 uk 순서 받기) · REVIEW_th 갱신. ⚠ pubspec 에 `assets/data/dialogues/` 한 줄뿐 — 하위 폴더 R0~R4 가 번들에 들어가는지 다음 빌드 때 AssetManifest 로 확인(안 들어가면 R0~R4 폴더를 pubspec 에 추가).
  - 실행: `python3 tools/make_write_prompt.py data/plans/R_next.json --short <ids>` → `zsh tools/grok/batch_write.sh data/plans/R_next.json <ids>`. Grok 주간 한도는 11/16 초기화됨 — 재개 가능(빠른 모드·답 3분 상한·프롬프트 한 줄, `~/logs/rc/RELAY_grok_20261109.md`).
  - Grok = PC 크롬 9259(D:\chrome-grok-th, 예약 작업 Grok-Chrome-th-9259, 9258 은 de). 터널 `ssh -fN -L 9259:127.0.0.1:9259 pc`(M4 쪽도 9259), 쿠키 `ssh macmini4 '/usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 9259'`. gk.py 가 **빠른** 모드 확인(아니면 바꿈; 11/18 사용자 지시 — 문법 세션 외 전부 빠른, 전문가 강제 스크립트 금지)·답 3분 상한(넘으면 중지)·가상화 목록 대응.
  - 빠른 모드로 쓴 R0 5편(r0_friends_c2·r0_study_a4·r0_study_c1·r0_work_a3·r0_life_a6) (11/18부터 빠른 모드로) 재작성, 감사 major 10편(scratchpad audit — r1_friends_a4 r1_travel_a3 r2_love_b10 r3_culture_b2 r3_love_b5 r3_love_b6 r3_love_b7 r3_work_b2 r4_culture_b2 r4_love_b3) 수정.
  - 새 편 후처리 남음: check_dialogues --fix-rd(~/venvs/th) · add_lemmas · add_emoji · make_plan, 장면 컷(batch_scene.sh — 첨부는 PC 경로 필요), REVIEW_th 갱신, 빌드(안드+iOS; 빌드 79 iOS·Zealot 미업로드).
- **음성**: 173/173 편 생성·D1/R2 업로드 완료(11/10 16:24). uk 에 "GPU 끝" 보냄(11/17). 중간 wav(828MB) 삭제. uk 가 DB 에서 173편 3,296줄 확인. 앞으로 새 음성: 시간창 없음(12/02 사용자 폐지), 3090 순서(짐프리 → 문법 영상 → 음성)와 uk 「지금 시작」만 따름 — 돌릴 것이 생기면 uk 에 「시험 준비됨」 먼저.
- **D1·R2 대조(11/10)**: 음성 97편 1,558줄·장면 344편 1,376장 전부 올라가 있음(로컬 `_v1` 10폴더는 옛 판이라 안 올림). 회화·단어표는 D1 표가 없음(앱 번들·GitHub). 무선 갱신 매니페스트에 회화가 들어 있는지 미확인.
- **정리(11/10)**: build·.dart_tool·android/.gradle·ios/Pods 삭제(약 2.1GB). 다음 빌드 전 `flutter pub get`·`pod install`.
- **지울 후보(애매해서 둠)**: `data/review/scene/*_v1`(옛 판 그림 10폴더), `corpus/cliff3/*.log`.

# 2026-10-26 마감 메모

- 끝: 아이콘 「ก」·talkverse.uk 화면 톤(빌드 48, Zealot 「태국어유니버스」 첫 업로드) · Supabase 이관 조사·Talkverse ID 설계(`docs/CLOUDFLARE_MIGRATION.md`) · 원본 보관 R2 `supabase-archive/talkverse/`(16개) · D1 적재용 SQL PC `D:\backup\supabase_talkverse_20261026\`.
- **2026-11-02 변경**: Talkverse ID(D1·인증 Worker·로그인·Supabase tv_ 데이터 옮기기)는 사용자 지시로 **talkverse.uk 세션이 맡는다**(현행 설계 talkverse-uk `docs/talkverse-id/README.md`, D1 이름은 `talkverse-auth`). 태국어앱은 Worker 주소·API 확정본을 받으면 §2-8(backend.dart·auth_service.dart·딥링크 `talkverse.th://auth`)만 바꾼다. 아래 "다음" 줄은 옛 계획.
- iOS: 빌드 2611012241 아카이브·서명까지 됨, App Store Connect 레코드(번들 ID `com.talkverse.thaiUniverse`) 생기면 `bash tools/ios_release.sh --no-build`.
- 다음(옛 계획): Workers 요금제 결정 뒤 D1 `talkverse-accounts`·`talkverse-db` 생성·적재 → `talkverse-auth`·`talkverse-api` 구현 → 앱 `auth_service.dart`·`dev_notes.dart` 교체(설계 §2-8) → 배포 후 talkverse.uk 세션에 알림. 사용자 몫: `auth.talkverse.uk` 도메인, Google·Kakao 콜백 등록, Resend 가입·키, 시크릿 입력.
- 주의: M6 에는 wrangler 로그인이 없다 — R2·D1 작업은 M4(`ssh macmini4`, `~/talkverse-uk` 에서 `npx wrangler`). 폰에서 화면 톤 미확인.

---

# Zealot 설정 — 확인 필요 (2026-10-11)

설정만 했다(빌드·업로드·커밋·푸시 안 함). 바뀐 파일: `tools/zealot_push.sh`(새 파일), `CLAUDE.md` §2-1, 이 메모.

1. **`CLAUDE.md` §1 의 서명 SHA-1 이 실제와 다르다.** 문서에는 `9cc4bc93…288476b` "여야 한다"고 적혀 있는데, 릴리스 APK(빌드 46)와 로컬 `upload-keystore.jks` 는 둘 다 `fa0e4ef9d09f48abbf270034cc6ac761e6353e56`(CN=ThaiUniverse)다. 릴리스와 로컬 키는 서로 일치하므로 덮어 설치에는 문제없어 보이고, 문서 값이 옛것(또는 다른 앱 것)으로 보인다 — §1 을 `fa0e…` 로 고칠지 확인 필요(고치지 않고 그대로 뒀다). 폰에 깔린 앱의 서명은 확인하지 못했다.
2. **Zealot 에 올릴 APK 의 출처.** 기본을 GitHub `latest` 릴리스 APK 로 잡았다(빌드 번호 = 실행 번호라 항상 증가). 로컬 빌드는 `pubspec.yaml` 이 `0.2.0+2` 라 그대로는 버전 코드 2 → 폰의 46 위에 설치 불가. 전역 규칙("빌드했으면 올린다")대로 맥 로컬 빌드를 주로 쓸 거라면 빌드 번호 규칙(예: 릴리스 번호 + 1000)을 정해야 한다.
3. **Zealot 앱이름 「태국어유니버스」**(앱 표시 이름 그대로)로 정했다. 영문 이름을 원하면 첫 업로드 전에 `tools/zealot_push.sh` 의 `APP_NAME` 과 `CLAUDE.md` §2-1 을 같이 바꿀 것.
4. **첫 업로드는 아직 안 했다.** 지시가 오면 `tools/zealot_push.sh` 한 번 실행(릴리스 빌드 46 이 올라간다).

---

# 다음에 할 내용 (2026-10-11)

> 2026-10-06~11 세션(맥미니, lab 계정)의 마감 메모. 이 세션은 **인계만 받고 새 작업은 하지 않았다** — 코드·에셋·저장소 변경 없음. 아래 「인수인계 (2026-10-06 기준)」 본문이 그대로 유효하고, 이 절은 그 위에 덧붙이는 것이다.

## 현재 상태

| 항목 | 상태 | 근거 |
|---|---|---|
| 이번 세션에서 한 일 | HANDOFF.md·CLAUDE.md 읽기, 원격 일치 확인, 이 메모 작성 | 그 밖의 작업 없음 |
| 앱 저장소 | 로컬 HEAD = 원격 master = `e98aa2b` | 2026-10-06 `git ls-remote` 로 확인. 그 뒤로는 다시 확인 안 함 |
| 이 메모 | **미커밋·미푸시** | HANDOFF.md 만 수정됨. `.md` 만 바뀐 푸시는 APK 빌드를 돌리지 않는다(CLAUDE.md §2) |
| 릴리스 | 빌드 46(version 0.2.0, 「추가 교육 단어」 포함) | 아래 본문 §1 — 이번 세션에서 재확인 안 함 |
| 작업 트리 | 수정 87개 + 미추적 2개(`.claude/settings.local.json`, `ios/Podfile`) | 2026-10-06 `git status`. 수정분이 줄바꿈 차이뿐이라는 것은 본문 §1 의 서술이고 이번 세션에서 다시 재 보지 않았다 |
| `git status` 의 `ahead 4` | 추적 참조가 낡은 표시 | `git fetch origin` 을 아직 안 했다 |
| S25 빌드 46 설치 | **미확인** | |
| 개발자 메모 `tv_dev_notes` open 건 | **미확인** | 조회 안 함 |

## 남은 일 (순서대로)

1. **이 메모 커밋·푸시** — `git add HANDOFF.md` 로 파일을 지정해 커밋하고, 본문 §2 의 토큰 헬퍼 방식으로 푸시한다.
2. **추적 참조 정리** — `git fetch origin`(이 저장소), `~/talkverse-uk` 도 같은 방식.
3. **개발자 메모 조회** — `select * from tv_dev_notes where status='open' order by created_at;` 로 open 건을 보고, 있으면 고친다. 닫는 방법은 아래 주의 참조.
4. **폰 확인(사용자)** — S25 에서 「앱 업데이트」로 빌드 46 설치 → 단어장 → 「추가 교육 단어」(학년 칩·검색·발음) 확인, 「중요 단어」 수가 1,631 줄었는지 확인.
5. 사용자 결정이 나오면 아래 「대기 중인 사용자 확인 사항」을 처리.

## 주의할 점 (2026-10-06 이후 전역 지침에서 바뀐 것)

- **개발자 메모를 닫는 `update` 를 Supabase MCP 로 실행하지 말 것.** 원격 제어 세션에서 MCP 로 UPDATE·DELETE·DROP 을 보내면 확인 창이 앱에 뜨지 않아 세션이 무한 로딩된다(다른 세션에서 여러 번 발생). CLAUDE.md §9 의 `update … set status='done'` 흐름은 이 제약과 부딪힌다 — MCP 는 SELECT 만 쓰고, 닫는 쪽은 쿼리와 영향 건수를 사용자에게 제시해 사용자가 실행하거나, 좁은 액션의 키 검증 RPC 를 따로 만들지 사용자에게 묻는다.
- **맥 `~/OneDrive` 는 지금 읽기 실패.** OneDrive 를 독립 설치본으로 바꿨고 사용자 로그인 전까지 동기화되지 않는다. `~/OneDrive/APIs/_KEYS.env` 도 못 읽는다 — 필요하면 PC `D:\OneDrive` 에서 가져온다.
- **앱을 로컬에서 빌드했으면 Zealot 에 올린다**(2026-10-10 전 세션 공통 지시): `~/bin/zealot-upload <파일> "<앱이름>" -c "<변경 한 줄>"` 후 설치 주소를 사용자에게 알린다. 이 앱은 아직 올린 적이 없어 **앱이름이 정해지지 않았다** — 처음 올릴 때 정하고 CLAUDE.md 에 적는다. 이 앱의 APK 는 보통 CI 가 만들므로, 맥 로컬 빌드(아직 해 본 적 없음)를 할 때만 해당한다.
- **세션은 필요할 때만 켠다**(2026-10-07 지시, 램 16GB). 이 폴더의 원격 제어 세션은 2026-10-07 에 닫힌 목록에 있었다 — 다시 띄우는 줄은 `~/logs/rc/closed_20261007.sh`.
- 맥미니가 오프라인으로 보이면 `ssh talkverse@100.113.176.43`(같은 맥미니의 두 번째 Tailscale 주소).
- 커밋은 반드시 파일 지정 `git add`(`git add -A` 금지 — 줄바꿈만 바뀐 파일이 딸려 들어감). 본문 §2 의 나머지 주의도 그대로.

## 대기 중인 사용자 확인 사항

1. `corpus/cliff3/` 코퍼스 원본 `.txt.gz` 650MB 를 지워도 되는지 — 답이 올 때까지 지우지 않는다.
2. 공개 저장소 과거 커밋의 출처 문자열·원서 전사(`9248fe6` 의 `pages/*.md`)를 history rewrite + 강제 푸시로 지울지.
3. 자동 성조 오류를 검토할지.
4. 미추적 `ios/Podfile` 을 저장소에 넣을지 버릴지(맥 flutter 가 만든 것, 필요 여부 미확인).
5. 개발자 메모를 닫는 방법 — 사용자가 직접 SQL 실행 / 전용 RPC 추가 중 어느 쪽으로 할지.

---

# 태국어유니버스 — 인수인계 (2026-10-06 기준)

> 새 세션은 이 파일 → `CLAUDE.md` 순으로 읽고 이어간다. 빌드·서명·배포·공개 저장소 규칙은 CLAUDE.md §1~§4, 기능별 설명은 §5~§9.
> 출처 이름(자막·말뭉치 제공처, 영상 서비스, 작품 제목)이 필요한 상세는 git 제외 파일 `corpus/HANDOFF.md` 맨 앞 절에 있다(맥미니 로컬 전용).
> 직전 세션: 맥미니, talkverse.world 계정(2026-10-02 lab → world 이전), 2026-10-03~06.

## 1. 지금 상태

| 항목 | 상태 | 값 · 근거 |
|---|---|---|
| 앱 저장소 `talkverselab/talkverse-th` | 푸시됨 | 마지막 기능 커밋 `857f639`(추가 교육 단어) + 이 HANDOFF 커밋. 원격 master = 로컬 HEAD 확인(2026-10-06 `git fetch`) |
| 앱 릴리스 | 게시됨 | GitHub Actions 실행 #46 성공 → `latest` 릴리스 `latest.json` = build 46, version 0.2.0, sha 857f639 |
| 폰(S25)에 빌드 46 설치 | **미확인** | 앱 안 「앱 업데이트」로 받아야 함. 「단어장 → 📎 추가 교육 단어」 화면 실기기 확인 안 함 |
| 추가 교육 단어 | 완료 | 교육부 기초 단어(ป.1~3) 2,625개 중 단어장에 있음 994 / 없음 1,631(ป.1 230·ป.2 683·ป.3 718). 없는 1,631개를 별도 화면에 학년별 나열, `standardEntries`(중요 단어·루트 표준 단계)에서는 제외 |
| `flutter analyze` / `flutter test` | 통과 | 맥미니에서 이슈 0 / 28개 통과(2026-10-03) |
| 사이트 talkverse.uk 태국어 페이지 | 배포됨·라이브 확인 | talkverse-uk `20d4094`, Worker 버전 `0f2eef24-6711-43a3-b095-c30e408a95b8`. 절벽 곡선 3종 + 코퍼스 절벽선·차이 음영 + 「절벽 비교」 표 + 「교육부 기초 단어와 비교」 표 |
| talkverse-uk 저장소 | 푸시됨 | origin/main = `20d4094`(로컬 `ahead 4` 표시는 URL 로 푸시해서 추적 참조가 낡은 것 — `git fetch` 하면 사라짐) |
| 절벽 R1·R2·R3·R4 | 확정 | ① 원래 50편 260,333토큰 109·149·295·642 / ② 추가 드라마 20편 771영상 914,368토큰 101·136·260·536 / ③ 코퍼스 50,361,190토큰 120·172·381·923 |
| 단어 겹침(원래 절벽 단어 중 코퍼스 같은 절벽 안) | 확정 | R1 90/109 · R2 127/149 · R3 236/295 · R4 524/642 |
| ② 추가 소스 계수 | 완료 | 1,011개(목록 1,014 중 중복 3): 자막 771(직접 195·자동 576), 자막 없음 236, 연령 제한 4(건너뜀) |
| 작업 트리 미커밋 | 커밋하지 말 것 | 약 91개 파일이 줄바꿈(CRLF↔LF)만 다름(`git diff --ignore-cr-at-eol` 비어 있음). 미추적 `.claude/settings.local.json`, `ios/Podfile`(맥 flutter 가 만든 것 — 필요 여부 **미확인**) |
| 개발자 메모 `tv_dev_notes` open 건 | **미확인** | 이번 세션에서 조회 안 함 |
| 코퍼스 원본 `corpus/cliff3/` 의 코퍼스 원본 `.txt.gz`(650MB, 파일명은 `corpus/HANDOFF.md`) | 남아 있음 | 지워도 되는지 사용자에게 물었으나 답 없음 — 지우지 말 것 |
| 백그라운드 작업 | 없음 | 계수·CI 감시·로컬 서버 모두 종료 확인 |

## 2. 막혀 있는 것 · 주의

| 문제 | 원인 | 푸는 방법 | 안 되는 방법 |
|---|---|---|---|
| 맥미니에서 talkverse-uk `git pull/push` | 그 저장소 remote 가 `git@github.com:`(SSH)인데 맥에 GitHub SSH 키 없음 → `Permission denied (publickey)` | 토큰 헬퍼로 HTTPS: `T=$(gh auth token --user talkverselab); git -c credential.helper= -c "credential.helper=!f(){ echo username=x-access-token; echo password=$T; };f" push https://github.com/talkverselab/talkverse-uk.git main` (pull 도 같은 방식) | `gh auth switch` — 맥 gh 활성 계정은 `gpyungbusan`(다른 세션용), 바꾸지 말 것 |
| 맥미니에서 talkverse-th 푸시 | remote 는 HTTPS 이나 기본 자격 증명 동작 **미확인** | 위와 같은 토큰 헬퍼로 `https://github.com/talkverselab/talkverse-th.git HEAD:master` (이번 세션 전부 이 방식으로 성공) | — |
| 노트북에서 SSH 로 `git pull` | 노트북 git 이 SSH 세션에서는 GitHub 자격 증명을 못 읽음(`could not read Username`) | 맥에서 번들 넘기기: `git bundle create uk.bundle main` → `scp uk.bundle laptop:C:/Users/Johnjeon/uk.bundle` → `ssh laptop 'cmd /c "cd /d C:\Users\Johnjeon\talkverse-uk && git pull --ff-only C:\Users\Johnjeon\uk.bundle main"'` | 노트북 PowerShell 에 `&&` (기본 셸이 PowerShell 5 → 파서 오류). `cmd /c "..."` 로 감쌀 것 |
| talkverse.uk 배포 | 2026-10-03엔 맥 wrangler 미로그인이라 노트북에서 배포함 | 2026-10-06 확인: 맥 `npx wrangler whoami` = talkverse.lab OAuth 로그인됨 → 맥에서 `cd ~/talkverse-uk && npx wrangler deploy` 가능(맥에서 실제 배포는 **미확인**). 안 되면 노트북에서 위 번들 pull 후 `npx wrangler deploy` | `_KEYS.env` 에 Cloudflare 토큰 없음 |
| 맥 `python3` | yt-dlp(Homebrew) 설치 때 Homebrew Python 3.14 가 `python3` 를 가져감, 여기엔 pythainlp 없음 | pythainlp 쓰는 스크립트(`corpus/cliff3/count_added.py`, `tools/vocab_pipeline/*`) = `/usr/bin/python3`(3.9, pythainlp 5.3.8). talkverse-uk `tools/th_cliff3.py` = `python3`(3.14, `write_text(newline=)` 때문에 3.10+ 필요) | 3.9 로 th_cliff3.py 실행 → TypeError |
| 맥에서 flutter 실행 후 | `flutter analyze/test` 가 `analysis_options.yaml`·`ios/Flutter/*.xcconfig`·`pubspec.lock` 을 고침 | 커밋 전 `git checkout -- analysis_options.yaml ios/Flutter/Debug.xcconfig ios/Flutter/Release.xcconfig pubspec.lock`, 커밋은 파일을 지정해 `git add` | `git add -A`(줄바꿈만 바뀐 91개가 딸려 들어감) |
| 맥에 adb 없음 | 설치 안 함 | 폰 설치는 앱 「앱 업데이트」 또는 노트북 adb(`%LOCALAPPDATA%\Android\platform-tools\adb.exe`, PATH 미등록) | — |
| 연령 제한 영상 4개 | 영상 사이트 로그인 필요 | 계정 쿠키(`--cookies-from-browser`)를 쓰면 되지만 사용자 계정 사용이라 하지 않음 — 수치 영향 미미 | — |
| 맥에서 OneDrive 전자책 폴더 읽기 | 클라우드 전용 → `Resource deadlock avoided` | PC `D:\OneDrive\...` 에서 `scp pc:"D:/OneDrive/..."` | 맥에 내려받기(용량) |

## 3. 다음 할 일 (순서대로)

진행 중인 사용자 요청은 없다. 아래는 남은 확인·정리 항목.

1. **폰 확인(사용자)** — S25 에서 앱 → 프로필·설정 → 「앱 업데이트」로 build 46 설치 → 단어장 → 「📎 추가 교육 단어」(학년 칩·검색·발음) 확인. 「중요 단어」 전체 수가 1,631 줄었는지 확인.
2. **개발자 메모 처리** — Supabase 프로젝트 `Talkverse`(CLAUDE.md §9 흐름): `select * from tv_dev_notes where status='open' order by created_at;` → 고친 뒤 `update ... set status='done', resolution=..., resolved_at=now()`.
3. **맥 추적 참조 정리** — `cd ~/talkverse/th && git fetch origin`, `cd ~/talkverse-uk && git fetch`(SSH 막히면 생략 가능, 기능 영향 없음).
4. **사용자 결정 대기** — (a) `corpus/cliff3/` 코퍼스 원본 `.txt.gz` 650MB 삭제 여부 (b) 공개 저장소 과거 커밋의 출처 문자열·원서 전사(`9248fe6` 의 `pages/*.md`) 제거를 위한 history rewrite + 강제 푸시 여부 (c) 자동 성조 오류 검토.
5. 절벽 그래프·비교표를 다시 만들 때: `cd ~/talkverse-uk && python3 tools/th_cliff3.py` → `public/talkverse/lang/th.html` 의 `<!--cliff3-->` 구간 교체 → 데스크톱·390px 확인 → 커밋·푸시(§2 토큰 방식) → `npx wrangler deploy` → `curl -sL https://talkverse.uk/talkverse/lang/th | grep 절벽 비교`.
   - 화면 캡처: 맥 `~/Library/Caches/ms-playwright/chromium-1148/chrome-mac/Chromium.app/Contents/MacOS/Chromium --headless=new --window-size=390,4200 --screenshot=out.png <url>` (로컬 서버 `python3 -m http.server 8765` 를 `public/` 에서).

### 반복 절차
```
# 문장만 고쳤을 때(APK 불필요) — /usr/bin/python3
/usr/bin/python3 drafts/script_engine/build_scripts.py && /usr/bin/python3 drafts/script_engine/publish_to_app.py   # manifest 자동 갱신 → 커밋·푸시

# 코드 변경 → 푸시하면 CI 가 APK + latest.json (CLAUDE.md §2)
flutter analyze && flutter test          # 맥미니 가능, 끝나면 §2 의 되돌리기
# CI 확인
GH_TOKEN=$(gh auth token --user talkverselab) gh run list -R talkverselab/talkverse-th -L1
# 케이블 설치는 노트북에서: adb -s R3CY20HDN2K install --user 0 -r <apk>
```

### 에셋 생성 순서 (단어 데이터 바꿀 때, `/usr/bin/python3 -X utf8`)
1. `tools/vocab_pipeline/build_spoken_freq.py` → `assets/data/wordsets/th_top1000.csv` (로컬 `corpus/` 통계)
2. `build_phrasebook.py` → `phrasebook_parsed.json`(로컬 전용)
3. `build_vocab.py` → `th_vocab.json`·`th_topics.json`·`th_expressions.json`·`th_roots.json`
4. `build_obec.py` → `assets/data/wordsets/th_obec_basic.json` (`inVocab` 갱신 — 추가 교육 단어 수가 바뀜. 앱은 실행 시 단어장과 다시 대조하므로 코드 수정 불필요)
5. `tools/tone_pipeline/build_tones.py` → `th_tones.json`
6. `flutter test`

## 4. 기계별 준비 상태

| | 맥미니 (주 작업기, `ssh talkverse@100.73.137.80`) | 노트북 (맥에서 `ssh laptop`) | PC (맥에서 `ssh pc`) |
|---|---|---|---|
| 앱 repo | `~/talkverse/th` — HEAD 최신, 줄바꿈 차이만 미커밋 | `C:\Users\Johnjeon\talkverse\th` — `7ff85fd` 에 멈춤(3커밋 뒤처짐, SSH 로는 pull 불가 → 번들 또는 노트북에서 직접 pull) | 없음 |
| 사이트 repo | `~/talkverse-uk` — `20d4094` | `C:\Users\Johnjeon\talkverse-uk` — `20d4094`(번들로 맞춤) | 없음 |
| 코퍼스(로컬 전용, git 제외) | `~/talkverse/th/corpus/` (`cliff3/` 빈도 파일, `analysis_th_tiers.csv`, `HANDOFF.md`) | 옛 사본(갱신 안 됨) | 없음 |
| 파이썬 | `/usr/bin/python3` 3.9 + pythainlp 5.3.8 / `python3` = Homebrew 3.14 | 미확인 | — |
| Flutter | `/opt/homebrew/bin/flutter` 3.47.6 (analyze·test 됨, APK 빌드는 안 해 봄 — **미확인**) | `C:\flutter\bin\flutter.bat` | — |
| adb | 없음 | `%LOCALAPPDATA%\Android\platform-tools\adb.exe` | — |
| 서명 키 | `android/key.properties`·`android/app/upload-keystore.jks` 있음 | `android\key.properties` 있음 | — |
| yt-dlp | Homebrew 2026.08.19 (`--js-runtimes node`) | — | — |
| wrangler | talkverse.lab OAuth 로그인됨(2026-10-06 확인) | 로그인됨(2026-10-03 배포 성공) | — |
| GitHub | gh 계정 talkverselab(비활성)·gpyungbusan(활성) — 토큰 헬퍼로만 사용 | SSH 세션에선 자격 증명 불가 | — |
| 키 파일 | `~/OneDrive/APIs/_KEYS.env`(Cloudflare 토큰 없음), Supabase 접속값은 `lib/core/backend.dart`(공개 키) | `OneDrive\APIs\_KEYS.env` | — |
| 기타 | headless Chromium(위 §3-5 경로) | — | `D:\OneDrive` 전체 동기화 — 태국어 교재 MD `D:\OneDrive\01_전자책_외국어\전자책_MD\01.04_동남아시아어\01.04.02.태국어\`(개인 소장본, 공개 금지) |

## 5. 결정 사항 (바꾸지 말 것)

- **답변·보고는 한국어.** 독음은 **한글만**(로마자는 매뉴얼·성조 로마자 모드·외국어 UI 모드만 예외), 이탤릭 안 씀.
- 디자인: 크림 배경·직각 타일 플랫, 그라데이션·글로우·마스코트 금지. 주색 하늘색 `#3F9FD6`.
- **출처 노출 금지**: CLAUDE.md §4. 커밋 메시지 포함. 출처 메모는 `corpus/` 에만. (talkverse.uk 페이지의 공개 연구 코퍼스 이름 표기는 그 사이트의 기존 관례 — 영상 서비스명·작품 제목은 금지.)
- 대화 8턴. 남성 화자 남성 음성, 여성 화자 여성 음성, 단어·표현은 여성 음성, 재생 1초 지연.
- 요청이 "푸시/설치"면 commit → push → 빌드 → `adb install --user 0 -r` → 실행까지(폰 연결돼 있으면 묻지 말 것).
- 서명 키 새로 만들지 말 것(CLAUDE.md §1).
- **원래 50편 유지**(2026-10-03): 추가 소스로 늘리지 않는다. 사용자 판단 "충분하네 딱봐도" — 그래프에 코퍼스 절벽을 함께 그려 충분함을 보인다. 원래 목록의 코퍼스 커버율(R1 50.5% 등)은 페이지에 넣지 않았다.
- **추가 교육 단어**(2026-10-03): 교육 자료 = 태국 교육부 기초 단어 목록(ป.1~3, `th_obec_basic.json`). 우리 단어장에 없는 것만 「추가 교육 단어」로 나열하고 **가르치지 않는다**(알고도 안 가르친다는 걸 앱·사이트에 밝힘). 출처 목록에 주제(도메인)가 없으므로 주제 분류는 하지 않고 학년만 쓴다. 교재 전자책(시판 교재)은 이 용도로 쓰지 않는다.
- 연령 제한 영상은 계정 쿠키로 받지 않고 건너뛴다.
- woojoo.page·g-pyung.com 등 다른 사이트에 이 작업을 섞지 않는다(전역 CLAUDE.md).

## 푸시 확인
- 이 파일을 담은 커밋은 맥미니에서 §2 의 토큰 방식으로 푸시했다. 확인: `git ls-remote https://github.com/talkverselab/talkverse-th.git refs/heads/master` 가 이 커밋 해시와 같으면 푸시된 것.

## 2026-11-23 17:40 음성 재생성 끝
- 지웠던 174줄 중 90줄 복귀(R2·D1, D1 th 5030줄). 88줄(원래 174줄 가운데 84 + 점수 0 조각 4)은 3회 재생성 뒤에도 0.85 미만이라 계속 기기 TTS — 목록 `data/tts/still_out_th_20261123.json`.
- 도구: `tools/tts/pack.py --min-sim 0.85`(미달 조각 든 줄 제외), 재생성 스크립트 `~/tts_work/th/regen.py`(seed 1009+211·회차, 출력 retake t4~t6), 로그 `regen.log`.
- 남은 88줄 처리 방식(문장 손보기 / 기준 낮추기 / 그대로) = uk·사용자 판단 대기.
- 17:50 uk 판단: 88줄은 지금은 기기 TTS 그대로(기준·문장 유지). 음성 순서가 한 바퀴 돈 뒤 그 줄만 같은 성별의 다른 화자 참고 음성으로 1회 더 시도 → 안 되면 그대로 TTS. uk 가 순서를 알려 주면 시작.
- 2026-11-24 `run_all.py` 3회째 재생성본이 채점 없이 pack 되던 버그 수정(d20ba18). M6 `~/tts_work/th/wav/retake` 에 채점 전 t3 68조각(26편, 그중 26조각은 본 wav 없음 → PC 에서 받아야 함) — **지우지 말 것**, uk 차례에 다시 채점 → 바뀐 편만 pack. t1·t2 파일 303개도 같이 남아 있음(폴더째 다시 받은 것).
- `run_all.py` 의 pack 에는 `--min-sim` 이 없다 — 그대로 돌리면 0.85 미만 줄도 목록에 들어간다(uk 와 정할 것).
- 2026-11-24 `qa.py`: 채점만(--jobs 없음) 할 때 tries 가 오르던 버그 수정, 한도는 `TTS_TRIES`(기본 3). PC 파일과 견주니 이미 부풀려진 tries 는 0건. 채점 차례 = pt → es → ar → vi → th(uk).
- 88줄 재시도 주의: PC 에 t1~t3 뿐 아니라 재생성분 t4~t6(134·86·76)도 있어 건너뛴다 → **t7 부터** 새 번호로(다른 화자 reference). `regen.py` 의 `t{3 + rnd}` 를 그대로 돌리지 말 것.
- 2026-11-24 23:28 「th 채점 차례」 끝: t3 68조각 중 42조각 채점(26조각은 지금 대본에 없는 옛 조각 이름 — 건너뜀), 7조각 나아져 6편 다시 올림(r0_work_a3·r2_love_c1·r2_work_b7·r2_work_c3·r4_friends_b5·r4_study_b2). tries 변동 0. 백업 `~/tts_work/th/bak_20261124_t3`(188MB, 지울 후보). 스크립트 `~/tts_work/th/rescore_t3.py`.
- 대사에 한글 지문 섞임 4곳(보고만): r3_culture_b1 턴 1·7·10, r2_study_b1 턴 6.
- 2026-11-24 23:4x 사용자 지시(uk 전달) 「음성작업 하던거 하고 멈춰줘」 — 채점은 끝났고, **음성 일(끝 재생성 72조각 등)은 새로 시작하지 않는다.** uk 가 다시 하라는 신호를 보낼 때까지 대기.
- 2026-11-24 밤 uk 지시: sense_L2 5번 턴(05_m·05_f, 같은 조각 05_0_c) D1 목록에서 뺌(백업 `data/tts/removed_th_20261124.json`, 나머지 18줄 sha 그대로). 끝 재생성 묶음 = **72조각, t7 부터, 같은 성별 다른 화자** — uk 신호 전에는 시작하지 않음.
- 한글 지문 섞인 조각(그대로 둠, 사용자 결정 대기): r3_culture_b1 `01_0_m`·`01_0_f`·`07_1_m`·`07_1_f`·`10_0_c`, r2_study_b1 `06_0_c` — 모두 음성으로 만들어져 서버 목록에 있음(8줄). 두 편은 M6 에 wav·qa 점수가 없어(받아쓰기 안 한 162편) 한글이 실제로 어떻게 읽혔는지는 미확인.

## 2026-11-25 대사 4곳 한국어 지문 뺌 (사용자 결정, uk 전달)
- r3_culture_b1 턴 1·7·10, r2_study_b1 턴 6 — th·rd·ko 의 지문만 뺌(턴 6 은 `final_진짜final_진짜จริง` → `final_final_จริง`, ko 는 번역이라 그대로). 원고·`data/tts/plan`·`turn_lock_th.json` 같이 고침. 서버 원고 **rev 11**.
- 다시 만들 음성 표시: `data/tts/redo_th_20261125.json`(서버 줄 8개 · 조각 6개). **음성 일은 멈춤 상태 — 굽지 않았고 D1 줄도 그대로**(D1 의 text·rd·ko 칸에는 옛 지문이 남아 있음, pack 때 바뀜). 음성 일이 열리면: 이 6조각 PC 옛 파일을 지우거나 새 이름으로 만들고 → qa → pack. 끝 재생성 72조각과 한 묶음으로.
- 2026-11-25 사용자 지시(uk 전달): 회화 장면 그림은 **공개 65편 것만**. 65편 밖 회화 그림은 단어 그림이 끝날 때까지 멈춤(그리기·발주 모두). 이 세션은 지시 시점에 진행 중인 회화 그림 작업 없음.

## 2026-11-25 성조연습 (중국어앱 b46bba1 → 태국어판, 사용자 지시·중국어앱 전달, 기준 `~/talkverse/TONE_DRILL_PORT.md`)
- 메뉴: 배우기 「기초」 줄 「성조연습」(`lib/screens/tone_drill_screen.dart`). 성조 조합 5×5 = 25칸, 칸마다 2음절 낱말 12 = 묶음 3(낱말 4 + 문장 1). 낱말 2→3→4 → 문장, 진도 = 연습한 날 5일.
- 낱말 판정 = 문서 3절 1번 길: 성조 이름을 판정하지 않고 **목표 모양(`thaiIdeal`, 대표 곡선)과의 닮음만 참고 점수**로. 음절은 모듈 `splitSyllables` 로 나눔. 모듈(`packages/talkverse_pitch`, uk 원본 1ba2b2c 복사)은 고치지 않음.
- 자료 `assets/data/tone_drill.json` = `~/venvs/th/bin/python tools/build_tone_drill.py`(낱말: 단어장 → 기초 낱말, 성조 = 성조 DB의 소리 나는 성조 / 문장: M6 에 wav 있는 편에서 조각 하나·받아쓰기 0.90↑·서버 목록에 있는 줄 75개). 눈으로 보고 뺀 낱말 `tools/tone_drill_skip.json`.
- **성조 DB(th_tones.json)에서 본 오류**(자료에서만 피함, DB 는 안 고침): ก็ 를 평성으로 계산(실제 하성), เลิก 같은 เ-ิ 긴 모음 막힌 음절을 고성으로(실제 하성), ภูมิ 를 고성으로, ผลไม้·เอกสาร·กรุณา·สวัสดี 처럼 숨은 음절이 있는 낱말을 2음절로 셈, เหรอ 를 2음절로 나눔.
- 못 한 것: 실제 목소리로 기기 확인(점수가 사람 목소리에 맞는지 모름), 목표 곡선은 대표 모양이지 원어민 본보기가 아님, iOS 빌드(통합 앱에서 나감 — `record` 플러그인 추가됨).
- 저장 키 `th_pitch_coach_days_v1`·`th_pitch_coach_hz_v1`(Prefs), 자료 읽기는 `assetPath`.
- 2026-11-25 낮 사용자 지시(uk 전달): 교차 검수 창(9226·9227)은 **베트남어 세션 전용** — 이 세션은 쓰지도 끄지도 않는다(uk 12-02 「크롬은 세션마다 자기 것만」: 자기 포트·자기 프로필만, 쿠키 복사 금지, 터널은 내가 연 pid 만 끔). 지금 그 검수를 기다리는 일 없음(밀린 편 0).
- 2026-11-25 낮 사용자 지시(uk 전달): 첫 출시 언어가 베트남어로 바뀜(통합 앱). **단어 작업(목록 새로 쓰기·늘리기, 단어 그림 요청)은 베트남어 말고 멈춤** — 풀리면 uk 가 알림. 이 세션은 지시 시점에 진행 중인 단어 작업 없음(성조연습 자료는 기존 단어장에서 고르기만 했고 단어를 새로 쓰지 않음).

## 2026-11-25 「데이팅앱」 → 「언어교류앱」 (사용자 지시, uk 전달)
- 원고 rev 12: r0_love_c6 where · r1_love_c1 scene · r1_love_c9 scene·where. 앱 묶음 L2 d1 제목 「소개팅 앱 첫 대화」 → 「언어교류앱 첫 대화」(서버 원고 대상이 아니라 **다음 빌드에 나감**). 다시 만들 때 되돌아오지 않게 `data/plans/R_next.json`·`R_regrok.json` 도 같이.
- 대사(태국어)에 데이팅앱을 직접 가리키는 줄 0. `data/review/` 의 옛 작업 기록에는 옛 말이 남아 있음(앱에 안 나감).

## 2026-11-26 Grok 중지 (사용자 지시, uk 전달 「모든세션전달 그록 작업 중지」)
- 그림·회화 등 Grok 작업을 새로 보내지 않는다. 다시 시작은 **사용자가 말할 때만**. 위의 옛 Grok 실행 순서는 그때까지 쓰지 않음.
- 확인(11-26): PC 9259 크롬 0·예약 작업 Ready(자동 실행 없음)·터널 0·M6 에 도는 Grok 프로세스와 예약 0.

## 2026-11-28 세션 닫음 (uk 전달 사용자 지시 — 베트남어·일본어 외 언어 세션 닫기)
다시 열면 `~/talkverse/CHANGES.md` 를 먼저 읽는다. 아래 지시는 거기서 풀렸다고 할 때까지 그대로: 음성 중지 · Grok 중지(사용자가 말할 때만) · Gemini 교차 검수 창 금지 · 단어 작업 중지 · 회화 그림은 공개 65편만.
- **돌던 작업**: 없음. 음성·그림·빌드 백그라운드 0, `~/tts_work/th/PAUSE` 없음(실행기 자체가 안 돎), M6 build/ 없음.
- **커밋 안 한 변경**: 이 세션이 만든 것은 없음. 남은 ` M` 은 줄 끝(CRLF)만 바뀐 파일(android·ios·analysis_options·th_tones·th_emoji_map·drafts/script_engine·tools/vocab_pipeline 등 — 커밋 금지). `??` 는 옛 Grok 작업 기록·프롬프트(`data/review/*_prompt.md`·`*_write_old.md`·`.body.txt`·`.att`), `RELAY_from_ja*.md`, `.wrangler/` — 앱에 안 나감, 지울 후보.
- **다음 할 일**
  1. 음성(uk/CHANGES 의 다시 시작 신호 뒤, 시간창 없음): 0.85 미만 72조각(40편) + 지문 뺀 6조각(`data/tts/redo_th_20261125.json`) 재생성 → qa → `pack.py <W> <ep> --upload --min-sim 0.85`. `~/tts_work/th/regen.py` 는 **고친 뒤** 재사용: 파일 이름 t7 부터(PC 에 t4~t6 있음, 생성기는 있는 파일을 건너뜀), 같은 성별 다른 화자, 대상 목록 교체. `run_all.py` 의 pack 에 `--min-sim` 을 넣을지 정할 것.
  2. 언어교류앱 L2 첫 회화 제목은 다음 빌드에서 나감.
- **사용자에게 물을 것**
  1. 성조연습(Zealot 빌드 93) 실제 목소리 기기 확인 결과.
  2. 성조 DB(th_tones.json) 오류(위 목록: ก็·เลิก·ภูมิ·숨은 음절·เหรอ)를 고칠지.
  3. r2_study_b1 6턴 한국어 뜻(태국어는 지문 빼고 고침), 「매칭됐어요」·「두 번째 데이트」·「L2 연애 챗」 표현 유지 여부(12세 심사).
- **지울 후보**: `~/tts_work/th/bak_20261124_t3`(188MB, t3 재채점 전 백업), PC `D:\tts_test\job\out\th_old_20261119`.

## 2026-11-29 공지 반영 (uk NOTICES 11-29)
- **임시 파일 정리**: android/.gradle·ios/Pods·.wrangler·packages/talkverse_pitch/.dart_tool·__pycache__·`~/tts_work/th` 의 옛 Grok 기록 4개(grok_write.log·*_ack.md.body.txt·rules_fix.md) 삭제 → 약 15MB. build/·.dart_tool 은 이미 없었음. 남긴 지울 후보: `~/tts_work/th/bak_20261124_t3`(188MB), `data/review` 옛 프롬프트(미추적).
- **음성 재생성 닫힘**(사용자): 미달 조각은 지금 가장 나은 판을 쓴다 → 위 「다음 할 일 1」(72조각+6조각 재생성)은 **하지 않음**. 단, 지문을 뺀 6조각(`redo_th_20261125.json`)은 대사가 바뀐 줄이라 옛 음성과 글이 다름 — 다시 열면 uk 에 처리 방법 확인.
- **다시 열면 먼저**: `~/talkverse/VI_STANDARD.md`(L 표기·언어감각 무료 S5·열람 기록·결제 문구) 확인·반영, 화면 글자 R→L(절벽 R1~R5 → L0~L4, 회화 R0~R5 → L0~L5, 내부 키는 그대로). 태국어 출시는 중국어(2027-02-05) 다음.

## 2026-12-01 단계 이름 L0A·L0B·L1~L3 (사용자 지시, uk 전달) · VI_STANDARD 반영
- **한 것(화면 글자만)**: 절벽 R1~R5 → L0A·L0B·L1·L2·L3(`kCliffNames`, `CliffService.labelOf`) · 회화 R1~R4 → L1~L4(`DialogueService.levelLabel`) · 언어감각 L1~L10 → S1~S10(`SenseCourse.label`) · 무료 언어감각 S5(묶음 커리큘럼 rev 4, stages·prep 은 서버 rev 3 과 같음) · 결제 화면 문구. 내부 키·경로·id 그대로. 시험 `test/level_label_test.dart`.
- **왕초보 회화(R0)**: 새 규칙은 「L0A·L0B 에는 회화 없음」인데 태국어는 R0 회화가 있다 → 번호 없이 「왕초보」로 표시. 편을 옮기지 않음(사용자 확정 전). uk 에 물음.
- 옛 스토리 「L1 스토리·L2 연애 챗·L3 여행 회화」는 다른 체계라 그대로 둠 — 새 L1~L3 와 글자가 겹침(uk 에 알림).
- **(12/02 밤 끝냄 — 맨 아래 항목)** VI_STANDARD §4 열람 기록(모듈·`tool/usage_catalog.json`·「내 정보」 열람률·결제 문구 한 줄 — 기록 없이 문구만 넣지 않음) · §1 회화와 구간 어긋남 재기. §5 음성 재생성 닫힘, §6 AI 회화 작성은 숨김이라 해당 없음.

## 2026-12-01 절벽구간 분석 아티팩트 (사용자 지시 — 분석만, 앱 구간·단원·기록 키는 안 바꿈)
- 아티팩트 https://claude.ai/artifact/HgGwdhrTvUdkKmchrZnwbx (비공개 — 사용자가 공유해야 남이 봄). **끝 순위 82·106·419·661·1,139·1,423**(L0A·L0B·L1·L2A·L2B·L3 — 사용자 「L2를 두개로 나누고 1423으로 끝내자 나머지 단어는 지우지는 말고」「그래 이게 맞지」), 전체 누적 54.9/59.9/81.9/87.3/92.8/94.6%. 그 외 1,424~5,428위(4,005개)는 목록에 남김. L2A·L2B 이름은 내가 붙인 것(사용자 확정 아님). 지금 앱은 109·149·295·642·2,000.
- 사용자 결정(12-01, 이 창): 「L3까지만 작성」(L4 안 만듦, 그 뒤 = 그 외) · 「풀어서 세는 쪽」(붙은 말 วันนี้=วัน+นี้ 를 조각 낱말로 셈). 붙은 말 4,134개(대사의 10%)를 풀어 고유 낱말 9,272 → 5,428. 풀면 안 되는 말 81개는 `KEEP_WHOLE`(흔한 것 400개만 눈으로 봄). 사전 밖 조각 604·이름 56·기호 4(2.7%)는 뺌.
- 버린 값: 109·149·762·2,307·2,953·3,966(안 거른 표) → 104·142·697·2,104·2,701·3,647(거른 표, 붙은 말 따로).
- 회화 250편(2,459줄, 같은 방법으로 풀어서 잼): 구간 낱말을 담은 비율 L0A 98·L0B 96·L1 88·L2A 72·L2B 51·L3 39%. 그 구간까지 알 때 통째로 읽히는 줄 2.0/3.0/21.4/34.9/52.5/60.6%.
- 다시 만들기: `~/venvs/th/bin/python tools/cliff_analysis.py corpus/analysis_th_tiers.csv <out.json>` → `tools/cliff_analysis.html` 과 함께 `cliff_th.json` 이름으로 게시.

## 2026-12-02 진행률 아티팩트 (uk 공지 12-02 「레벨의 뜻과 회화 다시 쓰기」 — 분류·집계만, 회화 파일·앱은 안 바꿈)
- 만들기: `~/venvs/th/bin/python tools/progress_th.py corpus/analysis_th_tiers.csv <out.html>` → `cliff_th.json`(cliff_analysis.py 가 만든 것)과 함께 올림. **한 페이지 「태국어 절벽구간과 진행률」 https://claude.ai/artifact/SLuKV9fioCb3oq59kPRPti** (uk 공지 12-02 「언어마다 한 개」 — 절벽구간 페이지 `tools/cliff_analysis.html` 의 표·그래프·목록을 뒤에 붙임). 옛 절벽구간 주소(HgGwdhrT…)에는 옮김 안내 한 줄만 더함.
- 옛 회화 250편 분류(남길 기준 = 그 레벨까지 낱말 90%↑ · 레벨 밖 4종 이하 · 구간 낱말 L2 3종·L3 4종↑, 형식은 안 봄): L1 11 · L2 90 · L3 2 · L4 147(여행 16 · 생활 24 · 연애 41 · 친구·문화 38 · 일·공부 28).
- 낱말(학습 / 그 레벨까지 만나는 낱말 / 목표 95%): L0 103 / 0 / 98(「자주 쓰는 문장」이 태국어에 아직 없음) · L1 311 / 79 / 295 · L2 719 / 248 / 683 · L3 283 / 36 / 269.
- 기다리는 것: 새 회화 Grok 쓰기(정지 중), 앱 화면 바꾸기(uk 공지 뒤). 새로 필요한 것: L0 「자주 쓰는 문장」, L1 채팅 회화, L3 장면 회화.
- 12-02 사용자 「회화별 절벽구간 낱말 커버율은 삭제」: 합친 페이지에서 편별 커버율을 뺌. 편 분류 자료는 `data/review/cliff_classify_th.csv`(250편: 레벨·주제·구간별 %)에 남김.

## 2026-12-02 L0 「자주 쓰는 문장」 초안 (uk 전달 사용자 지시 「L0를 지금 바로 생성」)
- `data/review/l0/th_l0_draft.json` = `~/venvs/th/bin/python tools/build_l0_th.py corpus/analysis_th_tiers.csv`(문장 원본은 그 도구 안 SRC). **204문장(20문장 묶음 11개, 마지막 4문장), Claude 초안 — 검수 전.** L0 학습 낱말 100/103(97%) — 빠진 것: ค่ะ·คะ(여자판에서 채워짐), ตัว.
- 남자판 한 벌(ครับ·ผม). 독음은 rd_th 자동(눈으로 다 보지 않음). **앱에는 안 넣음.** 남은 것: Gemini·Grok 검수, 여자판 만들기, 음성, 앱 반영 — 사용자가 풀 때까지 대기.

## 2026-12-02 구간 이름 확정 (사용자, 이 창 「L2A=> L2 L2B=>L3 L3=>L4」) — 위 L2A·L2B·L3 표기는 옛 이름
- **L0 1~106(L0A ~82 · L0B ~106) · L1 ~419 · L2 ~661 · L3 ~1,139 · L4 ~1,423 · 그 뒤 학습범위 밖.** 분석·진행률 페이지와 도구만 바꿈(앱 구간은 uk 공지 뒤).
- 새 이름으로 다시 나눈 옛 회화 250편: L1 11 · L2 13 · L3 25 · L4 201(여행 18 · 생활 33 · 연애 54 · 친구·문화 57 · 일·공부 39). 낱말(학습 / 그 레벨까지 만나는 낱말): L0 103/100 · L1 311/85 · L2 242/48 · L3 477/86 · L4 283(목표 없음).

## 2026-12-02 L0 「자주 쓰는 문장」 앱에 넣음 (사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」·이 창 「진행」)
- 화면 `lib/screens/l0_course_screen.dart`(메뉴 기초 맨 위 「L0 자주 쓰는 문장」, 무료): 하루 20문장 11일(마지막 4문장) · 2일차부터 앞 날 문장 복습 먼저(뜻 → 떠올리기 → 알아요/아직) · 달성률·칭찬. 저장 키 `th_l0_known_v1`·`th_l0_days_v1`·`th_l0_reviewed_v1`.
- 자료 `assets/data/sentences/th_l0_sentences.json` = `tools/build_l0_th.py`(문장 원본·독음 고침 `RD_FIX`·여자판 규칙). 204문장, 여자판이 다른 문장 40개. L0 낱말 102/103(빠진 것 ตัว). **검수 안 받음** — Claude 가 한 번 훑은 판.
- 음성: 아직 없음 → 기기 TTS. 목록 `data/tts/l0_th.json`(편 id `l0`, 턴 = 문장 번호 1~204, m·f) — 앱은 `DialogueAudio.play('l0', n)` 이라 서버 음성 목록에 그 자리로 올라오면 저절로 나옴. 사용자: 「베트남어 끝나고 태국어가 그 다음」(MOSS 순서).
- 안 한 것: 화면 열람 기록·usage_catalog(모듈을 아직 안 옮김), 영·일·중 화면 글자(한국어로 나옴), 그림(사용자가 말할 때), 2일차 소개 영상 자리, 기기 확인.
- 12-02 사용자(이 창) 「지금 남아있는 회화를 L1 L2 L3 L4에 분배하고 작성해야할 회화(예정)수를 아티팩트에」 + uk 「vi 와 같은 형식」: 진행률 페이지 ②에 회화 편 수(지금)·(예정) 칸. 지금 L1 11 · L2 13 · L3 25 · L4 201 / 새로 쓸 L1 40 · L2 30 · L3 40(110편, 아직 0) / 예정 L1 51 · L2 43 · L3 65 · L4 201 = 360편. 구획은 vi 본보기(`~/talkverse/_shared/cliff_progress_sample_vi.html`)와 같게: ①레벨 뜻·회화 목표 ②낱말 목표 ③구간 표·구간별 특징·끊는 법 ④그래프 3(가로 3,000 낱말) ⑤낱말 목록. 구간별 특징 글은 `tools/progress_th.py` 의 FEAT(Claude 가 씀).
- 12-02 사용자(이 창) 「옛과 새거를 합쳐서 100개정도가 되었으면 좋겠어」: L1~L3 합계 100편(L1 30 · L2 30 · L3 40) → 새로 쓸 편 수 = 합계 − 남긴 옛 회화 = L1 19 · L2 17 · L3 15(51편). 앞의 「새 40·30·40」은 버림. `tools/progress_th.py` TOTAL.

## 2026-12-02 성조표기 (사용자, 이 창 「성조연습에는 성조표시」「모든 회화에도 성조표기를 하고 끌 수 있게」「마케팅에도 들어갈거야」「성조연습은 새 L0 L1 단어로 채운 후 확인」)
- 앱: 독음 기본값을 「한글 + 성조 기호」로 한 번 켜 줌(`th_reading_tone_default_v1`, 그 뒤로는 고른 대로) — 끄기는 화면 오른쪽 위 독음 단추(한글 → 한글+성조 → 로마자 → 숨김). 성조연습은 설정과 상관없이 성조 붙은 독음(`KoReadingText(forceTone)`). L0 문장 화면에도 독음 단추.
- 성조 자료 `assets/data/vocab/th_tones.json` = `~/venvs/th/bin/python tools/tone_pipeline/build_tones.py [--fetch]`(venv 에 python-crfsuite 추가). 바뀐 점: ① 낱말 단위로 쪼갠 뒤 발음 모델(w2p)로 숨은 모음 낱말(ตลาด = 따ˋ 랏ˋ)을 읽음 — 모델이 틀리는 경우를 여러 조건으로 거름 ② 소리 나는 성조로(ก็ 하성 · ไหม 고성 · เขา·ฉัน 고성) ③ เ-ิ 긴 모음(เลิก 하성) ④ 회화·L0 문장·서버 음성 본문을 넣음(--fetch 는 음성 목록을 받아 `audio_texts.json` 갱신).
- **검증 방식**: 회화·음성·L0 줄은 계산한 독음이 이미 있는 독음과 같을 때만 넣는다(다르면 성조 없이 옛 독음이 나옴). 성조가 붙는 비율: 회화 2,460줄 중 약 89% · L0 201/204 · 음성 본문 약 81%. 낱말·옛 자료 4,040개 중 600여 개 독음이 바뀜(대부분 숨은 모음 고침) — **전부 눈으로 보지 않음, 기계 계산이라 틀린 성조가 남아 있을 수 있음.**
- 성조연습 자료: `tools/build_tone_drill.py --words <빈도표>` → `tools/tone_pipeline/l0l1_words.json`(L0·L1 낱말과 그 낱말끼리 붙은 말 867개) → build_tones → build_tone_drill. 25칸 모두 L0·L1 붙은 말이 앞에 옴(วันนี้·แบบนี้·ที่ไหน…).
- 12-02 사용자 「성조 코딩을 더 단순화 해서 … 가장 빠른 성조판단방법을 아티팩트로」: 페이지 원본 `tools/tone_pipeline/tone_fast.html`(표 한 장 = 부호 × 저자음/중·고자음, 회화 20,071음절에서 센 몫 순서 열 줄). 숫자는 성조 자료가 붙은 회화 2,185줄 기준.
- 12-02 사용자 「성조만들어」(성조 없던 회화 11%): 이미 있는 독음에 맞는 낱말 읽기를 찾아 맞추고(`fit`), 그래도 글자까지 안 맞는 426줄은 계산한 읽기를 그대로 넣음 → 회화 2,459/2,460줄 · L0 204/204 · 음성 본문 3,303/3,303 에 성조. 안 맞는 줄 목록 `tools/tone_pipeline/tone_loose.json`(닮은 정도 0.9↑ 303 · 0.8~0.9 105 · 0.8↓ 18 — 낮은 것은 대개 옛 독음이 틀린 쪽: ขาด 「카 더」). 그 줄들은 화면 독음이 옛 것과 조금 다르게 나옴(성조 켰을 때). 검수 안 받음.
- 12-02 사용자 「리뷰페이지 아티팩트로」: 「태국어 성조 리뷰」 https://claude.ai/artifact/C13T3bJ9ZJ1ZRYNgSeFJcu (slug 591608d7-7ef6-4718-8229-e579ac3da4e6, 새 계정 소유·비공개). 탭 = L0 문장 204 · 독음이 달라진 줄 426 · 성조연습 낱말 300 · 회화 전체 2,460. 메모는 아티팩트 db `notes/<줄 id>`(text·th·rd·sec·at) — 읽기는 db_list/db_query. 자료 `python3 tools/tone_pipeline/review_data.py <out>/review_th.json`, 페이지 `tools/tone_pipeline/review.html`(index.html 로 올림). 메모 없는 줄 = 이상 없음. 성조표기 전체 빌드 = Zealot 98(https://apps.talkverse.uk/ys3pY/845).

## 2026-12-02 새 회화 Grok 쓰기 (사용자, 이 창 「새 회화 51편 쓰기는 Grok 풀렸어」)
- 11묶음 51편(L1 19 · L2 17 · L3 15): `tools/newconv_th.py plan <빈도표>` → `data/review/newconv/<묶음>_prompt.md`·`_words.json`(넣을 낱말 = 그 레벨에서 아직 못 만난 낱말, 자주 나오는 순) → `tools/grok/batch_newconv.sh <묶음...>`(있는 답은 건너뜀, 한도·실패면 멈춤) → `newconv_th.py parse <빈도표> <묶음>` 이 편마다 줄 수·화자 순서·레벨 낱말 비율·넣은 낱말을 잼.
- Grok = PC 9259(로그인 확인 12-02, 쿠키 복사 안 함), 터널 pid 는 scratchpad `tunnel_9259.pid` — **끝나면 그 pid 만 끄고 PC 크롬도 끈다.** gk.py: Grok 화면이 바뀌어 답 상자 선택자가 안 맞음 → 요청 마지막 줄 뒤 글을 답으로 읽게 고침.
- 시험 1묶음(l1_rand_grok_try1.md): 5편 × 8줄, 넣은 낱말 26/30, L1 낱말 비율 74~87%(남길 기준 90%에 못 미침), A 가 ฉัน·ยู 를 씀 → 프롬프트에 「A 는 ผม·ครับ」「어울리지 않는 낱말은 빼도 됨·이 밖의 어려운 낱말은 적게」를 넣고 다시 보냄.
- **남은 것**: 답 읽고 거르기(앞뒤 안 맞는 편) → 리뷰 아티팩트(10편씩, 안 본 편만) → 사용자 리뷰 뒤에 앱 편 파일·여자판·음성·그림. Gemini 검수는 th 에 창이 없음(9226 은 vi 전용).
- 12-02 사용자 「레벨별 낱말폭을 벗어나는건 괜찮아 자연스러움이 더 중요해」: 프롬프트를 「자연스러운 말이 가장 중요, 낱말은 자연스러울 때만」으로 바꿈. 낱말 비율은 재기만 하고 거르는 기준 아님(진행률 표의 「남길 기준 90%」는 옛 회화 분류에만 썼음).
- 12-02 사용자 「랜덤 챗방-> 언어교류앱으로 수정」: 묶음 l1_rand 의 상황을 「언어교류앱에서 처음 만난 사이」로(받은 답에는 랜덤 챗방이라는 말이 없어 그대로 씀, 파일 이름 l1_rand 는 유지). 앱·자료에 「랜덤 챗」 표기 없음.
- 12-02 Grok 쓰기 끝: 11묶음 **51편 전부 받음**(L1 19 · L2 17 · L3 15, 한도 안 걸림). 답 `data/review/newconv/<묶음>_grok.md`, 잰 값 `parsed_<묶음>.json`. **Grok 크롬(PC 9259)과 터널 끔.** 앞 3묶음(l1_rand·l1_sns·l1_text)은 옛 문구(낱말 넣기 위주)로 받아 말투가 섞임(ครับ + ยู·เว้ย·ว่ะ) — 다시 받을지는 사용자 리뷰 뒤.
- 리뷰 아티팩트 「태국어 새 회화 리뷰」 https://claude.ai/artifact/AHfZs37G3MUJJje5KjeUTX (slug 4b35ea6f-efc0-466d-8775-d68d03c7d7f6): 10편씩 안 본 편만 — `python3 tools/newconv_review.py <out>/review_th.json` 이 다음 10편을 내고 `data/review/newconv/shown.json` 에 올린 편을 적음(지금 l1_rand 1~5 · l1_sns 1~5). 페이지 `tools/newconv_review.html`(index.html 로). 메모 = 아티팩트 db `notes/nc-<편>-<줄>`(0 = 편 전체).
- 다음: 사용자 메모 읽기(db_list) → 고치거나 빼기 → 다음 10편 → 리뷰 끝난 편을 앱 편 파일로(편 id·독음·여자판·성조) → 음성 → 그림은 리뷰 뒤.

## 2026-12-02 회화 쓰는 법 바뀜 (사용자, 이 창 「초안은 그록이 하고 그걸 고치는건 니가 해」·「uk에도 알려서 전 언어가 알게 해」)
- **Grok 초안 → Claude 가 고침.** 고친 판 `data/review/newconv/edit/<묶음>.md`(있으면 parse·리뷰가 그것을 씀), 초안 원문 `_grok.md`. 지금 고친 것: l1_rand·l1_sns 10편(말투를 「A = ผม·ครับ, B = 친근한 평어」로, 앞뒤 안 맞는 줄·반전 정리, 한국어 뜻 말투 통일). **남은 41편도 12/02 저녁 고쳐 씀(51/51, 전 묶음 `edit/` 있음, parse 통과: L1 8줄·L2 12줄·L3 14줄).** 초안은 반전이 약하거나 앞뒤가 안 맞는 편이 많아 장면은 살리고 대사·반전을 거의 새로 썼다. 리뷰 아티팩트는 첫 10편 그대로(12/02 18:20 기준 판정·메모 0건) — 사용자가 본 뒤 `newconv_review.py` 로 다음 10편. uk 에 전 언어 공지 요청함.
- 리뷰 페이지(4b35ea6f…)에 고친 10편으로 다시 올림.
- **진행률 페이지 새 주소 https://claude.ai/artifact/4sPjbkGGCYUoriHMHgFKV6** (slug 1f549d76-b9b9-4bf0-a4c7-08e18b5ce085) — 세션 계정이 바뀌어 옛 주소(SLuKV9…, lab 계정)는 이 세션에서 못 고침. 「리뷰 진행률」 표(새로 쓸 편·초안 받음·고쳐 씀·리뷰에 올림·리뷰 끝·앱에 넣음)와 리뷰 페이지 링크 추가. 리뷰 끝난 편은 `data/review/newconv/reviewed.json`(편 id 목록)에 적으면 표에 반영. 올릴 때: th_progress.html 을 `<!DOCTYPE html>…<head>…</head><body>` 로 감싸 index.html + cliff_th.json.

## 2026-12-02 저녁 uk 공지 2건 반영
- **학습자 이름 Alex(남)·Stella(여), 나라 언급 없음**(사용자 전 언어 확정): 앱 이름 보기 글 「예: 민준, Mina」 → 「예: Alex, Stella」(dialog + 사전 3곳) · 새 회화 프롬프트(`newconv_th.py`: 「외국인 남자 알렉스」, 나라·모국어를 대사에 넣지 말 것) · 고친 10편에서 한국·김 선생님 뺌. **L0 문장·`data/tts/l0_th.json` 은 이름·나라 언급이 없어 해당 없음.** 옛 회화 대사는 그대로(공지대로). 고친 41편에서도 나라 언급을 뺌(확인함).
- 진행률 구역 이름 「새 회화 리뷰 진행」, L0 한 줄 추가. 리뷰 페이지: 편마다 판정 단추(통과·고침·뺌) — db `verdicts/nc-<편>-0` {v: ok|fix|drop}, 메모는 `notes/…`.

## 2026-12-02 밤 L0 음성 (uk 「태국어 L0 지금 시작」)
- `tools/tts/l0_ep.py` → `data/tts/sense_ep/l0.json` + `data/tts/plan/l0.json`(편 id `l0`, 턴 = 문장 번호, 전부 학습자 말: m = am · f = af, 감정 neutral, 408조각).
- 실행: `cd tools/tts && TTS_ONLY=l0 TTS_QA_TIMEOUT=10800 ~/venvs/th/bin/python run_all.py ~/tts_work/th 1`(로그 `~/tts_work/th/run_l0.log`). run_all 의 `--night` 멈춤은 뺌(시간창 폐지), 받아쓰기 제한 시간은 `TTS_QA_TIMEOUT`.
- 끝나면 uk 에 「GPU 끝」+ 건수. 짐프리·문법이 「비워 주세요」 하면 `touch ~/tts_work/th/PAUSE`(편이 하나라 묶음 경계가 없음 — 급하면 PC 작업 끝난 뒤 멈춤).

## 2026-12-02 밤 화면 열람 기록 (VI_STANDARD §4)
- `lib/usage_log.dart`(공용 모듈 v2 그대로 복사) + `lib/services/usage.dart`(시작 때 `Usage.init()`, 뒤로 갈 때 flush, 열람률 요약). 기록 지점: 회화 편 화면(편 id) · 언어감각 회차(`sense/<회 id>`) · 문법 과(`grammar/<과 id>`, 어조사 과 `grammar/sfp`) · L0 하루(`l0/day<n>`, 1부터).
- 「내 정보」(계정 화면) 이용권 카드 아래 열람률 카드(로그인했고 서버가 답할 때만), 기준 %는 서버 `rule.none_from`. 결제 화면에 「환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.」 한 줄. 영·일·중 사전에 5줄.
- 화면 목록 `python3 tools/usage_catalog_th.py <빌드>` → `tool/usage_catalog.json`(297화면: 무료 146 · 유료 151 — 회화 250, 언어감각 20, 문법 16, L0 11). 잠금 기준 = `Entitlement`(회화 R0·R1 무료, 언어감각 앞 5급, 문법 앞 2과). 올리기는 uk.
- 안 넣은 것: 스토리(연애 챗·여행 회화 `EpisodeScreen`)·내 코스 스크립트·단어 화면 — 잠금이 없는 화면이라 목록에 없음. 기기에서 기록이 서버에 쌓이는지는 아직 확인 안 함.

- 참고(12/02 문법 세션 전달): 음성학·조음 자료 `~/talkverse/grammar-anim/phon/`(안내 `phon/data/README.md`) — 22개 언어 음소 목록(검수 전), 성조·후두 노트, 입 단면 조음도 SVG(앱에는 CC0 세트 `src/commons/sagittal_cc0/` 우선). 읽기만, 쓸 것은 복사. 태국어 항목은 쓰기 전에 검수.

- **12/03 03:56 L0 음성 끝**: 408줄(204문장 × m·f) R2·D1 업로드, 서버 목록 `audio/th/l0/` 408건 확인. 받아쓰기 통과 372 · 미달 36(재생성 두 번 뒤 가장 나은 판으로 넣음 — 목록 `data/tts/l0_below_20261203.json`, 대부분 한두 낱말 문장). 사람 귀로 들어 보지는 않음 — 기기에서 1·18·28·35·106·110번부터 들어 볼 것. uk 에 「GPU 끝」 보냄.

- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**(12-02 확정, 12-03 uk 전달). 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. 태국어에 걸리는 점: 태국이 출시국에 들어 있음(태국 거주 외국인·교민이 태국 스토어에서 받게 됨) — 스토어 설명문·등록 문서의 나라는 이 목록대로, 학습자 나라를 대사에 넣지 않는 규칙(Alex·Stella)과 맞음. 화면 글자는 영·일·중까지 있고 콘텐츠 뜻은 아직 한국어뿐이라 한국 밖 출시 전에 뜻 번역이 필요.

## 2026-12-03 새 회화 프롬프트를 섀도잉 기준으로 다시 씀 (사용자 지시, 전자책 세션 전달)
- 옛 묶음 프롬프트(`<묶음>_prompt.md` 11개)를 지우고 편마다 하나씩 새로 씀: `python3 tools/shadow_prompt_th.py` → `data/review/newconv/prompts/<편 id>.md` 51편(L1 19 · L2 17 · L3 15, 편 id·상황은 12/02 자리 그대로).
- 기준 = 섀도잉 훈련 구성(듣기 → 읽기 → 보고 따라 말하기 → 안 보고 따라 말하기 → 녹음). 그래서 채팅 글이 아니라 **말로 하는 대화**, 두 사람이 이름을 부름, 한 줄 한 호흡(L1 12 · L2 18 · L3 22음절 안팎), 길이 L1 8~10 · L2 12~14 · L3 14~16줄, 핵심 표현(입말 덩어리) L1 3 · L2 4 · L3 5개를 굵게 + 뜻·쓰는 때. 참고 자료는 저장소 밖(`~/private_refs/shadowing/`) — 책 이름·본문은 저장소에 적지 않는다.
- `newconv_th.py plan` 은 이제 낱말 묶음만 냄. parse 는 굵게 표시를 본문에서 지우고 줄마다 `key` 로 모음(「핵심 표현」 설명 줄은 아직 안 읽음).
- **아직 안 한 것(사용자 확인 필요)**: 새 프롬프트로 Grok 에 다시 받을지 — 다시 받으면 12/02 에 고쳐 쓴 51편(`edit/`)과 리뷰 첫 10편을 대신하게 됨. 지금은 51편 고친 판을 그대로 둠. 받는 도구 `tools/grok/batch_newconv.sh` 는 묶음 단위라 편 단위로 고쳐야 함. 앱의 섀도잉 5단계 화면도 아직 없음.

## 2026-12-03 새 회화 — Claude 밑글 → GB10 젬마 바꿔 말하기 → Claude 검토 → 저장 (사용자 th 창·uk 공지)
- 사용자: 「새 프롬프터로 클로드로 만들고 GB10의 젬마모델을 이용해 페러프레이징 후 니검토후 저장 단 문장은 젬마모델에서 나온걸 쓸걸(조금 수정 괜찮아)」. 저장만 — 앱·서버·리뷰 페이지·음성에는 아직 안 넣음.
- 밑글 = 12/02 에 고쳐 쓴 51편(`data/review/newconv/edit/`). 요청 `python3 tools/para/gemma_para.py`(한 번에 한 편, 받은 편은 건너뜀, 답 `data/review/shadow/raw/<편>.json`) · 검토 `tools/para/review_para.py show|save`(판정 `data/review/shadow/verdict.json`, 결과 `data/review/shadow/<편>.json` — 줄마다 th·src·from(gemma / gemma+claude / src)·alt).
- 기계 거름: 다른 글자·원문과 같음·서로 겹침·ครับ 유무·없던 말끝(ค่ะ·จ้ะ)·숫자·길이. 기본 고름 = 구간 낱말이 많이 남은 변형. 떨어진 변형도 고쳐서 살림(uk 12-03 B).
- **진행: 11/51편 받고 검토·저장**(l1_rand 1~5 · l1_sns 1~5 · l1_text-1 — 88줄 전부 젬마 문장, 그대로 83 · 고침 5). **젬마 차례 대기 중**(순서 베트남어 → 소수언어 → 태국어 …) — uk 「젬마 시작」 받으면 `gemma_para.py` 다시 실행(남은 40편), 끝나면 uk 에 「젬마 끝」. 주의: 멈출 때는 파이썬 프로세스를 직접(cwd 가 th 인 것만) — 다른 세션도 비슷한 이름의 실행기를 돌림.
- 끝나면: 구간별 커버률(구간 낱말 중 회화에 나온 수)을 재서 진행률 아티팩트에 표와 편 수를 넣고 uk 에 한 줄.

## 2026-12-03 베트남어 일주일 체크리스트 대조 (`~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`, 사용자 지시 vi 창)
**1장 서버로 스스로 바뀌는 것** — 있음: 1-1 회화 원고(ScriptSync) · 1-2 언어감각(급 수를 코드에 안 박음) · 1-3 문법(lessons·sfp) · 1-6 커리큘럼 · 1-7 음성 목록 · 1-9 그림 목록 · 1-10 환불 기준. **12/03 넣음**: 1-3 L0 문장(`script_publish.py` 대상 + L0 화면이 서버 원고 먼저 읽음 — 아직 `--publish` 는 안 함, 다음에 올릴 때 「새로 1」로 올라가고 기준표 커밋). 없음: 1-4 OPI 자료(메뉴 자체가 없음) · 1-5 회화 주제 묶음 표(`DialogueService.islands` 가 코드에 박혀 있음) · 1-8 영상 주소 지문(지금 영상 주소가 전부 빈 값) · 1-3 절벽 단어·기능어(서버 대상 아님) · 1-9 `scene_temp` 표시.
**2장 화면** — 있음: 2-10 결제 문구 · 2-11 열람 기록. 다름(사용자 결정 필요): 2-2 구간 이름(th 는 L0A·L0B·L1·L2·L3 표시, vi 는 L0A·L0B 구분을 없앰) · 2-9 무료 범위(th = 회화 R0·R1 전부 무료, vi = L0 전부·L1 절반·L2~L4 다섯 편씩). 없음: 2-1 홈 정규과정 차례 확인 안 함 · 2-3 L0 과정의 새 단어·문법 한 장·플래시카드·말하기·지도 핀(th 는 하루 묶음 + 복습만) · 2-4 회화 앞 새 단어 · 2-5 문법 한 장 · 2-6 누적 단어 버튼 · 2-7 말하기 건너뛰기 · 2-8 달성률 배지(진도 화면에 연속 학습만 있음) · 2-12 OPI · 2-13 부록 · 2-14 글자 띠·조음도.
**3장 내용** — 함: 3-1 Alex·Stella(새 회화·보기 글. 옛 250편 대사는 아직 안 훑음) · 3-2 언어교류앱 · 3-4 낱말 단위 구간 · 3-5 회화 배치(분류만, 앱 폴더는 그대로) · 3-8 젬마 방식(진행 중) · 3-10 남·여판. 안 함: 3-3 옛 회화 12세 훑기 · 3-6 낱말 칩 · 3-7 뜻풀이 말투 변환 읽어 보기 · 3-9 커버률 도구 · 3-11 원어민 검수.
**4장** — 빌드는 th 창 결정대로 안드로이드 CI → Zealot 만(iOS 단독 배포 안 함). CLAUDE.md 삭제는 vi 고유라 따라 하지 않음.

## 2026-12-03 무료 범위·구간 이름(사용자 th 창 고름 + uk 공지)
- **무료 범위 = 베트남어 방식**: 자주 쓰는 문장(L0) 전부 · L1 회화 절반(R0 53편 전부 + R1 9편 = 62/123) · L2~L4(R2·R3·R4) 다섯 편씩. 편 파일의 `free: true` 로 정함(`tools/free_mark.py --write` — 주제를 돌아가며 id 순 첫 편), 앱은 `Entitlement.dialogueFree(d) = d.free` 만 봄. 서버 원고 rev 13 으로 올림(L0 문장도 이때 올라감). 화면 목록 다시 냄 = 297쪽(무료 100 · 이용권 197) → uk 가 서버에 올려야 함. 옛 빌드(~101)는 여전히 R0·R1 전부 무료로 봄.
- **구간 이름 L0A·L0B → L0**: `kCliffNames = L0·L0·L1·L2·L3`(화면 표기만). **구간 끝값(109·149·295·642)과 내부 키 R1~R5 는 그대로** — 그래서 화면 맨 위 구간이 아직 L3 이고 「절벽 L0」 묶음이 둘(1-109 · 110-149)로 보인다. 12/02 확정 끝값(L0 106 · L1 419 · L2 661 · L3 1,139 · L4 1,423)으로 앱을 바꾸는 것은 학습 기록 옮기기가 걸려 아직 안 함.
- 사용자가 고른 나머지: 새 단어·문법 한 장(+누적 단어 버튼·말하기 건너뛰기) · L0 과정 넓히기 · 달성률 탭·배지 · OPI·부록·글자 띠 전부 만들기, 옛 회화 250편은 「찾아서 바로 고침」(한국 사람 티·12세 기준). 아직 시작 전.

## 2026-12-03 옛 회화 250편 점검(사용자 「찾아서 바로 고침」)
- 낱말 검사로 훑음(한국 사람 티: 한국·서울·한식 이름 등 / 12세: 술·취함·클럽·담배·불륜·괴롭힘·도박·마약 등, 태국어·한국어 뜻 양쪽). 걸린 23줄을 읽어 실제 문제 8편만 고침 — r1_work_a3(한국 노래 → 팝송) · r2_life_b7(「한국 사람이에요」 → 「태국어 잘하시네요」 3줄) · r2_love_b2(취한 척 → 장난인 척, 제목·장면·3줄) · r2_work_b1(술 → 건배) · r3_love_c1(장면 「한국에 간」 → 「고향에 간」) · r4_friends_b2(맥주 → 얼음) · r4_love_b5(취객 → 낯선 사람) · r4_life_b2(마약 → 금지 물품). 나머지는 멀미·팬클럽·「~라면」 같은 헛걸림.
- 서버 원고 rev 14. 성조연습 자료도 다시 만듦(바뀐 문장 하나가 예문이었음).
- **음성 다시 만들 줄 11개 = `data/tts/redo_20261203.json`**(남·여 22조각). 그때까지 앱은 옛 음성을 틀어 글자와 소리가 다름. 고친 문장의 성조 표시는 성조 DB 에 없으면 한글 독음만 나옴(성조 DB 다시 만들기 필요).
- 낱말 검사라서 낱말 없이 상황으로만 드러나는 것(예: 장면 전체가 술자리)은 못 잡음 — 사람 눈으로 보는 리뷰가 따로 필요.

## 2026-12-03 회화 앞 새 단어·문법 한 장, 편 잠금, 말하기 건너뛰기
- `lib/widgets/episode_word_intro.dart`(새 낱말 = 편 내용어 중 L0 구간 밖이고 단어장에 뜻이 있는 것, 한 칸씩·소리 자동·끄기·건너뛰기) → `episode_grammar_intro.dart`(문법 코스 `lessons.json` 항목 중 표제 꼴이 대사에 그대로 나오는 것, 많이 나온 차례로 5개 + 「외우지 마세요」) → 회화. `DialogueScreen._step` 0·1·2. 새 낱말·문법이 없으면 그 칸은 저절로 넘어감.
- **편 잠금은 편 화면 자체**(`DialogueScreen._locked` → 자물쇠 안내 + 「이용권 보기」, 이어 읽기·열람 기록 안 남김). 정규과정(`curriculum_screen`)도 고르기·코스·시험·복습에서 `Entitlement.dialogueOpen` 인 편만. 「내 코스」 편은 `gated: false`.
- 문장 말하기 「건너뛰기」(말 없음 = 틀림으로 적고 다음 문장).
- **「누적 단어 포함」 버튼은 안 넣음** — 태국어앱은 원래 단어장에 있는 낱말 전부에 점선 줄을 긋고 누르면 단어 창이 뜬다(구간으로 가리지 않음).
- 기기에서 눌러 보지 못함(분석기·테스트만).

## 2026-12-03 L0 과정에 새 단어·문법 한 장
- L0 묶음마다 처음 나오는 낱말을 자료에 넣음(`tools/l0_words.py` → `th_l0_sentences.json` 의 `sets[].words`, 117낱말, 서버 원고 rev 15). L0 일차 화면 = 새 단어 → 문법 한 장 → 문장(기존). 문장을 다시 만들면 l0_words 도 다시.
- **아직 없음**: L0 플래시카드·문장 말하기 차례, 12문장 묶음으로 다시 나누기(지금 11묶음, 20문장 안팎), 동네 지도 핀. 정규과정 시험은 「열 수 있는 편을 모두 연습」이면 열림.

## 2026-12-03 달성률·배지
- `lib/services/achievements.dart`(갈래 = 언어감각 · L0 · L1~L4 회화, 배지 20개, 연속 일수) + `lib/widgets/achievement_section.dart` — **진행 탭 맨 위**에 넣음(탭을 새로 만들지 않음, 태국어앱은 이미 「진행」 탭이 있음). 공부한 날은 회화 한 편 끝·언어감각 한 회 끝·L0 하루 끝에 적는다(`Achieve.touch`).
- 베트남어와 다른 점: 글자와 발음·성조연습·키보드·절벽 단어 묶음·말하기 메달 갈래는 태국어앱에 그 기록이 없어 뺌. 배우기 맨 위 요약 띠·과정 줄 동그라미도 아직 없음.
- 음성: 고친 7편 다시 만드는 중(`~/tts_work/th/run_redo_20261203.log`, 계획 `data/tts/plan/` 고침). 끝나면 uk 에 「GPU 끝」.

## OPI · OPIc 메뉴 (2026-12-03, 베트남어 구현을 옮김)
- 넣은 것: 「더보기 → 회화 → OPI · OPIc」(`lib/screens/opi_screen.dart`) — 실전연습 17주제(기본/업그레이드 고르기 → 한국어 질문에 보기 고르기 → 내 답안 → 외우기). 첫 주제(자기소개)만 맛보기, 나머지는 시험 권한 `Entitlement.exam`(계정 권한 응답의 `exam` 또는 스토어 `lang_th_exam_*` · `lang_th_life` · `all_*`; 프로 1m·3m·1y 만으로는 안 열림). 결제 화면에 「프로+OPI」 세 줄(`lang_th_exam_1m/_3m/_1y`, 참고가 5,900 / 13,500 / 29,900 — 화면 가격은 스토어 값만).
- 자료 `assets/data/opi/practice_th.json` 이 원본(손으로 고침, 검사 `python3 tools/check_opi_th.py`). 서버 갱신 대상에 넣어 올림(script rev 16) — 고친 뒤 `python3 tools/script_publish.py --publish`. 열람 기록 `opi/<주제 id>`, 화면 목록 tier `exam`(첫 주제 free) — `tool/usage_catalog.json` 다시 냄(314쪽: 무료 101 · 이용권 197 · 시험 16), **서버에 올리는 것은 uk**.
- 성별: 답안 틀은 남자판(ผม·ครับ)만 쓰고, 여자 학습자에게는 앱이 ผม→ฉัน · ครับ→ค่ะ(นะ 뒤 คะ) · 독음 폼→찬 · 크랍→카 로 바꿔 보임(`OpiPractice.voice`). 시험관 질문은 그대로 ครับ.
- 남은 것: ① 스토어에 `lang_th_exam_*` 상품 등록(사용자) — 등록 전에는 그 줄 가격이 「—」로 나오고 살 수 없음 ② 서버 exam 권한(`0012_exam_tier_opi.sql` 실행, 사용자/uk)과 화면 목록 올리기(uk) ③ 태국어 답안·독음은 **원어민 검수 전** 초안 ④ 베트남어의 OPI 낱말 묶음(`wordsets/opi_*.json`)은 태국어에 자료가 없어 넣지 않음 ⑤ 외우기는 따로 카드 화면을 쓰지 않고 답안 화면에서 태국어를 가렸다 누르면 보이는 식 ⑥ 주제 제목·질문·보기는 한국어만(영·일·중 화면에서도 한국어, 다른 콘텐츠와 같음) ⑦ 음성은 기기 TTS(녹음 음성 없음).

## 2026-12-03 부록 메뉴 · L0 12문장 묶음(사용자 th 창 고름)
- **부록**: 학습 탭 맨 아래 옛 「참고」 구역을 「부록」으로 — 추가 교육 단어 · 루트 단어 · 영어 유래 단어 · 문자 퀴즈 · 키보드연습 · Manual for English. 문자 퀴즈·키보드연습은 기초 줄에서 뺌.
- **L0**: 12문장씩 17묶음으로 다시 나눔(`build_l0_th.py` PER=12, `l0_words.py` 가 옛 자료도 다시 나눔), 차례 = (복습) → 새 단어 → 문법 한 장 → 문장 → 플래시카드(그날 문장, `L0ReviewScreen(daily: true)`) → 끝. 「끝낸 날·복습」 기록 키를 v2 로 올려 처음부터 다시 셈(아는 문장 기록은 그대로). 서버 원고 rev 17, 화면 목록 320쪽(무료 107 · 이용권 197 · 시험 16). 옛 빌드는 서버 원고를 받으면 17묶음으로 보이고 끝낸 날이 어긋난다.
- **L0 에 아직 없음**: 문장 말하기 차례(말하기 화면이 옛 에피소드 DB 에 묶여 있어 따로 만들어야 함), 동네 지도 핀.
- 사용자 결정: 문법·언어감각 예문의 「한국 사람」·「민호」는 **그대로 둠**. 「문자와 발음」은 **글자 띠 화면으로 바꿈**(입 단면 그림 없이, 지금 입모양·IPA 설명 사용) — 아직 안 함.
- **글자 띠(12-03 함)**: 「문자와 발음」을 띠 화면으로 바꿈 — 위 띠(가로로 밀기)에서 글자를 고르면 아래 설명(`ThaiSoundDetail`, 시트와 같은 본문)이 바뀜. 처음 열 때는 소리 없음, 고르면 1초 뒤 재생. 입 단면 그림은 없음(지금 설명·모음 위치 그림 사용). 테스트 `test/sound_strip_test.dart`.

## 2026-12-03 화면 언어 21개 — ① 화면 문구 틀까지(uk 공지 12-03, vi d0b2495 기준)
- **넣은 것**: `lib/core/ui_lang.dart`(`UiLang` — 목록 21개 = 한국어 + en·ja·zh-Hant·vi·id·ms·fil·my·km·lo·hi·uz·kk·mn·es·pt·de·fr·it·nl, 태국어는 가르치는 말이라 뺌) · 고르기 화면 `lib/screens/ui_lang_select_screen.dart`(처음 켤 때 한 번 + 프로필 「언어 / Language」) · `tr()/trf()` 는 그대로 두고 찾는 차례만 「번역 묶음 `i18n/<코드>.json` → 옛 사전(en·ja·zh) → 영어 옛 사전 → 한국어」로 바꿈. `AppLang` enum 은 없앰(`AppLangPrefs.isKo/isEn/load` 만 껍데기로 남김). 옛 설정 값 en·ja·zh 는 새 값으로 옮김(zh → zh-Hant), 한국어·처음인 사람은 첫 화면에서 묻는다. 한국어가 아닌 모든 화면 언어에서 독음은 로마자(`ko_reading.dart` 의 `!AppLangPrefs.isKo` 그대로).
- **도구**: `tools/i18n/extract_ui.py`(tr/trf 키 + 옛 사전 키 → `data/i18n/ui_src.json`, `--seed` 는 옛 사전을 번역 원고에 채움·중국어는 글자만 번체로) · `tools/i18n/pack_ui.py`(검사 + `assets/data/i18n/<코드>.json`, `--check` = 번역 담당의 스스로 검사) · 지침 `data/i18n/TRANSLATE_BRIEF.md`. 묶음은 서버 원고 대상(`script_publish.py`, rev 18).
- **지금 상태**: 화면 문구 948개. en·ja·zh-Hant = 946개씩 들어감(빈 값 0, 나머지 2개는 원문과 같은 보기 글자). **나머지 17개 언어(vi·id·ms·fil·my·km·lo·hi·uz·kk·mn·es·pt·de·fr·it·nl)는 번역 원고가 아직 없음** — 묶음은 빈 채로 올라가 있고 고르면 영어로 나온다. 할 일: 언어마다 하위 에이전트(싼 모델)에 지침을 주고 `data/i18n/tr/<코드>.json` 을 받음 → `pack_ui.py --check` → `pack_ui.py` → `script_publish.py --publish`(빌드 없이 반영).
- **남은 것**: ① 17개 언어 번역 ② zh-Hant 낱말을 대만식으로 다시 보기(지금은 간체를 글자만 바꾼 것) ③ tr() 로 감싸지 않은 한국어 문구(있으면 한국어로 나옴 — 따로 훑지 않음) ④ 학습 자료 뜻풀이(회화 뜻·낱말 뜻·문법 설명, vi a7b98dc·45b7779, 영어 먼저) — 이번에 안 함 ⑤ 미얀마·크메르·라오·힌디 글자는 서체를 넣지 않고 기기 서체에 맡김(실기기 확인 필요) ⑥ 통합 앱에 들어갈 때도 이 앱이 따로 한 번 묻는다(통합 앱의 언어 설정과 잇는 것은 uk 와 맞출 일) ⑦ CLAUDE.md §5(4개 언어·`l10n_dict.dart` 에 한 줄씩)는 옛 설명 — 새 문구는 `extract_ui.py` → 번역 원고 → `pack_ui.py`(en·ja·zh 사전에 더 넣지 않아도 됨).

## 2026-12-03 저녁 — CLAUDE.md 삭제 · 화면 언어 번역 · 사용자 결정
- **저장소 CLAUDE.md 를 지움**(사용자 th 창 12-03 「지움」). 내용 사본은 저장소 밖 `~/private_refs/th_CLAUDE_20261203.md`(서명 키·배포·공개 저장소 규칙·Zealot 앱이름 「태국어유니버스」). 규칙 자체는 그대로 지킨다.
- **화면 문구 번역**: `tools/i18n/seed_from_vi.py`(vi 앱과 같은 문구 230개는 가져오고 718개만 번역, 번호로 짝지음). es·id 끝(948/948). 나머지는 2개씩(uk 한도 안내) — 자료 적은 6개(my·km·lo·uz·kk·mn)는 sonnet, 그 밖은 haiku(사용자 고름). 합치기 `seed_from_vi.py merge <코드> <작업폴더>` → `pack_ui.py --check` → `pack_ui.py` → `script_publish.py --publish`.
- **사용자 결정(12-03 고름)**: 앱 절벽구간 경계를 12-02 새 값으로 바꿈(기록 옮기기 포함 — 아직 안 함) · L0 에 문장 말하기만 붙임(지도 핀 안 함 — 아직 안 함).
- 음성: 고친 7편 다시 만들어 올림(17:01). Zealot 빌드 109 올림.
- **절벽구간 새 경계 적용(12-03 함)**: 앱 경계 = L0 106 · L1 419 · L2 661 · L3 1139 · L4 1423(누적 59.9·81.9·87.3·92.8·94.6%), 내부 키 R1~R5 = L0~L4, L4 밖은 학습 범위 밖(회화에 나오면 「회화」). `build_cliff_words.py` 가 `cliff_analysis` 순서·끝값으로 `th_cliff_words.json`(1386낱말 · 회화 671)을 다시 만듦. 고친 곳: `cliff_service.dart`(한 곳) · 소개 화면 문구 · 중요 단어 비율 · 회화 앞 새 단어의 L0 판정(R1 만). 절벽 단어 화면은 단원 진도를 저장하지 않아 옮길 기록이 없음(아는 단어 기록은 낱말별이라 그대로). 바뀐 문구 9개는 en·ja·zh-Hant·es·id 에 넣음 — 나머지 언어는 번역 끝난 뒤 빠진 키만 한 번 더.
- **L0 문장 말하기(12-03 함)**: 그날 차례 = (복습) → 새 단어 → 문법 한 장 → 문장 → 플래시카드 → **문장 말하기**(`openL0Speaking`, 말하기 화면에 미리 정한 문장을 넘김 — 단계·기준·힌트는 문장 말하기 설정 그대로). 플래시카드를 끝내면 그날은 끝낸 것으로 치고, 말하기는 건너뛰어도 된다. 지도 핀은 안 함(사용자 고름). 폰에서 음성 인식까지 눌러 보지는 않음.
- 화면 언어: vi·my 도 넣음(각 948/957 — 구간 문구 9개는 번역 끝난 뒤 빠진 키만 한 번 더), 서버 원고 rev 21.
- **화면 언어 20개 끝(12-03 밤)**: 화면 문구 957개 × 20개 언어(en·ja·zh-Hant·vi·id·ms·fil·my·km·lo·hi·uz·kk·mn·es·pt·de·fr·it·nl), 빈 값 0(en·ja·zh-Hant 의 2개는 번역하지 않는 독음 보기 글자), 서버 원고 rev 23. 번역 = Claude 하위 에이전트(haiku, 자료 적은 6개는 sonnet), 원어민 검수 전. 남은 것: zh-Hant 대만식 낱말 다시 보기 · 「절벽」 용어가 언어마다 다름(cliff 그대로 / 옮김) · ② 학습 자료 뜻풀이(영어 먼저) · tr() 로 감싸지 않은 문구 훑기.

## 2026-12-03 저녁 — 새 회화 51편 바꿔 쓰기 끝 · 학습셋 · 뜻풀이 원본
- 바꿔 쓰기: 51편 566줄 확정(`data/review/shadow/<편>.json`, 판정 `verdict.json`) — 그대로 556 · 고침 8 · 밑글 2. 앱·서버에는 아직 안 넣음(사용자 리뷰 뒤).
- 학습셋: `tools/para/train_set.py`(venv `~/venvs/th/bin/python`) → `data/train/paraphrase/th.jsonl`(566줄, 버린 변형 99) + `~/talkverse/train/paraphrase/` 복사. 판정이 바뀌면 다시 돌린다.
- 구간 커버률(앱 → 새 51편 포함): L0 100→100 · L1 88→90 · L2 73→75 · L3 51→53 · L4 39→42 %. 진행 아티팩트 고침.
- 화면 언어: 요일 「일」이 16개 언어에서 「일하다」로 들어가 있던 것 고침(4e3b954) — 다음 빌드부터.
- 뜻풀이 번역 준비(사용자 지시, vi 전달): `tools/i18n/extract_content.py` → `data/i18n/content_src/`(26,900문장), `pack_content.py [--upload]`(원고 `data/i18n/content_tr/<코드>/`, 서버 `script/th/i18n_content/`). **번역은 나중(한 단계 낮은 모델로)**. 앱이 묶음을 받아 얹는 부분(vi `ui_lang.dart` 의 content 받기·`tr_text.dart`)과 번역 언어에서 한글 독음 숨기기는 아직 없음.

## 2026-12-03 밤 — 화면 문구 전부 다시 옮기기(사용자 「메뉴전부다시」, uk 전달) — **3/20 에서 멈춤**
- Fable 로 처음부터 다시: **끝난 것 en · ja · zh-Hant**(각 957, 검사 통과, 서버 원고에 올림). **남은 17개**: vi(하다 끊김 — 조각 없음) id ms fil my km lo hi uz kk mn es pt de fr it nl.
- 멈춘 까닭: 계정 Fable 한도(12-08 09:00 KST 에 풀림). 풀리면 이어서 — 다른 모델로 대신하지 않는다(사용자 지시가 Fable).
- 하는 법: 원문 조각 `scratchpad/retr/src_00..09.json`(번호·원문·뜻 풀이, scratchpad 가 지워졌으면 HANDOFF 위 커밋의 방식대로 다시 만든다 — 957문구를 100개씩, 요일·성별·단위 한 글자 키에 뜻 적기) → 언어마다 Fable 하위 작업 하나(한 번에 2개) → 조각 `<코드>_NN.json` [{n,tr}] → `merge.py <코드>`(자리표·줄바꿈·한글 0·957 검사 뒤 `data/i18n/tr/<코드>.json` 씀) → `tools/i18n/pack_ui.py` → `script_publish.py --publish`.
- 새 영어판 판단(다른 언어도 따름): 뜻풀이 쪽 「한국어/한」= Meaning, 한글 독음 보기는 로마자, 「, 」로 끊긴 조각은 온전한 문장으로. zh-Hant 는 뜻풀이 쪽을 「中文」으로 옮김(뜻풀이 번역이 중국어로 나올 때 맞음).
- 같은 날: 글쓴이 칸 `written_by`(앱 회화 250 = x · L0·OPI = c · 새 51편 = xcg · 언어감각 외울 대화 = x), 목록 `~/talkverse/train/written_by/th.tsv`. 빌드 113(뜻풀이 묶음 받기 `UiLang.content`·`showText`·`core/tr_text.dart`, 요일 고침) Zealot 올림.

## 2026-12-03 밤 — 모두 멈춤(사용자 「지금 하던 작업 다 멈추고」, uk 전달)
- 도는 것 없음(하위 작업·빌드·올리기·음성 0). 커밋 안 된 내 변경 없음.
- 멈춘 자리: 화면 문구 다시 옮기기 3/20(en·ja·zh-Hant 끝, 남은 17개 — 위 항목). 새 회화 51편은 사용자 리뷰 대기. 다음 지시가 올 때까지 새 작업을 시작하지 않는다.
- 다시 옮길 때는 토큰을 줄인다: 짧은 문구 뜻을 원문 조각에 미리 적어 코드 찾기를 없애고, 하위 작업 하나가 2~3개 언어를 같이 옮긴다(언어당 13만 → 4~5만 토큰).

## 2026-12-03 밤 — 새 회화 51편 앱·서버 반영, 빌드 114 (사용자 「회화만 쓰고 마무리」, 이 창 답 3개)
- 사용자 결정(이 창): 「51편 모두 지금 넣음」(리뷰 없이) · 「기기 음성으로 먼저」 · 여자판 「따로 만들고 선택하게 해」.
- `~/venvs/th/bin/python tools/para/to_app.py` → `assets/data/dialogues/R1~R3/<주제>/r<n>_<주제>_n<묶음><번호>.json` 51편(L1 19 · L2 17 · L3 15, 모두 `free:false`, `written_by: xcg`, `src` = 밑 편 id). 독음 rd_th · 낱말 칩 add_lemmas. 서버 원고 rev 25. 앱 회화 301편.
- 여자판: 턴의 `th_f`·`rd_f`(·`ko_f`) 285줄 — 규칙 변환(ผม→ฉัน · ครับ→ค่ะ/คะ · 상대 말의 หล่อ→สวย). `DialogueTurn.thF`, `Dialogue.view()` 가 녹음 없는 편에서 여자 학습자에게 보여 줌. 눈으로 다 보지 않음, 연애 편 줄거리(상대가 여자)는 그대로.
- 음성: 녹음 없음 → 기기 음성. 나중에 만들 줄 `~/talkverse/train/moss_pending/th.tsv`(1,132조각, new). 지금 만들지 않는다(사용자 「며칠 뒤 한번에」).
- 화면 목록 `tool/usage_catalog.json` 371개(무료 107 · 프로 248 · exam 16) — 서버에는 아직 320개 판(uk 가 올림).
- 빌드 114 = df6de73, Zealot https://apps.talkverse.uk/ys3pY/948. `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 에 적음. 진행 아티팩트 맨 위 두 줄 고침. 사용자 알림(Push)은 보내지 않는다(uk 전달).
- 남은 것: 새 편 그림·장면 컷 없음, 편 설명(scene)은 묶음 공통 한 줄, 핵심 표현(expressions) 비어 있음, 절벽 단어의 「회화에 나옴」 수 다시 세기, 실제 기기 확인.

## 2026-12-03 밤 — 세션 닫음(사용자 지시, 허브 전달) · 다음 할 일
1. **화면 문구 다시 옮기기 17개 언어**(Fable 한도 12-08 09:00 뒤, 사용자 「메뉴전부다시」 — 지금은 멈춤 지시 중이라 사용자 말이 오면): 원문 조각·검사 도구 `~/private_refs/th_retr/`, 토큰 줄이는 법은 위 「모두 멈춤」 항목.
2. 새 회화 51편 뒷일: 화면 목록 371개 판 서버 올리기(uk), 편별 장면 설명·핵심 표현, 그림, 여자판 285줄 눈으로 보기, 녹음(`~/talkverse/train/moss_pending/th.tsv`, 사용자가 말할 때 uk 가 한 번에).
3. 뜻풀이 번역(26,900문장, 나중에 한 단계 낮은 모델) — 도구·앱 받기는 준비됨. 과정·과정 분야·문법 주제·개발 메모 화면 4개는 번역 Text 미적용(CRLF 변경이 걸린 파일).
4. 사용자 정할 것: 문법 예문 228줄 녹음 여부 · L0 음성 미달 36조각 · OPI 원어민 검수 · 「프로+OPI」 상품 등록.
- 닫으며 지운 것: 이 프로젝트의 build·.dart_tool·세션 스크래치(약 145MB). 공용 캐시는 손대지 않음. 실제 기기 확인은 한 번도 못 함(빌드 114).

## 2026-12-04 번역표 반영 · 뜻풀이 번역(영어까지) 뒤 중지

- 공용 화면 문구 번역표 반영 끝(MENU_DONE.tsv). 빌드 115(https://apps.talkverse.uk/ys3pY/968)는 첫 반영분까지, 그 뒤 고친 표는 서버 rev 27 로 내려감.
  마지막 커밋의 일본어·힌디어 「원썸·투썸」은 서버에 아직 안 올림.
- 뜻풀이: 영어 10,414줄(회화·낱말) 원고 `data/i18n/content_tr/en/` 커밋. 서버 업로드(`tools/i18n/pack_content.py --upload`) 안 함.
- **사용자 지시로 중지(토큰 없음).** 다시 시작은 사용자가 말할 때.
  남은 것: 19개 언어(`content_work.py split` → 지침 `data/i18n/CONTENT_BRIEF.md` → `merge <코드>`) → 서버 올림 → 화면 문구 publish → 빌드·Zealot → TR_DONE.tsv·uk 알림.
  토큰 실측: 영어 회화 6,570줄에 약 70만 → 한 언어 약 100만 이상.

## 2026-12-08 재시작(uk 공지) — 점검표·판정 반영·뜻풀이
- 점검표 `~/talkverse/READY/th.md`(uk 판정·th 반영 칸 포함). 빌드 116(953e5d4) Zealot·BUILD_DONE.
- 뜻풀이 서버: en·ja·zh-Hant 올림, es 진행 중, 이어서 vi id ms fil my km lo hi uz kk mn pt de fr it nl. 작업 조각 `build/tr_work/<코드>_a|_b|_c/` → `<코드>/` 로 모아 `content_work.py merge <코드>` → `pack_content.py --upload`.
- 회화 r3_culture_c1(8·12)·r4_work_c1(3·7) 태국어 대사에 섞인 영어 낱말을 태국어로 고침. 저장소 음성 목록에서 그 줄을 뺐고(백업 `data/tts/removed_th_20261208.json`), MOSS 대기 목록에 redo 로 적음.
  **남은 것(사용자 결정)**: 서버 D1 `audio_lines` 의 같은 6줄(r3_culture_c1 12 m·f, r4_work_c1 3·7 m·f)을 빼는 명령은 세션 권한 정책이 막음 — 빼기 전에는 앱이 옛 녹음(영어 낱말을 읽은 것)을 튼다.
  명령: `npx wrangler d1 execute talkverse-db --remote --command "DELETE FROM audio_lines WHERE lang='th' AND ((episode='r3_culture_c1' AND turn=12) OR (episode='r4_work_c1' AND turn IN (3,7)))"`
  고친 4줄의 메모(note)는 뜻풀이 원본(content_src)에 옛 글로 남아 있어 번역이 비게 된다 — 번역이 한 바퀴 돈 뒤 extract_content 다시 돌려 빠진 줄만 옮긴다.
- 화면 찍기: `integration_test/review_shots_test.dart` + `tools/pane_shots.py`, 시뮬레이터 잠금 대기 스크립트로 돌리는 중.

- 12-08 21시: 사용자 승인으로 서버 D1 `audio_lines` 의 태국어 옛 녹음 6줄(r3_culture_c1 12, r4_work_c1 3·7 남·여)을 지움. 지운 뒤 두 편의 줄 수가 저장소 목록과 같음(22·24). 위 「남은 것(사용자 결정)」은 끝.
- 12-21 19:09 문법 세션(3090 MOSS, 사용자 「모두 진행해」 12-21): 필수 회화 5/5편 음성 만들어 서버에 올림(후처리 2단계). 작업 폴더 ~/tts_work/_moss3090_1221/th

## 2026-12-26 단어를 누르면 나오는 뜻(uk WORDCHECK2)
- 회화 칩은 `tools/add_lemmas.py` 가 만들고 `tools/lemma_fixes.json`(잘못 잘린 칩·이 문장에서의 뜻)이 덮는다. 회화 문장을 바꾸면 그 줄의 고침이 맞는지 본다. 표만 다시 덮기 = `--fixes`.
- 칩 넷째 칸 = 이 문장에서의 뜻. 서버(rev 46)에는 있으나 화면에 보이는 것은 다음 빌드부터. 칩·단어장이 바뀌면 `tools/vocab_pipeline/build_seg_words.py` 를 다시 돌린다.
- 뜻을 짧게 보일 때는 `firstMeaning()`(옮긴 뒤 자름)을 쓴다. 먼저 자르면 외국어 화면에서 뜻이 사라진다.
- 안 본 것: 문장 화면(L1~L3)·구절의 낱말은 자르는 방식만 고쳤고 문장마다 읽지 않음. 루트 조각 뜻 211개의 번역.
