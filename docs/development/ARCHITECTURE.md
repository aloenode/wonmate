# 구현 아키텍처·콘텐츠 스키마·기술 결정
작성일: 2026-12-06. 대상: WonMate0.1.0+1. 직접 읽은 범위: lib/main.dart, lib/domain/*, lib/data/state_store.dart, lib/ui/*의 주요 구조·상태/출처/백업 경로, assets/data/guides.json, pubspec.yaml, Android Gradle 설정. UI·소스의 현재 동작을 설명하며, 실제 실행·테스트·최종 빌드 결과는 메인 에이전트가 작성하는 검증 보고서가 우선한다.

## 1. 목적과 의존 방향
이 앱은 한국 유학생의 준비 과업을 기기 안에서 계획하고 공식 안내로 연결한다. 현 단계에는 대학의 학생정보·접수결과·상담원·생성형 AI를 대신하는 계층이 없다.

```text
assets/data/guides.json ──> AppController.load()
                                │
사용자 입력 ──> ui/* ──> AppController ──> StateStore
                  ▲             │               ├─ PreferencesStateStore
                  │             │               │  └─ SharedPreferencesAsync
                  └─ AnimatedBuilder/notify ─────└─ MemoryStateStore(테스트 대역)

공식 자료 버튼 ──> 주입된 LinkOpener ──> url_launcher ──> 외부 브라우저
백업 보기/복사 ──> AppState.encode() ──> 사용자 클립보드
```

UI는 표시·폼의 임시값·화면 전환을 담당한다. 조건별 과업·정렬·진행률·저장 성공에 따른 상태 확정은 AppController/값 모델에 둔다. 기기 저장 구현은 StateStore로 바꿀 수 있으며, 테스트는 MemoryStateStore와 주입된 clock/LinkOpener를 사용한다. 거대한 서비스 계층·코드생성·전역 서비스 로케이터를 추가하지 않았다.

## 2. 소스 책임
| 경로 | 책임·중요한 경계 |
|---|---|
| lib/main.dart | Flutter 초기화, 폰트 라이선스 등록, 로컬 상태/안내 읽기, 초기 오류/복구 화면, ko/en MaterialApp 구성. 웹에서 Semantics 활성화 |
| lib/domain/models.dart | LocalText, GuideSource/Guide, StudentProfile, TaskRecord/TaskStatus, PersonalTask, AppState, PlannedTask. JSON 계약·날짜/길이/상태 검증 |
| lib/domain/app_controller.dart | 단일 상태 소유자, 적용 작업·다음 작업·진행률 계산, 사용자 동작 커밋·백업 복원·초기화 |
| lib/data/state_store.dart | StateStore 인터페이스, Async preferences 저장·직전 유효 사본 복구, 테스트용 MemoryStateStore |
| lib/ui/app_shell.dart | 다음 할 일·내 계획·안내3탭, 넓은 화면 NavigationRail, 설정/상세 route, 저장오류/복구 배너 |
| lib/ui/home_screen.dart | 현재 단계의 다음 행동과 전체 준비 진행으로 진입 |
| lib/ui/plan_screen.dart | 단계별 작업, 미완료·완료·건너뜀 조회, 개인 작업 추가 |
| lib/ui/guide_screen.dart | 내장 안내 검색·탐색 및 검색결과 없음 처리 |
| lib/ui/detail_screen.dart | 조건/준비물/순서/주의·완료 의미·출처, 개인 계획 수정, 상태 변경/취소, 외부 링크·한국어 질문 복사 |
| lib/ui/profile_screen.dart | 최초 상황 입력 및 기존 상황/언어 수정. 학교명·입국일 선택 입력 |
| lib/ui/task_editor.dart | 개인 작업의 추가/수정, 안내 작업의 메모·개인 목표일 편집. 입력을 검증하고 저장 중 경쟁 방지 |
| lib/ui/settings_screen.dart | 상황 수정, 백업 텍스트 조회/복사·불러오기, 로컬데이터 설명·초기화·라이선스 |
| lib/ui/core.dart / theme.dart | 재사용 표시/날짜/확인/백업 다이얼로그, 짧은 피드백, 색·타입·폼·네비게이션 테마 |
| assets/data/guides.json | 공식 자료로 뒷받침되는9개 일반 안내. UI 코드와 분리된 ko/en 콘텐츠 |

## 3. 도메인 상태와 다음 행동
값 객체는 final필드와 새 객체를 만드는 withStatus/withDetails/copy를 사용한다. Controller는 변경된 Map/List를 복사해 새 AppState를 구성한 뒤 저장 성공 시에만 현재 상태로 채택한다. 이는 copy-on-write 규칙이며, 노출된 모든 컬렉션을 언어 차원에서 깊은 불변 컬렉션으로 강제하는 구현은 아니다. 후속 코드도 state.records 등을 직접 변경하지 말고 Controller 명령을 거쳐야 한다.

### 프로필과 과업
- journeyStages: before / arrival / semester.
- studentTypes: degree / exchange / language / unknown.
- stayLengths: unknown / over90 / short.
- locale: en / ko. 학교명은 최대80자 표시용 텍스트이며 대학 계정·콘텐츠팩 선택과 연결되지 않는다.
- 입국일은 선택적 계획 정보다. 이 값만으로 법정마감이나 체류 자격을 계산하지 않는다.
- Guide.appliesTo는 학적과 체류 의도에 맞는 일반 과업을 고른다. 과정 미정은 안내를 넓게 보여 주되 needsApplicabilityCheck로 확인 필요를 표시한다. 미정인 체류를 ‘등록 불필요’로 바꾸지 않는다.
- 프로필 변경 시 기존 records·개인 작업을 삭제하지 않는다. 현재 필터에서 보이지 않는 기록과 삭제는 다르다.
- 사용자 개인 작업은 personal- 접두사 고유 ID,120자 이하 제목, 여정 단계로 구성된다. 공식 안내가 아닌 사용자가 추가한 과업으로 표시한다.

### 상태·정렬·진행률
TaskStatus는 todo / doing / done / skipped다. done으로 변경할 때 completedAt을 기록하고 다른 상태로 바꾸면 제거한다. 자기 완료 기록은 기관의 허가/발급/접수 검증을 뜻하지 않는다.
- tasks: 현재 프로필에 적용되는 안내 + 개인 작업.
- active: skipped를 제외한 작업.
- pending: active 중 done이 아닌 작업.
- nextTasks: 개인 목표일이 있는 작업을 날짜 오름차순으로 먼저 정렬하고, 날짜가 없으면 프로필의 현재 단계를 우선한다. 같은 우선순위에서는 기존 작업 순서를 유지한다.
- scheduled: nextTasks 중 개인 목표일이 있는 미완료 작업.
- progress: completed / active.length. active가0이면0. 건너뜀을 완료 분자에 더하지 않는다.
- 목록에서 다른 여정 단계를 둘러보는 선택은 현재 프로필 단계와 별도다. 프로필 단계가 실제로 바뀌면 shell의 선택 단계도 맞춘다.

메모·개인 목표일·상태·언어는 필요 시 수정한다. 데이터는 과업을 실제로 했다는 학생의 기록을 보존하며, 링크 열기나 화면 읽기를 완료로 자동 변경하지 않는다. 반복학기 항목도 법정 의무·자동 재신청을 만들어 내지 않는다.

## 4. 저장·손상 복구·초기화
SharedPreferencesAsync는 단순 key-value 저장을 위한 선택이다. 앱의 프로필·상태·메모·개인 목표일은 작은 JSON 스냅샷으로 관리한다. 계좌/여권/체류카드 이미지나 법적 증빙의 원본 저장소가 아니다.

### 저장 키와 커밋 순서
| 키/값 | 의미 |
|---|---|
| wonmate.state.v1 | 현재 JSON 스냅샷 |
| wonmate.state.v1.previous | 직전 유효 JSON 스냅샷 |
| _lastGood | 현재 프로세스가 마지막으로 정상 해석/저장한 JSON |

저장 시 _lastGood이 있으면 previous에 쓴 다음 current에 새 상태를 쓴다. Controller는 save가 성공한 후에만 _state를 교체한다. busy가 켜진 중복 명령은 false로 끝내며 동시에 들어온 변경을 암묵적으로 덮어쓰지 않는다. 실패 시 마지막 저장 상태를 유지하고 지속 오류 안내 또는 편집폼 오류를 표시한다. 이는 두 키를 묶은 데이터베이스 트랜잭션이나 OS의 영구 기록 보증이 아니다.

### 시작과 복구
1. current/previous 모두 없으면 첫 진입.
2. current가 지원 스키마로 읽히면 사용.
3. 일반 형식 손상이라면 previous를 시도하고 recovered=true 배너로 최근 변경이 빠질 수 있음을 안내.
4. current 또는 복구 후보에 지원하지 않는 스키마 버전이 있으면 UnsupportedBackupVersion을 전파한다. 새 버전 앱의 데이터를 구버전 사본으로 자동 되돌리거나 덮어쓰지 않는다.
5. 둘 다 읽지 못하면 자동 삭제하지 않는다. 시작 오류 화면에서 재시도, 원시 저장 데이터 복사, 별도 확인 후 삭제 경로를 제공한다.

### 검증과 백업
AppState schemaVersion=1. 복원은100만자를 초과하는 입력을 거부하고, 프로필 부재·잘못된 enum·중복 개인 ID·길이 위반·잘못된 날짜·done/완료시각 불일치를 거부한다. 오류가 나면 현재 계획을 바꾸지 않는다. parseStoredDate는 앱이 내보내는 ISO 형태(밀리초 포함, 선택적Z)를 읽고 정규식·캘린더 필드 재대조와2000~2100년 범위 검사로 자동 날짜 보정을 거부한다. 임의의 모든 ISO8601 표기를 받는 범용 import가 아니다.

백업은 일반 텍스트이며 메모와 날짜가 포함된다. UI는 민감한 내용을 넣지 말도록 알리고, 조회/복사를 제공한다. 복원은 현재 계획을 대체한다고 설명한다. 복원 중에는 PopScope와 로딩 상태로 뒤로가기·취소·중복 실행을 막고, 완료 후 프레임에서 route를 닫는다. 외부 업로드/클라우드 백업은 없다.

### 초기화와 PR-11 수정
reset은 store.clear가 성공한 후에만 빈 AppState를 채택한다. clear는 previous를 먼저 지우고 current를 지운다. 이 순서는 current 삭제 실패 시 유효한 현재 사본을 남기며, 삭제한 데이터가 이전 복구사본에서 재등장할 위험을 줄인다. 두 삭제가 모두 성공하면 _lastGood도 제거한다. 화면의 ‘전체 삭제’ 확인과 취소를 분리했다. 실패 시 성공했다고 하지 않고 현재 표시와 오류 경로를 유지한다.

이 구조는 장치 분실·브라우저 저장소 제거·디스크 손상 전체를 막지 못한다. SharedPreferences 공식 문서도 중요 데이터의 영구 저장 용도로 쓰지 않도록 명시한다[T2]. 법적 서류·기관접수의 원장이 필요해지면 별도 보안/트랜잭션 저장소와 검증된 이관을 설계해야 한다.

## 5. UI·접근성·오프라인 경계
- 850px 미만은 하단3탭, 이상은 NavigationRail. 콘텐츠 최대폭을 제한하고 넓은 화면에서 휴대폰 화면을 과도하게 늘리지 않는다.
- IndexedStack으로 탭의 화면 상태를 유지하고, 단순 상세/설정/편집은 Navigator의 MaterialPageRoute로 연다.
- ko/en 문구는 LocalText 및 UI의 언어 선택 확장 메서드로 제공한다. Material localization delegates로 날짜 선택/플랫폼 컴포넌트 언어를 맞춘다. 사용자 자유 입력을 자동 번역하지 않는다.
- Manrope와 Noto Sans KR 파일 및 OFL 라이선스를 번들에 넣는다. 네트워크 폰트 다운로드를 요구하지 않고 한국어 폴백과 라이선스 화면을 제공한다.
- 공식 안내와 개인 과업의 표시를 분리한다. needsSchoolCheck의 표시 문구는 ‘학교 또는 기관’ 확인을 포함하므로 은행 지점 확인도 포괄한다.
- 작업 상세에는 적용 여부, 준비물, 순서, 주의, 완료 의미, 발행기관, 원문 제목, 확인일, 공식 링크가 있다. 확인일은 이후 정확성 보증이 아니다.
- 외부 브라우저 열기 성공은 안내 페이지 진입일 뿐 신청 완료가 아니다. LinkOpener 실패/예외 시 연결을 확인하거나 주소를 복사할 수 있다.
- 준비 안내·프로필·내 계획은 오프라인으로 읽고 편집한다. 외부 사이트의 네트워크·로그인·개인정보 정책은 해당 사이트의 경계다.
- 짧은 피드백은3초 SnackBar, 저장실패/복구는 지속 안내를 둔다. 작은 화면·큰 글씨·긴 내용·키보드·스크롤·뒤로가기는 별도 실제 QA 대상이며 이 문서 작성만으로 통과 처리하지 않는다.

## 6. guides.json 계약과 운영
상세 근거는 docs/research/CONTENT_EVIDENCE.md에 있다. 현재9개 작업은 단계별3개이며 일반 공식 안내와 기관 확인 필요 항목으로 구분된다.

| 필드 | 형식·현재 용도 |
|---|---|
| schemaVersion / checkedAt / contentLanguage | 콘텐츠팩 버전1, 확인일, ko/en 메타데이터 |
| guides[].id | 상태 records와 연결하는 안정적 고유 키. ID 변경은 기존 기록을 끊을 수 있어 마이그레이션 검토 |
| stage / category | before/arrival/semester와 탐색·아이콘 분류 |
| title / summary | {ko,en} 검수된 서비스용 짧은 설명 |
| audience.studentTypes | 적용 과정 목록. 학위/교환 수강 작업을 어학 과정 전체로 일반화하지 않음 |
| audience.stayIntent | all/over90. 개인 법적 자격의 확정이 아닌 안내 필터 |
| audience.arrival | 콘텐츠 관리용 대상 메타데이터. 현재 런타임은 stage를 사용 |
| prerequisiteIds | 현재 모두 빈 목록. 현재 앱은 이 값으로 과업을 잠그지 않음 |
| requiredItems / steps | {ko,en} 목록. 최종 제출서류의 개인별 완전성을 보증하지 않음 |
| completion | 과업을 완료로 표시할 수 있는 실제 상태의 설명. 공지 확인/준비/접수/승인을 혼합하지 않기 |
| source | title,publisher,HTTPS url,checkedAt. 확인한 원문과 출처를 연결 |
| verification | official-general / school-confirmation-required. 전자는 개인 승인 확인 아님 |
| caution | 기관/개인 조건·한계·다음 확인 경로 |
| officialDeadline | 현재 전부null. 런타임은 이 값으로 기한을 만들지 않음 |
| recurrence | 일부semester. 다시 검토할 필요의 메타데이터이며 자동 새학기 복제/체류연장 의무 생성 기능 아님 |
| keywords | 로컬 검색어. 실제 검색은 ko/en 제목·요약·단계 설명 등에 단어별 포함 조건을 적용 |

콘텐츠 변경 시 source·확인일·ko/en 요약·조건·완료 의미를 함께 갱신한다. 출처가 바뀌거나 지원 범위가 달라지면 삭제 대신 ID·사용자 기록 호환성을 먼저 검토한다. 학교별 콘텐츠 도입은 별도 팩·기관 ID·담당자 승인·갱신 책임을 추가하는 후속 작업이며, 현재 학교명 입력이 그 연동을 대신하지 않는다. 자료에 없는 비용·담당자·학교 마감·추가 서류를 생성하지 않는다.

## 7. 기술 선택과 대안
| Decision | 선택·이유 | 제외/재검토 조건 | 근거 |
|---|---|---|---|
| T-D01 | Flutter/Dart로 모바일+현재 데스크톱/웹 검토 경로를 공유 | 플랫폼별 기능·빌드는 실제 시험 범위를 별도 기록 | 사용자 명시 스택; 현재 pubspec |
| T-D02 | ChangeNotifier+직접 주입+한 Controller. 작고 로컬인 상태·테스트 대역에 충분 | 복잡한 병렬 데이터/여러 독립 도메인이 생기면 역할 분할·Riverpod 등 재검토 | Flutter는 UI/데이터 분리와 조건부 ChangeNotifier를 권고[T1] |
| T-D03 | 세 탭+Navigator route. 작은 명시적 흐름 | URL deep link·인증 redirect·복잡한라우팅 시 go_router 검토 | 공식 권장 go_router는 일반 권장, 제품 요구에 맞춰 조정[T1] |
| T-D04 | final값+copy-on-write. 코드 생성 없음 | 모델 규모/이관이 복잡하면 깊은불변화·코드생성 비용 비교 | 불변데이터·단방향흐름 원칙[T1]; 현재규모 |
| T-D05 | SharedPreferencesAsync+StateStore 대역 | 작은 비민감 데이터만. 원장·동시수정·대형첨부/보안 필요 시 SQLite/암호화/서버 등 검토 | 신규 Async API·캐시·중요데이터 한계[T2] |
| T-D06 | JSON 내장 ko/en 공식요약. 런타임 서버/AI 없음 | 학교팩/실시간갱신/생성AI는 권한·정확도·개인정보/비용을 검증한 뒤 | Product Brief·공식콘텐츠 범위 |
| T-D07 | url_launcher 외부 HTTPS+실패 fallback | 사이트 내용·지원상태를 앱이 보장하지 않음. mail/sms/자동전송 없음 | launchUrl과 실패 처리 권장[T3] |
| T-D08 | 로컬 일정·수정 가능한 목표일 | OS알림·백그라운드 전송은 이번 구현에 없음 | 추가권한/플랫폼QA/정확한기한 불충족 범위 제거 |
| T-D09 | 프로젝트에만 kotlin.incremental=false | 환경/플러그인 변경 뒤 증분캐시 문제 재현 여부를 확인하고 복원 여부 판단 | Kotlin 공식 비활성 옵션[T4]·실제 빌드실패 진단 |

이 결정들은 특정 패키지가 ‘최고’라거나 제품 효과가 검증됐다는 뜻이 아니다. 꼭 필요한 의존성은 flutter_localizations, shared_preferences^2.5.6, url_launcher^6.3.3이며 테스트에 flutter_test/integration_test와 flutter_lints^6.0.0을 쓴다. 실제 해석 버전은 pubspec.lock을 따른다. 별도 인증·분석·광고 SDK·API 키가 없다.

## 8. SDK·Android 빌드 환경 메모
- 대상 SDK: Flutter3.44.2 / Dart3.12.2. pubspec Dart SDK 제약은 ^3.12.2다.
- 프로젝트 명령은 C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat을 명시한다. 설치된 전역 FVM default3.24.5를 바꾸지 않았다.
- Windows에서 iOS 빌드를 검증했다고 주장하지 않는다. Android APK 생성과 Android 기기 실제 실행도 다른 검증이다.
- Android namespace/applicationId는 com.luen.wonmate. Java/JVM17 설정과 Flutter 관리 compile/target/min SDK를 사용한다.
- 메인이 전달한 첫 Android 빌드 실패 원인은 C: 프로젝트와 D: flutter_pub_cache의 서로 다른 드라이브 루트를 Kotlin 증분 경로 캐시가 상대화하지 못하는 문제였다. 해결은 android/gradle.properties에 kotlin.incremental=false를 두는 프로젝트 내부 설정이다. 전역 캐시·SDK를 옮기거나 전역 옵션을 바꾸지 않았다.
- Kotlin 공식 문서는 JVM 증분 컴파일을 이 옵션으로 끌 수 있으며 빌드 이후 증분 캐시가 무효화됨을 설명한다[T4]. 이 변경은 증분빌드 최적화를 끄는 것이며 제품의 데이터/화면 동작을 바꾸는 기능 수정은 아니다. 빌드 시간이 늘 수 있다.
- 메인으로부터 해당 수정 후 APK 약23.3MB 빌드 성공을 전달받았다. **이 문서 작성자는 그 빌드를 실행하지 않았으며, 최종 브랜드 패치 후 재빌드 결과·파일 크기·해시는 메인의 최종 검증/전달 기록에서 확정한다.**
- 현재 release buildType은 debug signingConfig를 사용한다. 로컬 검토용 산출물이며 상용 스토어 배포용 서명·계정·정책 검증을 완료한 빌드가 아니다. 실제 공개/배포는 수행 범위 밖이다.

명시 실행 예시(다른 버전 default를 변경하지 않음):
```powershell
& 'C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat' pub get
& 'C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat' analyze
& 'C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat' test
& 'C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat' build apk --release
```
이 예시는 재현 명령이며 이 문서에서 실행했다는 로그가 아니다.

## 9. 검증과 인수 경계
domain_test는 조건 필터·순서/진행률·상태취소·날짜/백업·실패쓰기/초기화 같은 규칙을, storage_test는 current/previous·지원하지 않는 스키마·삭제순서/실패를, widget/integration 테스트는 실제 폼·언어·화면이동·백업·원문실패/저장 흐름을 확인하는 연결점이다. 통합 테스트 코드는 테스트 전용 저장 키를 사용하고 실제 wonmate.state.v1 키를 읽거나 지우지 않도록 분리되어 있다. tests와 docs/validation의 실제 결과를 메인이 확정한다. 컴파일·가짜 저장소 시험은 실제 기기 저장·기관 접수·사용자 가치·대학의 지불의사 검증을 대신하지 않는다.

후속 개발자는 docs/product/REQUIREMENTS.md와 PRODUCT_BUSINESS_REVIEW.md의 Major 항목, 공식콘텐츠의 source/checkedAt, 현재 버전의 백업 JSON을 함께 본다. 새 스키마를 만들면 구버전 보호 동작과 명시적 마이그레이션·백업을 먼저 설계한다. 대학 연동이나 생성 AI를 붙일 때는 권한·자료 갱신·동의·기관의 최종 판단·개인정보/비용과 장애 경계를 다시 검토한다.

## 공식 기술 출처와 읽은 범위
모두2026-12-06 웹 본문 확인. 링크와 자체 요약만 보존했다.
- T1: [Flutter architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) — 권장사항의 적용조건, UI/데이터 분리, 단방향/불변 데이터, ChangeNotifier 조건부 선택, DI·라우팅·fake 테스트. 강제 인증 기준으로 해석하지 않았다.
- T2: [shared_preferences2.5.6](https://pub.dev/packages/shared_preferences) — 단순 key-value·중요데이터 저장 한계, Async의 캐시 미사용과 플랫폼 저장. 앱의 영구보존/암호화를 보증하는 자료가 아니다.
- T3: [url_launcher6.3.3](https://pub.dev/packages/url_launcher) — 외부 URL 처리, 플랫폼/앱 의존과 canLaunchUrl의 한계, launchUrl 실패 fallback. 링크 목적지 업무의 성공을 보증하지 않는다.
- T4: [Kotlin compilation and caches](https://kotlinlang.org/docs/gradle-compilation-and-caches.html) — 기본 증분컴파일, kotlin.incremental=false 옵션과 캐시 영향. 이번 앱의 구체적 Windows 경로 원인은 메인 진단 기록과 구분했다.
