# WonMate 서비스 소개 발표

본편 25장. 목차와 별도 참고자료 장표는 포함하지 않습니다.

- [Reveal.js HTML](output/WonMate_서비스소개.html)
- [동일 HTML 기반 PDF](output/WonMate.pdf)

HTML은 이미지·폰트·Reveal.js가 포함된 단일 파일입니다. Chrome 또는 Edge에서 파일을 직접 열어 오프라인으로 발표할 수 있습니다.

| 키 | 동작 |
|---|---|
| 방향키 | 앞뒤 이동 |
| F | 전체 화면 |
| Esc | 전체 보기 |
| N | 발표 메모 표시·숨기기 |

## 편집과 다시 출력

1. build_deck.py와 deck.css를 편집합니다. Python 표준 라이브러리만 사용합니다.
2. python build_deck.py로 HTML을 생성합니다.
3. Chromium에서 HTML을 ?print-pdf로 열어 가로 방향·여백 없음·배경 그래픽 포함으로 PDF를 저장합니다.

또는 Playwright가 준비된 환경에서 다음을 실행합니다.

~~~sh
npm install --no-save playwright
npx playwright install chromium
node export-pdf.cjs
~~~

build/는 검수용 임시 출력이므로 Git에서 제외합니다. output/의 확정 HTML·PDF는 추적합니다. 자산 출처·이미지 제작 프롬프트·라이선스·디자인 레퍼런스는 design/와 assets/에 기록합니다. VALIDATION.md는 제작 당시 검수 범위입니다.
