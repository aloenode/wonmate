# 검증 결과 · WonMate 0.1.0

검증일 2026-12-06. Flutter 3.44.2 / Dart 3.12.2, Windows x64. 최종 소스 기준 analyze, 전체 단위·위젯 테스트, Windows 플러그인 통합 테스트, 세 플랫폼 release 빌드를 수행했다. 실제 학생·대학 실증과 기관 신청은 수행하지 않았다.

## 자동 검사와 실제 실행을 분리한 결과

| 대상 | 결과 | 범위와 증거 |
|---|---|---|
| 정적 분석 | 통과, 이슈 0 | [analyze-log.txt](analyze-log.txt) |
| 도메인 16 + 저장소 9 + 위젯 13 | **38개 통과** | [test-log.txt](test-log.txt), `test/` 실제 코드 |
| Windows native integration | **1개 통과** | [integration-log.txt](integration-log.txt), 실제 SharedPreferencesAsync 플러그인 사용 |
| Windows release | 빌드 성공 | [windows-build-log.txt](windows-build-log.txt), `release/Windows/` |
| Web release | 빌드 성공·Chrome 실행 확인 | [web-build-log.txt](web-build-log.txt), `release/Web/` |
| Android ARM64 release | 빌드 성공, 24,534,073 bytes | [android-build-log.txt](android-build-log.txt), `release/Android/WonMate-0.1.0-arm64.apk` |
| Android 기기/에뮬레이터 | 미검증 | 연결 기기·AVD 없음. APK 생성 성공과 별도 |
| iOS | 생성·빌드·실행 미수행 | Windows 환경 |

Windows integration은 실제 native 앱을 띄워 초기 상황 입력 → 안내 상세 → 완료 → Undo → 메모·목표일 수정 → 앱 루트/Controller/Store 재생성 → 저장된 화면 복원을 확인했다. OS 프로세스를 종료하고 다시 시작하는 시험과 다르다. 테스트 전용 키 `wonmate.integration.20261206`과 `.previous`만 정리하며 사용자 기본 키를 지우지 않는다.

## 핵심 사용자 과업과 오류

- 최초 설정: 단계 선택 필수, 과정·체류 미정 유지, 저장 실패 시 입력 보존.
- 계획: 날짜가 없는 작업도 추천, 일정 정렬, 단계·과정 변경 후 이전 기록 보존, 숨겨진 작업이 삭제되지 않음.
- 기록: 완료/진행/건너뜀과 취소, 진행률 분모, 목표일 수정·해제, 메모 보존.
- 개인 작업: 추가 → 이름 수정 → 단계 재지정 → 삭제를 UI에서 수행.
- 탐색: ko/en 검색, 결과 없음과 검색 해제. 공식 링크 실패가 완료 상태를 바꾸지 않고 안내를 제공.
- 백업: 유효 백업 불러오기 성공. 손상·미래 스키마·유효하지 않은 날짜·모순 상태·저장 실패 거부와 기존 계획 유지.
- 저장소: 현재·이전 사본, 손상 복구, 미래 버전 덮어쓰기 방지, 동시 변경 거부, 현재/이전 전체 삭제, 삭제 실패 시 최신 기록 유지.
- UI: 360 logical px와 2배 글씨에서 핵심 화면 overflow 검사, 한국어 변경 후 기존 기록 보존, 삭제 취소.

위 오류 조건 대부분은 명시적 실패 대역/위젯 환경에서 재현했다. 실제 디스크 고장·기기 강제 종료·OS 스크린리더의 품질까지 통과했다고 확대하지 않는다.

## Chrome 실제 조작

로컬 release 웹을 390×844에서 실행했다. 실제 편집 폼에 비개인 테스트 메모를 입력하고 저장, 완료 기록과 다시 열기, 페이지 새로고침 후 편집 폼에서 동일 메모 복원을 확인했다. 원문 버튼으로 Study in Korea의 공식 URL이 새 탭에서 열린 것을 확인했다. 링크 이동으로 신청·접수는 하지 않았다.

로딩된 앱에서 Playwright network offline 전환 후 Plan과 설정/프로필로 이동했다. 이는 **최초 로딩 없이 오프라인 설치/재로딩** 검증이 아니다. 웹 엔진은 번들 폰트와 별도로 `fonts.gstatic.com` Roboto 폴백을 요청했다. 외부 분석·학생 메모 전송은 구현하지 않았지만 웹의 외부 리소스 요청이 전혀 없다고 주장하지 않는다.

실제 실행 캡처는 [screenshots/](screenshots/)에 있다. 초기 `01-onboarding-en.png`는 폰트 번들 전 캡처다. `02` 이후 캡처는 최종 release 웹의 로컬 Manrope/Noto Sans KR 폰트 파일 로딩 후 생성했다. 소스가 같은 Windows/Android의 픽셀 동일성 증거로 사용하지 않는다.

추가 실제 화면: 한국어 프로필/저장/홈(390×844), rail 전환(1280×900), 좁은 화면(320×740)과 검색 결과 없음. 관찰한 화면에서 겹침·잘림은 없었고, 320px에서는 한글 큰 제목/작업명이 더 여러 줄로 감긴다. 360px 2배 글씨의 위젯 검사는 이 실화면 관찰과 별도다. Chrome console은 해당 흐름의 오류0·경고0을 보고했다. 로딩 후 offline에서 한국어 프로필을 실제 저장하고 홈에 반영했다. 첫 오프라인 이동 시 stale snapshot ref 2건은 재스냅샷 후 재시도한 자동화 탐색 오류이며 제품 동작 실패로 세지 않았다.

추가 원시 기록: [browser-console.txt](browser-console.txt), [browser-requests.txt](browser-requests.txt). 요청 목록은 같은 브라우저 세션의 폰트 번들 전/후 기록이 누적되어 있으므로 모든 행을 최종 첫 로딩의 요청으로 보지 않는다. 검토 전용 브라우저는 종료했고 localhost 서버도 정리했다. 사용자가 웹을 실행하려면 README 명령으로 서버를 다시 띄운다.

전달 패키지는 `release/SHA256SUMS.json`의 66파일을 재해시해 불일치0을 확인했다. APK 내부 TTF/OFL 4개 확인, 주요 진입 문서의 로컬 링크 누락0도 확인했다. 이것은 패키지 보존 검사이며 설치/기기 동작 시험을 대신하지 않는다.

## 발견·수정·재검증

| 문제 | 조치 | 확인 |
|---|---|---|
| 초기화가 이전 사본에 삭제한 정보를 남길 위험 | `StateStore.clear`로 두 키 제거, 이전 사본부터 지워 실패 시 최신 사본 보존 | 저장소/도메인/삭제취소 테스트 통과 |
| 미래 스키마가 손상으로 분류돼 과거 사본으로 조용히 돌아갈 위험 | 지원 버전 오류 분리, 자동 복구·덮어쓰기 차단 | current/previous 미래 버전 테스트 통과 |
| 날짜 파싱 overflow와 완료 정보 모순 | 엄격한 달력 날짜·상태·ID 유효성 검사 | 잘못된 백업이 기존 계획을 교체하지 않음 |
| 동시에 저장하면 마지막 변경을 덮을 위험 | commit busy 가드, 실패 시 기존 상태 유지 | in-flight save 테스트 통과 |
| 날짜가 없으면 다음 행동을 잃을 위험 | 현재 단계의 미완료 안내를 기본 다음 행동으로 제공 | 도메인·UI·Chrome 화면 |
| 전체 진행률을 단계별 수치로 오해할 여지 | `Whole journey / 전체 여정` 문구 명시 | 최종 Home 실행 화면 |
| Kotlin 증분 캐시가 C:/D: 경로를 상대화하지 못함 | 프로젝트만 `kotlin.incremental=false` | 이후 최종 APK 빌드 성공 |

초기 테스트 실패 중 lazy list의 화면 밖 항목과 SDK의 영어 `Back` 문자열에 의존한 드라이버 문제는 스크롤/BackButton 탐색으로 수정했다. 제품 결함 수정과 구분하며 최종 전체 38개 통과 로그를 기준으로 삼는다. 중간 recheck 로그는 보존했다.

## 알려진 한계

웹 빌드에 사용하지 않는 CupertinoIcons 계열에 대한 폰트 경고가 남았다. 빌드는 성공했고 관찰한 화면은 Material 아이콘을 정상 표시했다. iOS/다른 플랫폼 모든 fallback 아이콘을 시험한 것은 아니다. 의존성 새 버전 알림은 현재 lock 버전 검사 실패가 아니며 무조건 업그레이드하지 않았다.

SharedPreferences는 암호화 DB·거래 원장이 아니다. 저장 후 이전 사본은 복구 보조이며 무기한 보존/원자적 트랜잭션을 보장하지 않는다. Android 서명·스토어 정책·OS 알림·접수 승인·학교 계정·생성형 AI·실제 대학 데이터·전문 행정 검수·실제 학생 효과는 이번 통과 범위 밖이다.
