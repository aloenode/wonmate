# WonMate

유학생이 한국 입국 준비와 초기 정착에 필요한 다음 행동을 찾고, 공식 안내와 개인 계획을 연결하는 서비스입니다.

## 저장소 구성

| 경로 | 내용 |
|---|---|
| lib/ | Flutter 앱 소스 |
| assets/ | 한국어·영어 안내 콘텐츠, 브랜드, 폰트와 라이선스 |
| test/, integration_test/ | 기존 단위·화면·저장 흐름 검증 |
| android/, web/, windows/ | 플랫폼 프로젝트 |
| docs/ | 조사, 사업, 요구사항, 설계, 검토·검증 기록 |
| presentations/service-introduction/ | 서비스 소개 발표 편집 원본과 HTML·PDF |

## 앱 실행

Flutter **3.44.2**, Dart **3.12.2** 기준입니다. .fvmrc와 pubspec.lock을 보존합니다.

~~~sh
flutter pub get
flutter run -d windows
# 또는
flutter run -d chrome
~~~

~~~sh
flutter analyze
flutter test
flutter test integration_test/planner_flow_test.dart -d windows
flutter build windows --release
flutter build web --release --no-web-resources-cdn
flutter build apk --release --target-platform android-arm64
~~~

검증 시점과 실행 범위는 [검증 기록](docs/validation/TEST_REPORT.md)에 있습니다. 이번 저장소 정리에서 앱 테스트나 플랫폼 빌드를 다시 실행하지 않았습니다. 생성된 APK·실행 파일·빌드 캐시는 Git에 포함하지 않으며 위 명령으로 다시 생성합니다. 이전 로컬 전달 기록은 [2026-12-06 기록](docs/APP_DELIVERY_20261206.md)을 참고합니다.

## 서비스 소개 발표

[발표 안내](presentations/service-introduction/README.md)에서 편집·실행 방법을 확인합니다. 본편 25장이며, HTML 단일 파일로 오프라인 실행하고 같은 HTML에서 PDF를 출력합니다.

## 주요 문서

- [제품 정의](docs/project/PRODUCT_BRIEF.md)
- [사업모델](docs/business/BUSINESS.md)
- [조사 근거](docs/research/RESEARCH.md)
- [최종 제품 리뷰](docs/FINAL_REVIEW.md)
- [인수인계](docs/HANDOFF.md)

제공 자료의 권리와 폰트·패키지 라이선스는 해당 자산 및 출처 기록을 따릅니다. 실제 이용자의 기록·인증정보·원본 대화는 이 저장소에 포함하지 않습니다.
