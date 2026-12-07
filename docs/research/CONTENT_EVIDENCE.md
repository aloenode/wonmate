# 공식 콘텐츠 근거와 적용 조건

확인일: 2026-12-06. 작성 범위: 입국 전·도착 직후·학기 중 작업 안내 9개와 한국어/영어 콘텐츠. 실제 기관 문의, 신청, 사용자 인터뷰를 수행하지 않았다.

## 적용 원칙

- `assets/data/guides.json`의 내용은 공식 안내를 바탕으로 작성한 서비스용 요약과 작업 제안이다. 공공기관 원문이거나 공인 번역이 아니다.
- `official-general`은 일반 안내의 출처를 확인했다는 뜻이며, 개인의 법적 자격·허가·승인을 검증했다는 뜻이 아니다.
- `school-confirmation-required`는 학교 또는 해당 기관의 개별 확인이 필요한 항목이다. 은행 항목에서는 방문 지점의 확인을 뜻한다.
- 대학이 미지정되어 있으므로 학교별 일정·연락처·서류를 만들어 넣지 않았다. 대학별 출처를 사용한 경우 일반화 가능한 작업 필요성의 사례로 한정했다.
- 모든 `officialDeadline`은 `null`이다. 법정 안내와 개인 계획일을 혼합하거나 입국일만으로 자동 기한을 생성하지 않는다.
- 완료는 학생이 실제로 수행한 작업의 자기 기록이다. 접수, 발급, 승인, 계약 성립을 앱이 검증한 것으로 표시하면 안 된다.
- `recurrence: semester`는 학기 변경 시 내용을 다시 살피는 제품 동작이다. 체류 연장을 매 학기 해야 한다거나 학기 시작일이 법정 만료일이라는 뜻이 아니다.
- 선행 작업 ID는 비워 두었다. 필수 선행이 확인되지 않은 업무를 임의로 잠그지 않는다.
- 과정·체류기간이 미정이면 미확인 상태를 유지한다. 특히 `stayIntent: over90`를 단기체류에 자동 적용하거나, 미확인을 등록 불필요로 바꾸지 않는다.
- 여권·체류카드·계좌번호 등의 실제 값이나 이미지는 이 데이터에 없으며 앱 입력 조건으로 요구하지 않는다.

## 출처 목록과 읽은 범위

| ID | 직접 확인한 공식 자료 | 범위·적용 한계 | 연결 작업 |
|---|---|---|---|
| C-S01 | [Study in Korea — Student Visa and Stay Status](https://www.studyinkorea.go.kr/en/plan/visaAndStay.do) | 과정별 비자·학교 발급 자료 안내. 개인 자격은 공관 확인. | admission-pack, student-visa |
| C-S02 | [Study in Korea — Living and Housing Information](https://www.studyinkorea.go.kr/eng/life/livingAndHousing.do) | 기숙사·교외 주거 확인. 학교별 조건은 미확인. | housing-plan |
| C-S03 | [Study in Korea — Residence Eligibility and Stay Duration](https://www.studyinkorea.go.kr/in/life/residenceAndStayInfo.do?tab=stay-extension) | 등록·연장 일반 안내. 예외와 개인 적용은 별도 확인. | residence-registration, stay-expiry |
| C-S04 | [경희대 — 2026 외국인 유학생 건강보험 제도 안내](https://isss.khu.ac.kr/globalcenter/user/bbs/BMSR00040/view.do?boardId=530389&menuNo=7900065) | 2026-03-12 게시, 공단 자료 안내. 체류자격별 차이만 반영, 금액·개인 적용일 자동 판정 제외. | health-coverage |
| C-S05 | [연세대 미래캠퍼스 — 은행 계좌개설 안내](https://ycms.yonsei.ac.kr/global/school.do?articleNo=75559&mode=view) | 2026-05-27의 특정 지점 사례. 다른 지점의 요구로 일반화하지 않음. | bank-preparation |
| C-S06 | [한라대 — 수업·수강신청 규정](https://www.halla.ac.kr/kr/207/subview.do) | 학적별 기간과 실제 신청 결과 확인의 필요성. 한라대 일정을 모든 학교에 적용하지 않음. | semester-plan |
| C-S07 | [Study in Korea — Scholarships](https://studyinkorea.go.kr/en/plan/scholarship.do) | 대학·운영기관별 공식 안내 확인 경로. 특정 장학의 개인 자격·선정은 판단하지 않음. | scholarship-check |

원문 HTML·첨부 PDF를 재배포하지 않고 링크와 자체 요약만 기록했다. 게시 날짜가 확인되지 않은 일반 페이지에는 임의 발행일을 붙이지 않았다. `checkedAt`은 이 콘텐츠의 문서 확인일이며 해당 날짜 이후에도 모든 정보가 정확하다는 보증이 아니다.

## 자료 간 불일치와 제외한 내용

1. [NHIS 외국인 영문 일반 안내](https://www.nhis.or.kr/english/wbheaa02900m01.do)에는 D-2/D-4 가입 유예가 2021-02-28까지라는 과거 문구가 남아 있다. 접속 성공을 최신성 보증으로 취급하지 않았고 개인 가입일·유예·면제 판정의 데이터로 사용하지 않았다. 2026년 대학의 공단 자료 안내와 비교했지만, 개인 상태는 NHIS에서 확인하도록 제한했다.
2. Hi Korea의 [등록 상세](https://www.hikorea.go.kr/info/InfoDatail.pt?CAT_SEQ=176&PARENT_ID=139), [연장 상세](https://www.hikorea.go.kr/info/InfoDatail.pt?CAT_SEQ=181&PARENT_ID=140)는 접근했으나 웹 추출에 일반 메뉴만 나타났다. 상세 본문을 읽었다고 기록하지 않았다. 앱에는 실제 본문이 확인된 C-S03을 근거로 연결했다.
3. 현재 입주 재고·기숙사 자리·은행 개설 가능 여부는 조사하지 않았다. 상용 상품을 추천하거나 계약·가입 가능한 것으로 표현하지 않았다.
4. 수강·장학 공고는 학교와 학적·과정에 따라 적용이 달라진다. 모든 언어과정에 학위과정 수강 안내를 노출하지 않도록 수강 작업의 `studentTypes`를 degree/exchange로 제한했다. 장학 작업은 대상 확인 자체이므로 전 과정에 보이되 eligibility를 확정하지 않는다.

## 콘텐츠 선정과 전체 흐름 검토

| 단계 | 작업 ID | 실제 종료 조건 | 개인화·기관 확인 |
|---|---|---|---|
| 입국 전 | admission-pack | 학교가 발급한 필요한 자료를 받아 보관 | 발급 방식·추가 자료는 학교 확인 |
| 입국 전 | student-visa | 공관 안내에 따라 접수 기록 보관 | 발급·입국 허가는 기관 판단 |
| 입국 전 | housing-plan | 거주지와 입주 방법 확인 | 직접 확인이 어려운 경우 학교에 확인 방법 문의 |
| 도착 직후 | residence-registration | 실제 접수 자기 기록, 발급은 별도 | 체류기간·자격·예외 미확인은 표시 유지 |
| 도착 직후 | health-coverage | 공단에서 적용·고지 상태 확인 | 가입·면제·보험료 자동 판정 제외 |
| 도착 직후 | bank-preparation | 방문 지점의 자료·방문 계획 확인 | 개설 승인·상품 추천 제외 |
| 학기 중 | semester-plan | 내 학적의 이번 학기 일정 기록 | 날짜·시스템은 해당 학교 확인 |
| 학기 중 | scholarship-check | 해당 공고 또는 현재 부재 확인 | 지원·선정과 공고 확인 상태 구분 |
| 학기 중 | stay-expiry | 본인 만료일·다음 절차 기록 | 재검토가 법정 연장 의무를 생성하지 않음 |

확정 데이터는 수치·법정일을 자유 생성하는 AI 응답 대신 공식 요약을 제공하는 초기 MVP 범위에 맞췄다. 앱이 생성형 AI를 연결하지 않는 경우 검색·안내 기능을 AI 상담으로 표시하면 안 된다.

## 수행한 검토와 수정

- 초기 `student-visa` 제목이 비자 확인에 머물렀으나 완료 조건은 실제 접수였다. 제품 리뷰 지적 후 `비자 준비·신청하기 / Prepare and apply for your visa`로 제목과 요약을 맞췄다.
- 입국 전 교외 주거의 현장 확인이 불가능할 수 있어 학교에 확인 방법을 문의하는 대안을 추가했다. 확인하지 않은 현지 대행자·보증 서비스를 생성하지 않았다.
- 원문을 확인한 일반 안내와 학교별 적용을 분리하고, 확인되지 않은 금액·최종 서류 목록·학교 기한은 제외했다.
- JSON 구조 확인 통과: 고유 작업 9개, 단계별 3개, 학위·교환 과정 9개/어학 과정 8개 적용, 선행 ID 참조, ko/en 비어 있지 않음, HTTPS 출처, 확인일, 공식 기한 null. 이 확인은 문서 정확성이나 기관 처리 성공의 실환경 검증이 아니다.

## 후속 운영 조건

콘텐츠 운영자는 변경된 자료를 검토하고 source/checkedAt/요약을 함께 수정해야 한다. 개인별 법적 판단이나 실제 제출 결과 검증은 외부 기관·학교와의 협력 없이는 제공하지 않는다. 학교 선정 뒤 해당 학교의 원문으로 교체하고 그 학교 담당자의 내용 검토를 받는 것이 다음 검증 범위다.
