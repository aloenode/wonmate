from pathlib import Path
from html import escape as E
import base64, json, re, hashlib

ROOT=Path(__file__).resolve().parent
AS=ROOT/'assets'
OUT=ROOT/'output'
OUT.mkdir(exist_ok=True)
(ROOT/'build').mkdir(exist_ok=True)
INK='#183E3A'; GREEN='#17685B'; MINT='#DCEFE4'; PAPER='#FAFBF7'; MUTED='#536D65'; LINE='#C8D8CF'; YELLOW='#EFD785'
def uri(name):
    p=AS/name
    mime='image/svg+xml' if p.suffix=='.svg' else 'image/png'
    return 'data:'+mime+';base64,'+base64.b64encode(p.read_bytes()).decode()
def img(name,cls='',style='',alt=''):
    return f'<img class="{cls}" style="{style}" src="{uri(name)}" alt="{E(alt)}">'
def txt(x,y,s,size=30,fill=INK,weight=500,anchor='start'):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" font-weight="{weight}" text-anchor="{anchor}">{E(s)}</text>'
def lines(x,y,ss,size=28,fill=MUTED,gap=45,weight=400,anchor='start'):
    return ''.join(txt(x,y+i*gap,s,size,fill,weight,anchor) for i,s in enumerate(ss))
def rect(x,y,w,h,fill=MINT,r=0,stroke='none',sw=2):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'
def circ(x,y,r,fill=MINT,stroke='none',sw=2):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'
def line(x1,y1,x2,y2,color=LINE,w=3,dash=''):
    return f'<path d="M{x1} {y1}L{x2} {y2}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-dasharray="{dash}"/>'
def arrow(x1,y1,x2,y2,color=GREEN,w=4):
    return line(x1,y1,x2,y2,color,w)+f'<path d="M{x2-13} {y2-9}L{x2} {y2}L{x2-13} {y2+9}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
ICONS={
 'doc':'<path d="M20 6H54L70 22V82H20Z M54 6V24H70 M31 39H59 M31 52H59 M31 65H51"/>',
 'school':'<path d="M8 34L44 11L80 34Z M17 37V75H72V37 M9 80H80 M28 43V68 M44 43V68 M60 43V68"/>',
 'bank':'<path d="M7 29L44 9L81 29Z M15 34V73 M34 34V73 M54 34V73 M73 34V73 M9 79H80"/>',
 'phone':'<rect x="24" y="4" width="42" height="80" rx="9"/><path d="M36 14H54 M42 73H48"/>',
 'search':'<circle cx="36" cy="35" r="23"/><path d="M53 53L79 79"/>',
 'chat':'<path d="M9 10H80V61H45L23 80V61H9Z M23 28H65 M23 42H53"/>',
 'calendar':'<rect x="9" y="17" width="71" height="64" rx="6"/><path d="M25 6V28 M64 6V28 M10 37H79 M24 51H35 M51 51H63 M24 66H35"/>',
 'check':'<path d="M16 45L35 64L74 22"/>',
 'list':'<path d="M30 21H79 M30 45H79 M30 69H79 M7 20L13 26L23 12 M7 44L13 50L23 36 M7 68L13 74L23 60"/>',
 'person':'<circle cx="44" cy="22" r="15"/><path d="M14 82V68C14 43 74 43 74 68V82 M30 82V63 M58 82V63"/>',
 'people':'<circle cx="32" cy="23" r="14"/><path d="M7 79V65C7 44 57 44 57 65V79 M60 11C79 10 83 38 66 40 M67 50C83 52 84 66 84 79"/>',
 'globe':'<circle cx="44" cy="44" r="37"/><ellipse cx="44" cy="44" rx="16" ry="37"/><path d="M8 44H80 M15 23H73 M15 65H73"/>',
 'link':'<path d="M35 58L24 69C7 86-8 61 8 47L29 26C39 16 52 17 60 25 M54 32L65 21C82 4 98 29 82 43L60 65C50 75 38 73 30 65 M29 59L62 28"/>',
 'shield':'<path d="M44 6L78 20V43C78 65 59 80 44 86C29 80 10 65 10 43V20Z M26 44L39 57L65 31"/>',
 'book':'<path d="M44 21C29 8 17 9 5 13V74C22 68 32 72 44 82C56 72 68 68 83 74V13C70 9 57 8 44 21Z M44 21V82"/>',
 'flag':'<path d="M18 85V6 M20 10C42-3 57 25 79 10V49C58 64 42 35 20 49"/>',
 'refresh':'<path d="M73 25C55-2 17 6 10 34 M9 15V37H31 M16 63C34 90 72 82 79 54 M80 73V51H58"/>',
 'coins':'<ellipse cx="44" cy="20" rx="32" ry="13"/><path d="M12 20V40C12 58 76 58 76 40V20 M12 40V62C12 81 76 81 76 62V40 M12 60V76C12 93 76 93 76 76V60"/>',
 'mail':'<rect x="7" y="15" width="76" height="59" rx="5"/><path d="M9 20L45 48L81 20"/>',
 'home':'<path d="M4 41L44 7L84 41 M14 37V83H74V37 M34 83V56H54V83"/>',
 'health':'<path d="M44 7L77 19V44C77 63 59 78 44 85C29 78 11 63 11 44V19Z M44 26V63 M26 44H62"/>',
 'spark':'<path d="M44 4L54 32L84 44L54 55L44 85L33 55L4 44L33 33Z"/>'
}
def icon(kind,x,y,size=80,color=GREEN):
    return f'<g transform="translate({x} {y}) scale({size/88})" fill="none" stroke="{color}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">{ICONS.get(kind,ICONS["doc"])}</g>'
def node(x,y,kind,title,desc=(),color=GREEN,r=68):
    return circ(x,y,r,MINT)+icon(kind,x-37,y-37,74,color)+txt(x,y+116,title,32,INK,650,'middle')+lines(x,y+165,desc,25,MUTED,40,400,'middle')
def svg(body):
    return f'<div class="stage"><svg viewBox="0 0 1408 560" role="img">{body}</svg></div>'
MARK='<svg viewBox="0 0 108 108" aria-hidden="true"><rect width="108" height="108" rx="26" fill="#17685B"/><path d="M34 72V45H74M59 30L74 45L59 60" fill="none" stroke="#FAFBF7" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/></svg>'
SL=[]
def add(title,body,subtitle='',source='',notes='',cls=''):
    n=len(SL)+1
    footer=f'<footer class="footer"><span class="source">{E(source)}</span><span class="brand">{MARK}<span>WonMate</span></span><span class="pagenum">{n:02}</span></footer>'
    head=f'<header class="head"><h2>{E(title)}</h2>'+ (f'<p class="subtitle">{E(subtitle)}</p>' if subtitle else '')+'</header>' if title else ''
    SL.append({'title':title or 'WonMate','html':f'<section class="{cls}" data-slide="{n}" aria-label="{E(title or "WonMate")}">{head}{body}{footer}<aside class="notes">{notes}</aside></section>'})

# 01 — one visual subject; no agenda.
add('',img('hero.png','cover-art',alt='여행 가방을 들고 한국 대학으로 향하는 학생의 일러스트')+f'<div class="cover-mark">{MARK}</div><div class="cover-copy"><h1>WonMate</h1><p class="tagline">한국 생활의<br>다음 한 걸음</p><p class="deck-label">유학생 정착 서비스<br>Team LuWen</p></div>',notes='WonMate는 한국 입국 준비와 초기 정착에 필요한 다음 행동을 안내하는 서비스입니다. 오늘은 학생의 준비 경험과 학교와 함께 운영할 사업 방향을 소개합니다.')
# 02
add('',img('arrival.png','scene-image',alt='공항에 도착해 다음 길을 바라보는 학생의 일러스트')+'<div class="scene-shade"></div><div class="scene-copy"><h2>한국에 도착했습니다<br>이제 무엇부터<br>할까요?</h2><p>체류등록은 어디서?<br>은행에 갈 때는 무엇을 챙길까?</p></div>',notes='입국 직후에는 숙소와 학교 일정, 체류 준비, 생활 기반을 함께 챙겨야 합니다. 한 학생의 준비 여정을 따라가겠습니다. 이 학생은 이용 예시입니다.')
# 03
b=''
for x,y,k,t in [(80,40,'school','학교 공지'),(1030,25,'globe','기관 사이트'),(100,340,'chat','메신저'),(1020,340,'book','개인 메모')]:
    b+=rect(x,y,280,145,'#FFFFFF',18,LINE)+icon(k,x+24,y+24,65)+txt(x+110,y+66,t,30)+line(x+110,y+95,x+235,y+95,LINE,7)
b+=circ(700,268,108,MINT)+icon('person',646,214,108)+txt(700,430,'정보를 모으는 일도 학생의 몫',31,INK,650,'middle')
for x1,y1,x2,y2 in [(360,110,570,230),(1030,100,830,230),(380,405,570,305),(1020,410,830,305)]: b+=line(x1,y1,x2,y2,LINE,3,'8 10')
add('필요한 정보가 여러 곳에 흩어져 있습니다',svg(b),source='기존 인터뷰 응답과 공개 정보탐색 연구를 바탕으로 재구성',notes='공식 안내가 없는 것이 아니라, 학생이 여러 출처를 찾아 적용 조건과 순서를 스스로 연결해야 한다는 문제가 출발점입니다.')
# 04
add('이해한 뒤에도, 다음 순서가 막막합니다','<div class="quote"><span class="quote-symbol">“</span><blockquote>무슨 서류를 준비하고,<br>어디에 신청하고,<br>어떤 순서로 해야 할까?</blockquote><small>기존 인터뷰 응답의 요지 재구성</small></div>'+svg(icon('doc',1010,40,160)+txt(1090,267,'준비물',34,INK,650,'middle')+icon('flag',1010,330,160)),source='2026.11.10 공유된 5문항 응답 1세트',notes='응답자는 번역을 읽어도 서류, 장소, 순서를 확신하기 어렵다고 설명했습니다. 직접 인용문이 아닌 응답 취지의 재구성이며 전체 유학생의 빈도를 나타내지 않습니다.')
# 05
ratio=223191/307464
b=txt(0,160,'307,464',166,INK,800)+txt(8,225,'한국의 고등교육기관 외국 학생',31,MUTED)+txt(8,310,'전년 대비 21.3% 증가',35,GREEN,650)
for i in range(80):
    x=935+(i%10)*43;y=10+(i//10)*51
    b+=circ(x,y,12,GREEN if i<58 else '#B7D3C2')
b+=rect(8,391,774*ratio,26,GREEN,8)+rect(8+774*ratio,391,774*(1-ratio),26,'#B7D3C2',8)
b+=txt(8,464,'학위과정 223,191명',29,INK,600)+txt(8,508,'비학위과정 84,273명',29,MUTED)+txt(1115,474,'입국 준비부터 학기 생활까지',28,INK,600,'middle')
add('유학생 정착을 지원할 기회',svg(b),'2026년 고등교육기관 재적 기준',source='출처: 교육부 2026년 교육기본통계, 2026.08.26 발표',notes='외국 학생 수는 307,464명이며 학위과정 223,191명, 비학위과정 84,273명입니다. 이 수치는 재적 규모로, WonMate 이용자 수나 유료 시장 규모를 의미하지 않습니다. https://eiec.kdi.re.kr/policy/materialView.do?num=285801&pg=&pp=&topic=L')
# 06
b=rect(0,20,985,410,MINT,35)
stages=[(150,'doc','합격 후','입학 서류'),(485,'globe','입국 준비','비자와 거주지'),(820,'flag','초기 정착','체류와 생활 준비'),(1225,'calendar','첫 학기','학사와 지원 정보')]
b+=line(150,155,1225,155,LINE,8)
for x,k,t,d in stages: b+=circ(x,155,62,PAPER)+icon(k,x-34,121,68)+txt(x,300,t,33,INK,650,'middle')+txt(x,353,d,25,MUTED,400,'middle')
b+=txt(485,493,'처음에는 입국 준비와 초기 정착에 집중합니다',35,GREEN,650,'middle')
add('처음 한국 생활을 준비하는 유학생부터',svg(b),notes='초기 대상은 합격 후 입국 예정이거나 한국에 막 도착한 학생입니다. 모든 유학 생활을 한 번에 해결하기보다 필요한 준비의 시작점을 분명히 합니다.')
# 07
b=line(70,266,1326,266,LINE,9)
for x,k,t,d in [(100,'globe','입국','체류와 생활 준비'),(500,'calendar','학기 시작','등록과 학사 일정'),(900,'doc','지원 신청','장학금과 학교 지원'),(1300,'refresh','다음 학기','변경된 조건 확인')]:
    b+=circ(x,266,18,GREEN)+icon(k,x-45,62,90)+txt(x,371,t,34,INK,650,'middle')+txt(x,423,d,25,MUTED,400,'middle')
b+=txt(704,535,'필요한 시점마다, 하던 준비를 이어가는 경험',34,GREEN,600,'middle')
add('준비는 한 번으로 끝나지 않습니다',svg(b),notes='재사용은 매일 접속하는 습관보다 입국과 학기 전환, 지원 신청 같은 필요 시점에서 살펴봅니다. 실제 재사용의 정도는 학교 적용 과정에서 확인합니다.')
# 08
b=''
for x,k,t,d in [(135,'search','검색','어디에 있을까?'),(515,'globe','번역','무슨 뜻일까?'),(895,'chat','도움 요청','내 경우는 어떨까?')]:
    b+=node(x,150,k,t,[d],r=65)
    if x<895:b+=arrow(x+110,150,x+260,150,LINE)
b+=line(1060,50,1060,440,LINE,3,'8 9')+circ(1232,150,78,MINT)+txt(1232,176,'?',90,GREEN,600,'middle')+txt(1232,300,'다음 행동',34,INK,650,'middle')+txt(1232,351,'진행 연결',27,MUTED,400,'middle')
b+=txt(0,512,'찾은 정보를 내 준비 순서로 연결해야 합니다',36,GREEN,650)
add('기존 방법을 쓰면서도 남는 빈틈',svg(b),notes='공식 포털, 번역기와 지인은 각각 역할이 있습니다. WonMate는 이 출처들을 대체한다고 주장하지 않고 준비와 개인 진행을 연결하는 역할을 제안합니다.')
# 09
b=rect(0,30,1408,120,MINT,24)+icon('list',38,51,75)+txt(145,84,'학생의 준비 여정',36,INK,650)+txt(145,126,'개인에게 필요한 절차를 순서대로',27,MUTED)
b+=rect(0,286,1408,120,MINT,24)+icon('school',38,307,75)+txt(145,340,'대학의 지원 운영',36,INK,650)+txt(145,382,'학생 지원을 학교의 업무와 연결',27,MUTED)
b+=txt(973,85,'Expatrio / StudyBuddy',29,INK,650,'middle')+txt(973,127,'개인별 유학 준비 계획',25,MUTED,400,'middle')
b+=txt(890,343,'Enroly',30,INK,650,'middle')+txt(890,385,'서류와 준비 과정 관리',24,MUTED,400,'middle')+txt(1235,343,'Unibuddy',30,INK,650,'middle')+txt(1235,385,'대학 구독 운영',24,MUTED,400,'middle')
b+=txt(0,505,'개인의 준비와 기관의 운영을 함께 보는 접근',35,GREEN,650)
add('해외 사례에서 찾은 사업의 실마리',svg(b),source='공식 서비스 소개 및 Royal Holloway·UCL 공개 자료',notes='Expatrio는 준비 여정, Enroly는 학생과 대학의 절차 관리, Unibuddy는 대학 구독 운영을 참고했습니다. 국내 도입 실적으로 환산하지 않습니다. https://www.expatrio.com/sb/ https://venue.royalholloway.ac.uk/studying-here/international-students/visas-and-immigration/before-you-arrive/enroly-cas-shield/ https://www.ucl.ac.uk/research-innovation/case-studies/2026/feb/ucl-backed-company-helps-millions-students-choose-best-university-them')
# 10
b=rect(450,5,510,465,GREEN,45)+circ(705,160,76,'#FAFBF7')+icon('flag',663,118,84)+txt(705,300,'WonMate',62,PAPER,750,'middle')+txt(705,364,'내 상황에 맞는 다음 준비',30,PAPER,500,'middle')
for x,y,k,t in [(100,110,'doc','공식 안내'),(1220,110,'list','준비 순서'),(100,375,'person','내 상황'),(1220,375,'calendar','개인 계획')]:
    b+=icon(k,x-38,y-38,76)+txt(x,y+86,t,30,INK,600,'middle')
    if x<450:b+=arrow(x+100,y,420,y,LINE)
    else:b+=arrow(990,y,x-100,y,LINE)
add('흩어진 준비를 하나의 여정으로',svg(b),'한국 생활의 다음 행동을 안내하는 정착 서비스',notes='현재 상황을 시작점으로 필요한 준비와 공식 근거를 보여주고, 학생이 자신의 진행을 이어갈 수 있게 합니다.')
# 11
b=''
flow=[('person','내 상황'),('list','지금 할 일'),('book','준비와 근거'),('flag','실제 행동'),('check','기록과 다음 일')]
for i,(k,t) in enumerate(flow):
    x=110+i*296;b+=node(x,210,k,t,r=63)
    if i<4:b+=arrow(x+93,210,x+204,210,LINE)
b+=rect(846,365,230,65,MINT,12)+txt(961,408,'공식 기관에서',25,GREEN,600,'middle')
b+=txt(0,510,'학생의 준비와 실제 생활 사이를 이어 줍니다',35,GREEN,650)
add('내 상황에서 다음 행동까지',svg(b),notes='앱에서 준비를 확인한 뒤 실제 신청과 방문은 공식 기관 경로에서 진행합니다. 학생이 행동을 마치면 자신의 기록을 남기고 다음 과업으로 이동합니다.')
# 12
add('입국한 학생이, 지금 할 일을 찾습니다','<div class="phone-backdrop"></div><div class="scenario-copy"><div class="step">이용 예시 1 / 한국에 막 도착한 학생</div><h3>지금 내게 필요한<br>준비부터 확인합니다</h3><p class="cue">현재 단계에 맞는 할 일을 보고<br>체류등록 준비를 시작합니다</p></div><div class="phone phone-home">'+img('09-next-ko.png',alt='WonMate 한국어 다음 할 일 화면')+'</div>',notes='한국에 막 도착한 학생의 이용 예시입니다. 질문을 먼저 작성하지 않아도 현재 단계에 맞는 준비 과업을 열 수 있습니다. 화면은 WonMate의 실제 실행 화면입니다.')
# 13
add('무엇을 준비하고 어디서 확인할지 압니다','<div class="scenario-copy"><div class="step">이용 예시 2 / 체류등록 준비</div><h3>준비사항을 읽고<br>공식 안내로 확인합니다</h3><p class="cue">준비할 것과 진행 순서를 보고<br>나에게 적용되는 조건을 확인합니다</p></div><div class="crop crop-prep">'+img('03-guide-detail-en.png',alt='실제 상세 화면의 준비사항과 진행 순서 확대')+'</div><div class="crop crop-source">'+img('05-source-and-record-en.png',alt='실제 상세 화면의 공식 출처 영역 확대')+'</div><span class="crop-label" style="left:807px;top:191px">준비사항과 진행 순서</span><span class="crop-label" style="left:904px;top:555px">공식 출처</span>',notes='같은 체류등록 준비 과업에서 준비사항과 진행 순서, 원문 출처를 확인합니다. 실제 화면의 해당 영역을 확대했습니다. 개인에게 적용되는 자격과 세부 조건은 공식 안내와 학교에서 확인합니다.')
# 14
add('준비를 기록하고 다음 일을 이어갑니다','<div class="phone-backdrop"></div><div class="scenario-copy" style="width:500px"><div class="step">이용 예시 3 / 나만의 준비 기록</div><h3>방문 전 질문을 적고<br>하던 준비를 이어갑니다</h3><p class="cue">메모와 내 목표일을 남겨<br>다음 준비 때 다시 확인합니다</p></div><div class="phone phone-plan">'+img('07-plan-offline-en.png',alt='WonMate 내 계획 화면')+'</div><div class="phone phone-edit">'+img('06-restored-note-en.png',alt='WonMate 개인 메모 편집 화면')+'</div>',notes='학교에 가져갈 질문을 적고 개인 계획을 저장합니다. 목표일은 학생의 준비 일정이며 공식 마감은 별도로 확인합니다. 진행 기록은 본인의 행동 기록입니다.')
# 15
b=txt(0,45,'지금의 준비',32,MUTED,500)+txt(825,45,'WonMate와 함께',32,INK,700)
for i,(k,t) in enumerate([('search','정보를 찾고'),('globe','내용을 이해하고'),('chat','다시 물어보고')]):
    y=130+i*118;b+=icon(k,15,y-35,62)+txt(111,y+8,t,32,MUTED,500)
b+=arrow(480,260,725,260,GREEN,6)
b+=rect(825,100,581,345,MINT,25)+icon('list',862,143,100)+txt(1005,180,'지금 할 일 확인',36,INK,650)+icon('check',862,289,100)+txt(1005,328,'준비와 기록 이어가기',36,INK,650)
b+=txt(0,525,'찾은 정보가 다음 행동으로 이어지는 경험',35,GREEN,650)
add('사용자가 얻는 변화',svg(b),notes='이 비교는 서비스가 제안하는 경험입니다. 실제 시간 절감이나 완료율 개선 수치를 제시하는 장표는 아닙니다. 학생의 정확한 다음 행동을 관찰해 가치를 확인합니다.')
# 16
b=circ(230,200,110,MINT)+icon('person',173,143,114)+circ(1175,200,110,MINT)+icon('school',1118,143,114)+rect(540,118,330,165,GREEN,25)+txt(705,218,'WonMate',56,PAPER,750,'middle')+arrow(385,200,510,200)+arrow(900,200,1025,200)
b+=txt(230,375,'학생',38,INK,700,'middle')+lines(230,435,['다음 준비를 이해하고','개인 진행을 이어가기'],28,MUTED,47,400,'middle')
b+=txt(1175,375,'대학',38,INK,700,'middle')+lines(1175,435,['다국어 안내를 재사용하고','반복 안내를 체계화하기'],28,MUTED,47,400,'middle')
add('학생의 준비와 대학의 안내를 연결합니다',svg(b),notes='학생에게는 상황에 맞는 다음 행동을, 대학에는 확인된 다국어 안내를 재사용하는 운영 방향을 제안합니다. 문의와 업무 부담이 어떻게 달라지는지는 학교 적용에서 살펴볼 항목입니다.')
# 17
b=''
for i,(k,t,d) in enumerate([('flag','다음 행동부터','무엇부터 할지 먼저 보여줍니다'),('shield','출처와 조건까지','원문과 적용 조건을 함께 봅니다'),('refresh','하던 준비를 이어서','개인 기록을 다음 과업에 연결합니다')]):
    y=65+i*170;b+=icon(k,15,y-10,100)+txt(170,y+25,t,39,INK,700)+txt(170,y+81,d,28,MUTED)+line(170,y+120,1400,y+120,LINE,2)
add('WonMate를 선택할 이유',svg(b),notes='이 세 가지는 WonMate의 설계 선택입니다. 다른 모든 서비스에 이 기능이 없다는 의미나 검증된 독점 경쟁우위라는 의미는 아닙니다.')
# 18
b=node(180,150,'school','대학',['콘텐츠 구축','학기 운영 계약'])+node(1210,150,'people','학생',['필수 안내 무료 이용'])
b+=rect(530,50,348,210,GREEN,25)+txt(704,129,'WonMate',52,PAPER,750,'middle')+txt(704,202,'안내와 준비 경험 제공',27,PAPER,400,'middle')
b+=arrow(310,150,495,150)+arrow(910,150,1085,150)
b+=rect(125,405,1140,102,MINT,18)+txt(695,468,'초기 콘텐츠 구축비  +  학기·연간 운영료',37,INK,650,'middle')
add('학교별 구축에서 학기 운영으로',svg(b),'학생의 접근성과 대학의 운영 가치를 함께 보는 사업모델',notes='초기 사업 제안은 대학별 콘텐츠 구성과 학기 운영 계약입니다. 공통화가 확인되면 구독 운영으로 이어갑니다. 이 장표는 사업모델 제안이며 기존 계약이나 매출을 나타내지 않습니다.')
# 19
b=node(140,185,'school','대학 협의',['안내 범위와 담당자'])+node(690,185,'mail','기존 안내 채널',['입학 이메일 / OT / 홈페이지'])+node(1255,185,'people','학생 이용',['필요한 시점에 접근'])+arrow(280,185,545,185)+arrow(835,185,1115,185)
b+=txt(704,507,'학생이 이미 접하는 안내에 WonMate를 연결하는 도입 전략',34,GREEN,650,'middle')
add('학생이 이미 받는 안내 경로에서 시작합니다',svg(b),notes='도입은 대학과 안내 범위, 검토 담당자, 배포 경로를 협의하는 방식으로 제안합니다. 공식 입학 이메일과 OT, 홈페이지의 이용 권한은 해당 대학과 합의합니다.')
# 20
b=''
for x,k,t,d in [(120,'doc','공식 자료','원문과 적용 조건'),(510,'school','학교 검토','대상과 예외 확인'),(900,'book','안내 제공','쉬운 다국어 콘텐츠'),(1290,'refresh','학기 갱신','변경사항 반영')]:
    b+=node(x,175,k,t,[d],r=65)
    if x<1290:b+=arrow(x+105,175,x+280,175,LINE)
b+=line(140,440,1290,440,GREEN,3)+txt(704,510,'출처와 검토 책임을 둔 콘텐츠 운영',35,GREEN,650,'middle')
add('학교별로 확인하고, 학기마다 갱신합니다',svg(b),'대학 도입 시 함께 구성할 운영 방식',notes='학교별 예외와 최신 안내는 자료의 승인자와 갱신 책임을 정해 관리하는 방향입니다. 대학 도입 시 구성할 운영 흐름을 설명합니다.')
# 21
b=rect(0,20,620,428,MINT,26)+icon('coins',45,65,110)+txt(195,128,'수익',47,INK,750)+txt(50,257,'학교별 초기 구축',36,INK,600)+txt(50,331,'학기·연간 운영',36,INK,600)
b+=rect(788,20,620,428,'#FFFFFF',26,LINE)+icon('book',835,65,110)+txt(986,128,'비용',47,INK,750)+lines(838,252,['콘텐츠 확인과 언어 검수','학교별 수정과 지원','서비스 유지와 도입'],31,MUTED,65)
b+=txt(704,526,'공통 콘텐츠를 재사용하며 학교별 운영 범위를 관리합니다',33,GREEN,650,'middle')
add('수익성은 학교별 운영비와 함께 봅니다',svg(b),notes='콘텐츠와 검수, 도입 지원의 노동이 운영비를 좌우합니다. 월 운영 시나리오는 보충자료에서 계산 예시로 제시합니다. 학교별 실제 범위에 맞춰 산정합니다.')
# 22
b=rect(16,20,1376,418,MINT,30)+icon('school',60,87,160)+txt(280,143,'한 학교에서 시작하는 시범 적용',48,INK,750)+txt(280,207,'학생과 담당자의 실제 과업을 함께 살펴봅니다',30,MUTED)
for x,k,t,d in [(280,'flag','학생의 다음 행동','준비사항을 정확히 찾는가'),(760,'refresh','담당자의 운영','반복 안내를 어떻게 바꾸는가'),(1205,'coins','도입의 지속성','다음 학기에도 운영할 이유가 있는가')]:
    b+=icon(k,x-35,280,70)+txt(x,407,t,29,INK,700,'middle')+txt(x,493,d,25,MUTED,400,'middle')
add('한 학교에서 시작하는 적용 제안',svg(b),notes='시범 적용에서는 학생의 올바른 다음 행동과 담당자의 자료 수정·반복 안내 과정을 함께 봅니다. 서비스 이용량과 실제 과업의 개선, 유료 운영 논의를 서로 다른 증거로 관리합니다.')
# 23
b=line(135,230,1260,230,LINE,9)
for i,(x,k,t,ds) in enumerate([(160,'person','개인의 준비',['지금 할 일과 공식 안내','개인 계획 이어가기']),(705,'school','학교별 정착 지원',['학교의 안내와 조건 반영','학기 운영과 검토 체계']),(1250,'people','여러 학교의 지원망',['공통 안내의 재사용','학교와 지역의 지원 경로'])]):
    b+=circ(x,230,83,GREEN if i==0 else MINT)+icon(k,x-43,187,86,PAPER if i==0 else GREEN)+txt(x,385,t,34,INK,700,'middle')+lines(x,443,ds,26,MUTED,45,400,'middle')
add('정착 지원을 학교별로 확장합니다',svg(b),'서비스 확장 전략',notes='개인의 준비 경험을 출발점으로 학교별 안내를 구성하고, 공통화 가능한 콘텐츠와 지원 경로를 여러 학교로 넓히는 전략입니다. 현재 제공하는 개인 준비 경험과 학교 도입 제안을 단계로 구분합니다.')
# 24
members=[('송형석','제품·기술 총괄',-70),('강지형','서비스 기획·운영',-487),('조령찬','홍보·이용자 모집',-905),('표상준','자료 정리·검증 지원',-1320)]
body='<div class="team-grid">'
for name,role,x in members:body+=f'<div class="member"><div class="portrait" style="background-position:{x}px -286px" role="img" aria-label="{name} 팀원 사진"></div><h3>{name}</h3><p>{role}</p></div>'
body+='</div>'
add('Team LuWen',body,notes='기존 팀 소개 자료의 구성원과 역할을 토대로 소개합니다. 개별 경력 기간과 산출물의 기여 비율은 별도로 주장하지 않습니다.')
# 25
add('',img('campus.png','scene-image',alt='유학생과 대학 지원 담당자가 함께 이야기하는 일러스트')+'<div class="scene-shade"></div><div class="closing-copy"><h2>한국 생활의<br>다음 한 걸음</h2><p>학생의 준비와 학교의 안내를<br>WonMate로 연결합니다</p><p style="font-size:24px;margin-top:40px;color:#17685B">Team LuWen</p></div>',notes='학생이 해야 할 일을 이해하고 실제 준비를 이어가도록 돕는 것이 WonMate의 목적입니다. 한 학교의 정착 여정부터 함께 구성하는 적용을 제안합니다.')
# Supporting material remains service-facing, without implementation narration.
add('참고 자료', '<div class="sources-grid">'+''.join(f'<div><h3>{E(t)}</h3><p>{E(d)}</p><a href="{url}" target="_blank" rel="noopener">{E(label)}</a></div>' for t,d,url,label in [
('시장 배경','교육부 2026년 교육기본통계, 고등교육기관 외국 학생','https://eiec.kdi.re.kr/policy/materialView.do?num=285801&pg=&pp=&topic=L','KDI 경제교육·정보센터 게시 자료'),
('정보 탐색 연구','윤정원, 외국인 유학생의 정착 단계별 정보추구 연구 초록','https://journal.kci.go.kr/kslis/archive/articleView?artiId=ART002814337','한국문헌정보학회'),
('학생과 대학의 절차 연결','Enroly CAS Shield 실제 학생 이용 안내','https://venue.royalholloway.ac.uk/studying-here/international-students/visas-and-immigration/before-you-arrive/enroly-cas-shield/','Royal Holloway'),
('대학 구독 선례','Unibuddy의 대학 구독과 학생 연결 모델','https://www.ucl.ac.uk/research-innovation/case-studies/2026/feb/ucl-backed-company-helps-millions-students-choose-best-university-them','UCL Research and innovation'),
('개인별 준비 여정','StudyBuddy 서비스 소개','https://www.expatrio.com/sb/','Expatrio'),
('사용자 문제 단서','2026.11.10 공유된 기존 5문항 응답 1세트. 응답의 취지를 재구성해 사용','https://journal.kci.go.kr/kbiblia/archive/articleView?artiId=ART002823344','추가 참고: 유학생 정보검색 실험 연구 초록')])+'</div>',cls='supporting',notes='연구는 지정 초록 범위, 해외 사례는 지정 공식 소개 범위를 참고했습니다. 인터뷰 응답과 공개 연구는 서로 다른 자료이며 표본과 적용 범위를 구분했습니다.')
b=txt(0,38,'기존 방법',30,INK,700)+txt(600,38,'도움이 되는 부분',30,INK,700)+txt(1050,38,'WonMate가 연결할 부분',30,INK,700)
for i,(a,c,d,k) in enumerate([('공식 포털','정책과 원문 확인','내 준비의 순서','globe'),('번역 도구','내용의 언어 이해','내 상황의 조건','book'),('지인과 학교 문의','개인별 질문 해결','질문과 진행 기록','chat'),('개인 메모와 달력','일정과 할 일 기록','안내와 준비의 연속성','calendar')]):
    y=130+i*112;b+=icon(k,5,y-35,62)+txt(95,y+4,a,29,INK,600)+txt(600,y+4,c,28,MUTED)+txt(1050,y+4,d,28,GREEN,600)+line(0,y+46,1408,y+46,LINE,2)
add('기존 방법과 WonMate의 역할',svg(b),cls='supporting',notes='각 방법의 장점을 유지하면서 준비와 진행을 이어주는 역할을 제안합니다. 개별 경쟁 제품 전체의 기능을 일괄 판정한 비교표는 아닙니다.')
b=txt(0,36,'기준 운영 시나리오',33,INK,700)+txt(1408,36,'월 기준 / 계산 예시',24,MUTED,400,'end')
for i,(t,n,d) in enumerate([('학교당 운영료','150만원','수익'),('공통 운영비','240만원','공통 유지·검수·도입'),('학교당 직접비','70만원','자료·지원·인프라')]):
    x=i*490;b+=txt(x,136,t,29,MUTED)+txt(x,242,n,69,INK,750)+txt(x,307,d,26,MUTED)
b+=rect(0,389,1408,126,MINT,20)+txt(40,448,'반복 운영 손익분기',32,INK,650)+txt(510,470,'3개 학교',65,GREEN,750)+txt(950,442,'신규 도입비를 24개월에 배분하면',25,MUTED)+txt(950,490,'4개 학교',35,INK,650)
add('운영 수익과 비용의 계산 예시',svg(b),'내부 가격·비용 가정에 따른 운영 시나리오',source='학교별 범위와 실제 운영시간에 따라 산정. 초기 상용화 비용·세금 등 별도',cls='supporting',notes='공통비 240만원과 학교당 직접비 70만원, 학교당 운영료 150만원을 놓고 계산한 내부 시나리오입니다. 3학교에서 월 매출과 비용이 각각 450만원입니다. 실제 견적이나 매출을 나타내지 않습니다. 신규 도입비 배분을 포함한 조건은 기존 사업 문서의 기준 계산을 따릅니다.')
b=''
for i,(t,d1,d2,k) in enumerate([('학생의 준비','다음 행동과 준비물의 정확성','추가 도움이 필요한 지점','flag'),('학교의 운영','반복 문의와 안내 수정의 과정','자료 검토와 갱신에 드는 시간','school'),('지속 운영','필요 시점의 재사용','학기 운영과 구매 조건','refresh')]):
    y=75+i*172;b+=icon(k,15,y-15,96)+txt(170,y+10,t,38,INK,700)+txt(650,y-3,d1,28,MUTED)+txt(650,y+48,d2,28,MUTED)+line(170,y+108,1400,y+108,LINE,2)
add('학교 적용에서 살펴볼 항목',svg(b),cls='supporting',notes='서비스를 열거나 완료 표시를 누른 횟수와 실제 준비의 정확성을 구분합니다. 적용 전후의 구체적인 과업과 담당자의 업무를 바탕으로 운영 지속성을 판단합니다.')

SL=SL[:25]
SL[9]['html']=SL[9]['html'].replace('class="" data-slide="10"','class="mint" data-slide="10"')
SL[16]['html']=SL[16]['html'].replace('class="" data-slide="17"','class="dark" data-slide="17"')
SL[12]['html']=SL[12]['html'].replace('left:904px;top:555px','left:904px;top:655px')
css=(ROOT/'deck.css').read_text(encoding='utf-8')
font=base64.b64encode((AS/'NotoSansKR.ttf').read_bytes()).decode()
css='@font-face{font-family:WonMateDeck;src:url(data:font/ttf;base64,'+font+') format("truetype");font-weight:100 900;font-display:block;}\n:root{--team:url("'+uri('team.png')+'");}\n'+css
reveal_css=(ROOT/'vendor/reveal.css').read_text(encoding='utf-8')
reveal_js=(ROOT/'vendor/reveal.js').read_text(encoding='utf-8').replace('</script','<\\/script')
notes_js=(ROOT/'vendor/notes.js').read_text(encoding='utf-8').replace('</script','<\\/script')
script='''
const reduced=window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const params=new URLSearchParams(location.search);
window.deckReady=Reveal.initialize({width:1600,height:900,margin:0,center:false,hash:true,transition:reduced?'none':'fade',transitionSpeed:'fast',backgroundTransition:'none',controls:true,progress:true,slideNumber:false,overview:true,keyboard:true,touch:true,disableLayout:false,view:'slide',pdfMaxPagesPerSlide:1,pdfSeparateFragments:false,showNotes:false,plugins:[RevealNotes]});
window.deckReady.then(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(i=>i.complete?Promise.resolve():new Promise(r=>{i.onload=r;i.onerror=r})));window.presentationReady=true;});
const panel=document.querySelector('.note-panel');
function updateNotes(){const s=Reveal.getCurrentSlide();panel.innerHTML=s?.querySelector('aside.notes')?.innerHTML||'';}
document.addEventListener('keydown',e=>{if(e.key.toLowerCase()==='n'&&!e.ctrlKey&&!e.metaKey){e.preventDefault();updateNotes();panel.classList.toggle('open');}if(e.key==='Escape')panel.classList.remove('open');});
Reveal.on('slidechanged',()=>{if(panel.classList.contains('open'))updateNotes();});
'''
html='<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="description" content="WonMate 유학생 정착 서비스 소개"><link rel="icon" href="data:,"><title>WonMate | 한국 생활의 다음 한 걸음</title><style>'+reveal_css+'\n'+css+'</style></head><body><div class="reveal"><div class="slides">'+''.join(x['html'] for x in SL)+'</div></div><button class="help" onclick="document.documentElement.requestFullscreen?.()" aria-label="전체 화면">전체 화면 F · 전체 보기 Esc · 발표 메모 N</button><div class="note-panel" role="region" aria-label="발표 메모"></div><script>'+reveal_js+'</script><script>'+notes_js+'</script><script>'+script+'</script></body></html>'
final=OUT/'WonMate_서비스소개.html'
license_note='\n<!-- Bundled software and font licenses\n'+(ROOT/'vendor/LICENSE').read_text(encoding='utf-8')+'\n'+(AS/'NotoSansKR-OFL.txt').read_text(encoding='utf-8')+'\n-->\n'
html=html.replace('</head>',license_note+'</head>')
final.write_text(html,encoding='utf-8')
(ROOT/'build/slide-text.json').write_text(json.dumps([{'slide':i+1,'title':s['title'],'text':re.sub('<[^>]+>',' ',s['html'])} for i,s in enumerate(SL)],ensure_ascii=False,indent=2),encoding='utf-8')
(ROOT/'build/slide-count.json').write_text(json.dumps({'main':25,'supporting':len(SL)-25,'total':len(SL),'revealVersion':json.loads((ROOT/'vendor/version.json').read_text())['version']},indent=2),encoding='utf-8')
print(json.dumps({'html':str(final),'slides':len(SL),'bytes':final.stat().st_size,'sha256':hashlib.sha256(final.read_bytes()).hexdigest()},ensure_ascii=False))
