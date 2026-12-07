# 인수인계 · 2026-12-06

## 현재 전달 상태

프로젝트는 `C:/Users/ekeke/.codex/visualizations/2026/12/04/01a23eee-fb25-7710-acd4-090cc8a4e717/wonmate`에 있다. 원래 `D:/working_dir/사업/[]진행중/wave_ai랩` 자료는 읽기만 하고 수정하지 않았다. 현재 쓰기 가능한 작업 경로에 독립 Flutter 프로젝트를 만들었다. Git 커밋·스토어 등록·외부기관 연락·결제·공개 배포는 하지 않았다.

검토 시작점은 [FINAL_REVIEW](FINAL_REVIEW.md), 실행 명령은 [README](../README.md). 소스·로컬 배포 파일·로그·스크린샷·기획·사업·편집 Figma 원본을 전달했다. 새 Figma는 `cREg6t7zCzZwepxfAQkD8Z`; 원래 디자인 파일은 수정하지 않았다.

## 이어받을 때 보존할 것

- Flutter 3.44.2 / Dart 3.12.2, `.fvmrc`, `pubspec.lock`. 전역 SDK default는 3.24.5 그대로다.
- 안내 고유 ID와 schemaVersion=1. 프로필 조건으로 숨겨진 records도 보존해야 한다.
- 기본 저장 키 `wonmate.state.v1`과 `.previous`. 새 스키마를 지원하지 않는 이전 앱은 조용히 과거 사본으로 되돌아가지 않게 한다.
- 테스트 키는 `wonmate.integration.20261206`. native integration은 이를 사용하므로 기본 사용자 데이터와 섞지 않는다.
- 백업 JSON은 일반 텍스트이며 메모 포함. 사용자 자료가 생긴 뒤에는 임의 초기화/시드 덮어쓰기/재채점하지 않는다.
- 공식 마감과 개인 목표일, 자기 완료와 기관 승인은 구분한다. 학교명 입력을 학교 연동으로 표시하지 않는다.
- Android `kotlin.incremental=false`는 서로 다른 C:/D: 드라이브 캐시 문제에 대한 국소 해결이다. 환경이 바뀌면 재현 여부로 판단한다.
- `release/Windows`는 EXE만 옮기지 말고 전체를 전달한다. Android는 ARM64/내부 검토용 debug-key 서명이다.

## 주요 문서와 실제 기준

| 문서 | 역할 |
|---|---|
| `project/REQUEST.md` | 사용자가 제공한 전체 작업 지시 |
| `project/PRODUCT_BRIEF.md` | 목적·확정 범위·AI/대학 연동 제외 판단 |
| `research/RESEARCH.md` | 국내 근거·해외 사례·반례·여정·가중 평가·실증 계획 |
| `research/CONTENT_EVIDENCE.md` | 일반 안내 9개 원문·읽은 범위·확인 조건 |
| `business/BUSINESS.md` | 대학 구축/운영 가설·세 비용 시나리오·획득·중단 기준 |
| `product/REQUIREMENTS.md` | 요구사항/코드 연결과 최종 검증 추적 |
| `design/DESIGN.md`, `design/SKILLS.md` | 레퍼런스·시스템·편집 원본·적용한 실제 지침 |
| `development/ARCHITECTURE.md` | UI/도메인/저장소·스키마·기술 선택과 공식 출처 |
| `reviews/PRODUCT_BUSINESS_REVIEW.md` | 수정 전 독립 검토. 종결 근거는 FINAL_REVIEW G |
| `validation/TEST_REPORT.md` | 실제 검사 범위/한계. 중간 예정 문구보다 이 결과가 최신 |

## 현 시점에 반복하지 않아도 되는 작업

최종 소스의 analyze, 전체 38개 테스트, Windows native integration, Windows/Web/Android 빌드가 통과했다. 새 코드/환경 변경·문제 재현 없이 전체 검사를 반복할 필요는 없다. 원본 자료에 있는 이전 완료/계획 표기나 독립 리뷰의 당시 ‘메인 확인 필요’를 새 미구현 항목으로 오해하지 말고 최종 결과를 대조한다.

새 공개 연구 3개 초록의 일반 지식은 `kb.py`로 공통 저장소에 저장·show 확인했다. ID `20261206T131001Z-688c249f2ecb4b7887e61859d5463c7b`. agent가 초안을 쓸 당시 ‘공유 저장하지 않음’이라고 적은 것은 당시 역할의 기록이다. 개인 메모/카카오톡 원문/이 프로젝트 결정은 공유하지 않았다.

## 남은 외부 검증과 다음 개발 조건

1. 실제 유학생 비교 관찰과 대학 담당자의 업무 표본. 신규 인터뷰/계약/지불 의사 자료는 없다. 실증 계획을 먼저 실행하고 기능 추가 여부를 판단한다.
2. 실제 한 학교의 승인된 자료·담당자·갱신 책임을 확보해야 학교팩을 만들 수 있다. 현재 일반 안내로 모든 대학의 최종 서류/기한을 보장할 수 없다.
3. Android 실기기·새 Windows PC 설치·OS 스크린리더·스토어 서명/정책은 출시 전 별도 시험한다. iOS는 Mac과 프로젝트 대상 설정이 필요하다.
4. 생성 AI는 아직 구현하지 않았다. 정확한 근거 연결·오답 평가·개인정보/동의·서버 키·비용·장애 처리 확인이 도입 조건이다.
5. 웹의 폴백 폰트 외부 요청/첫 로딩 의존과 비사용 CupertinoIcons 폰트 경고는 현재 알려진 제약이다. 웹 완전 오프라인 배포가 요구될 때 해당 자원과 캐싱/업데이트를 실제 확인한다.

## 빌드 재배포

README의 명시 SDK 명령으로 빌드한 뒤 각 `build/` 결과를 `release/`에 복사하고 `release/SHA256SUMS.json`을 갱신한다. 파일 생성 성공·빌드와 기기 실행·제품/사업 효과를 별도 기록한다. 자동 스토어 업로드나 공개 서버 배포 스크립트는 없다.


## Git 저장소 정리 · 2026-12-07

현재 관리 위치는 이 Git 저장소 루트다. 위 문서의 C: 경로는 최초 전달 당시의 역사적 위치다. 앱 소스와 문서는 루트에, 서비스 소개 발표는 presentations/service-introduction/에 정리한다. 앱 빌드 산출물과 사용자 기록은 추적하지 않는다. 원격: git@github.com-aloe:aloenode/wonmate.git.
