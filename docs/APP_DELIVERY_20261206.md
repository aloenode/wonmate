# WonMate 0.1.0

한국 유학생을 위한 공식 자료 기반 정착 계획 Flutter MVP. 상황에 맞는 다음 행동을 찾고, 준비물·절차·출처를 확인하고, 개인 일정과 실제 행동을 기록합니다. 한국어/영어, 공식 일반 안내 9개, 개인 할 일, 로컬 저장·백업을 제공합니다.

**먼저 읽기:** [최종 리뷰](FINAL_REVIEW.md) · [실행·테스트 결과](validation/TEST_REPORT.md) · [인수인계](HANDOFF.md) · [Figma 편집 원본](https://www.figma.com/design/cREg6t7zCzZwepxfAQkD8Z?node-id=4-264)

## 바로 실행

- Windows: `release/Windows/wonmate.exe`를 실행합니다. `Windows` 폴더 전체의 DLL과 `data`를 함께 유지하세요. 별도 설치 관리자·스토어 서명은 없습니다. 실행에 필요한 Microsoft Visual C++ 런타임이 없는 다른 PC는 별도 준비가 필요할 수 있습니다.
- Android: `release/Android/WonMate-0.1.0-arm64.apk`. ARM64 검토용 APK입니다. 기기로 옮겨 설치하거나 `adb install <APK 경로>`를 사용할 수 있습니다. 현재 Android 실기기/에뮬레이터 검증은 하지 않았습니다. 디버그 키로 서명한 release 빌드이므로 스토어 제출용이 아닙니다.
- Web: 아래 명령으로 **로컬에서** 열 수 있습니다. `index.html`을 파일로 직접 열지 마세요. 공개 배포는 하지 않았습니다.

```powershell
Set-Location '<프로젝트 경로>/release/Web'
python -m http.server 8771 --bind 127.0.0.1
# 브라우저에서 http://127.0.0.1:8771 열기
# 종료: 서버 터미널에서 Ctrl+C
```

처음에는 언어와 현재 단계를 선택하세요. 과정/체류기간은 미정으로 둘 수 있고 학교·입국일은 선택 사항입니다. 다음 작업 → 상세 근거 → 메모/개인 목표일 → 실제 행동 후 상태 기록 순서로 사용합니다. 설정에서 프로필 수정, 백업 보기·복원, 전체 삭제, 오픈소스 라이선스를 찾을 수 있습니다.

## 개발 환경과 명령

검증 SDK는 Flutter **3.44.2**, Dart **3.12.2**입니다. `.fvmrc`와 `pubspec.lock`을 보존하세요. 전역 FVM 기본 버전은 바꾸지 않았습니다. 아래는 이 PC의 명시 경로입니다. 다른 PC에서는 같은 버전 경로로 바꾸세요.

```powershell
$flutterExe = 'C:/Users/ekeke/fvm/versions/3.44.2/bin/flutter.bat'
Set-Location '<프로젝트 경로>'
& $flutterExe pub get
& $flutterExe run -d windows
# 또는: & $flutterExe run -d chrome
```

```powershell
& $flutterExe analyze
& $flutterExe test --reporter expanded
& $flutterExe test integration_test/planner_flow_test.dart -d windows --reporter expanded
& $flutterExe build windows --release
& $flutterExe build web --release --no-web-resources-cdn
& $flutterExe build apk --release --target-platform android-arm64
```

Windows 빌드에는 Visual Studio C++ 도구가, Android에는 설치된 SDK/JDK가 필요합니다. iOS 대상은 이 Windows 프로젝트에서 생성·빌드하지 않았습니다. Android의 `kotlin.incremental=false`는 현재 C: 프로젝트와 D: pub-cache 간 증분 캐시 오류를 해결하는 프로젝트 설정입니다. 전역 캐시 이동이나 라이선스 자동 동의는 하지 않았습니다.

## 구조

| 경로 | 내용 |
|---|---|
| `lib/domain/` | 프로필·안내·작업·백업 모델과 상태 변경 규칙 |
| `lib/data/state_store.dart` | 현재/이전 사본 저장, 복구와 버전 보호 |
| `lib/ui/` | 세 탭, 프로필, 상세, 편집, 설정과 공통 디자인 |
| `assets/data/guides.json` | 출처·확인일·조건·완료 의미가 있는 ko/en 일반 안내 |
| `test/`, `integration_test/` | 규칙·저장소·UI·Windows 실제 플러그인 테스트 |
| `docs/` | 조사·사업·요구사항·디자인·아키텍처·검증·최종 리뷰 |
| `release/` | 실행 파일, 라이선스, 파일별 SHA-256 목록 |

## 데이터와 구현 경계

프로필·작업·메모는 기기 안의 작은 비민감 계획 데이터로 저장합니다. 외부 계정·분석·AI API·결제·대학 연동은 없습니다. 여권·체류번호·계좌정보 등 민감 정보를 적지 마세요. 백업은 메모가 포함된 일반 JSON 텍스트이며 암호화하지 않습니다. 앱 삭제·브라우저 데이터 삭제·다른 포트/브라우저 사용 시 같은 계획이 자동 복원되지 않습니다. 보관이 필요하면 먼저 백업하세요.

완료는 학생 본인의 행동 기록이며 기관의 접수·허가 확인이 아닙니다. 목표일은 개인 계획이며 공식 마감 자동 계산 기능이 아닙니다. 내장 안내는 2026-12-06 확인한 일반 자료의 서비스용 요약이고 개인별 최종 행정 판단이나 공인 번역이 아닙니다. 학교별 공지·서류·기한은 학교/기관에서 다시 확인해야 합니다.

Native 앱은 내장 안내와 기록을 오프라인에서 사용합니다. 웹은 최초 파일 로딩에 로컬 서버가 필요하며 설치형 PWA/오프라인 재로딩을 구현하지 않았습니다. 현재 웹 엔진이 첫 로딩 때 Google Roboto 폴백 폰트를 요청하는 것이 관찰됐습니다. 번들 Manrope/Noto Sans KR과 구분하며 완전한 외부 요청 차단을 보장하지 않습니다. 공식 링크는 네트워크와 해당 사이트 정책을 따릅니다.

실제 사용자 효용·유지율·대학 지불 의사는 아직 검증 전입니다. 조사 근거와 검증 계획, 비용 가정은 최종 리뷰와 사업 문서에서 확인할 수 있습니다.
