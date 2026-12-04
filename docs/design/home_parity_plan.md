# Todoquest 홈 시각 패리티 계획 (실전 3단계)

일시: 2026-12-04 22:25 KST (Asia/Seoul)  
대상 커밋: `1449176b` (main) — 배포 성공  
비교 기준: Figma 「홈 예1」·「투두 전체 (스크롤)」, 스펙 `docs/design/home_visual_spec.md`  
일시 정지된 **실전 2-3단계 프롬프트는 이어서 쓰지 마세요.** 아래 3-1 ~ 3-12로 나눠 진행합니다.

---

## 0. 현재 배포 / 코드 상태

| 항목 | 내용 |
|---|---|
| 최신 커밋 | `1449176b` — 2026-12-04 22:08 KST — **홈 헤더를 섬 이름으로 바꾸고 islandName 저장 추가** |
| 직전 커밋 | `9e9892fd` — 2026-12-04 21:49 KST — **실전 2단계: 홈 섬 장면과 상단 업무 영역, 웹 모바일 프레임** |
| 그 앞 | `86c75ac8` 실전 1-2단계, `4ed55470` 린트, `1c16b9fa` 실전 1단계 |
| Actions | `Deploy Flutter Web` **성공** — `1449176b` 22:10 KST, `9e9892fd` 21:53 KST |
| 라이브 | https://hwanho96-oss.github.io/todoquest/ |
| 실전 2단계 | **이미 반영·배포됨** (섬 장면, 상단 PageView 루틴/분석 + 닷, 핸들 펼침, MobileFrame, 나무 + FAB, 픽셀 탭 아이콘) |
| 섬 이름 추가분 | **이미 반영·배포됨** (`islandName` prefs, 기본값은 l10n `defaultIslandName` 텍스트 「Todoquest」) |

데스크탑(1280×800)에서 MobileFrame(가운데 약 430폭, 바깥은 어두운 배경)은 시안 패리티와 별개로 **이미 정상**입니다. `lib/widgets/mobile_frame.dart`는 이후 단계에서 건드리지 않습니다.

### 스크린샷 (이 폴더)

| 파일 | 내용 |
|---|---|
| `web_now_mobile.png` | 라이브, 402×874 @2x, 브라우저 기본(en). 헤더가 「Adventure day 1」 |
| `web_now_mobile_ko.png` | 같은 뷰, `ko-KR`. 「모험 1일째」, 탭/루틴만 한글. 샘플 할 일 제목은 영어 더미 그대로 |
| `web_now_desktop.png` | 1280×800 @2x, MobileFrame 확인 |
| `web_now_expanded.png` | 핸들 탭으로 펼친 상태 (한국어 로케일). 헤더가 남고, 시트가 전체화면이 아님 |
| `compare_home.png` | 왼쪽 웹(ko) / 오른쪽 Figma 홈 예1 |
| `compare_expanded.png` | 왼쪽 웹 펼침 / 오른쪽 Figma 투두 전체 |
| `ref_home_ye1.png`, `ref_todo_full.png` | Figma 원본 캡처 |

펼침 동작 자체는 살아 있습니다(핸들 탭/아래로 드래그). 다만 시각이 시안과 다릅니다.

---

## 1. 차이 요약 (웹 지금 vs 시안)

시안에 있는데 지금 없거나 많이 다른 것:

1. **헤더** — 기본 상태가 흰 sans-serif 텍스트 「Todoquest」. 시안은 픽셀 워드마크 이미지(`logo_todoquest_wordmark.png`, 체크 없음). 커스텀 섬 이름일 때만 텍스트. 모험 N일째·골드 숫자는 시안이 Pretendard SemiBold 10 / `#4E4A71`, 지금은 흰 caption.
2. **손잡이** — 지금 위치는 큰 패널 **맨 아래**. 시안 접힘: 헤더 바로 아래 (y≈108, 134×5, 검정 50%, radius 3). 펼침: 시트 하단 (177×5).
3. **할 일 영역(접힘)** — 지금: 둥근 큰 상자 하나 안에 미완료 4행이 납작한 리스트, 높이 ≈ 남은 화면의 34%(너무 큼), 아래 「루틴」 라벨 + 닷 2개. 시안: 개별 유리 카드 2장(미완료 밝은 카드 + 완료 어두운 카드), 카드 간격 6px, 큰 상자 없음, 「루틴」 라벨 없음, 닷은 카드 아래 중앙.
4. **할 일 카드** — 메모 줄 없음, `+10` 리워드 필 없음, 체크가 시안 미완료(회색 칸)와 다름(`icon_check_off` 흰 칸에 가까움). 완료 행에 취소선(시안에는 없음). 유리(Glass, `#25363C` 20%/70% + 블러) 없음. radius 12 vs 시안 20.
5. **페이지 닷** — 스타일이 다름(활성/비활성 모두 단색 점, 6px, 갭 4). 시안은 8px, 갭 8, 활성 흰 100%, 비활성 흰 25% + 흰 90% 1.2px 스트로크. 시안은 닷이 **3개**, 앱은 PageView **2페이지**(루틴/분석) — 아래 애매한 점 참고.
6. **챕터 필** — 없음. 시안: 「챕터1 1/6 에피소드」.
7. **섬/캐릭터 배치** — 일행 이미지는 쓰이지만 섬이 더 작고 아래쪽에 붙음. 시안 비율(섬 376×310 at y=377, 일행 245×247 at y≈402)과 다름.
8. **이름표·말풍선** — 없음 (성희 Lv.100, 화노 Lv.1000, 버백이 Lv.1 / 「좋아, 하나 더!」, 「냐!」).
9. **기억 조각 카드** — 없음.
10. **나무 + 버튼** — 이미지는 맞지만 Material FAB 원형 반투명 배경이 깔림. 시안은 나무 이미지만 + 코드 그림자. 홈에서 기억 카드 오른쪽에 60×60.
11. **탭 바** — 지금: 화면 폭을 채우는 청록 솔리드 `NavigationBar`, 라벨 있음, 선택 알약 배경, 아이콘 크기 차이. 시안: 떠 있는 유리 알약(345×48, radius 20, 흰 20% + Glass), 아이콘만 40×40, 갭 35, **선택 시각 차이 없음**, 라벨 없음.
12. **전체화면 시트** — 펼쳐도 헤더가 남고, 큰 둥근 상자가 화면을 다 덮지 않음(섬이 그대로 보임). 시안: 헤더 없음, 상단 0 / 하단 radius 32 풀블리드 시트(`#FFFFFF` 10.2% + 블러 24 + 흰 34.9% 1px 테두리), 「오늘 3/7 완료」+ 금색 30/200 필, 노란 진행 바, 카드 갭 16, 「완료 · N」 구분선, 하단 손잡이, 탭 바만 남김, + 버튼은 안 보임.
13. **폰트** — 시스템/기본 폰트. 시안 본문은 Noto Sans KR, 헤더 스탯만 Pretendard. pubspec에 폰트 없음.
14. **폴백 하늘색** — `AppColors.skyTeal` = `#2F86A6`. 시안 프레임 폴백은 `#50C9F4`. (이미지가 깔리면 눈에 거의 안 보이지만 토큰은 맞춰야 함.)

이미 가까운 것: 하늘 배경 이미지, 사막 섬 + 일행 스프라이트, 책/스파클 아이콘, 나무 + 이미지, 픽셀 탭 아이콘 에셋, 골드 숫자와 모험일(데이터), 루틴 가까운 순, 완료 시 골드 지급·회수 안 함, day_clock, MobileFrame, 핸들로 펼치기 동작.

### 코드가 나중에 꼬이기 쉬운 지점

- `lib/widgets/home_task_area.dart` **476줄** — 핸들, 닷, 접힘/펼침, 진행 바, 할 일 행이 한 파일에 있음. 이후 단계는 이 파일을 더 키우지 말고 **위젯을 파일로 분리**.
- 위젯 안 하드코딩 hex/에셋 경로는 아직 거의 없음(잘 됨). 새 코드도 `AppColors` / `ArtAssets` / 비율 토큰만 사용할 것.
- `AppSpacing`에 고정에 가까운 값: `taskAreaCollapsedHeightFactor = 0.34`, `handleWidthFactor = 0.22`, `islandWidthFactor = 0.88`, `radiusMd = 12`. 시안 비율로 토큰을 확장하되, 위젯에 `345`, `70` 같은 raw px를 하드코딩하지 말 것 (화면 폭 대비 비율).
- `MainShell`의 Material `FloatingActionButton` + `NavigationBar`는 시안 모양과 구조가 다름. 피부만 덮지 말고 홈용 커스텀 바로 교체.
- `TaskItem`에 memo 필드 없음. 표시용 optional `memo`만 추가하고, 작성 플로우/새 동작은 넣지 말 것.
- 샘플 할 일 제목이 영어 하드코딩(DEV dummy). 시안 문구로 바꾸며 한국어를 위젯에 박지 말 것.
- 개별 `char_*.png`는 시안 배치 기준이 아님. 홈 장면은 `characters_party.png`를 유지.

---

## 2. 시작 전에 넣어야 하는 파일 (사용자)

리포에 아직 `docs/`가 없고, 워드마크·시안 미완료 체크·Pretendard가 없습니다. **3-1을 붙여넣기 전에** 프로젝트 루트에 아래를 넣으세요. (비주얼 팩 zip에 있던 것과 이 폴더의 스펙을 복사하면 됩니다.)

```
docs/design/home_visual_spec.md          # 이 폴더의 home_visual_spec.md 복사
assets/icons/logo_todoquest_wordmark.png # 이미 전달한 워드마크
assets/icons/icon_check_unchecked.png    # 이미 전달한 시안 미완료 체크 (80×80)
assets/fonts/Pretendard-SemiBold.otf     # OFL, orioncactus/pretendard. SemiBold만 필수
```

Noto Sans KR는 3-1에서 `google_fonts` 패키지로 넣습니다. Pretendard는 구글 폰트가 아니므로 파일을 넣어야 합니다.  
3-1 프롬프트는 위 파일이 있다고 가정합니다.

---

## 3. 애매한 점 (구현 시 이 결정을 따를 것)

| 항목 | 결정 |
|---|---|
| 닷 3개 vs PageView 페이지 수 | **페이지 3개**(전체 / 할 일 / 분석). 닷도 **3개**. 스타일은 시안(크기 8, 갭 8, 활성/비활성 색). |
| 접힌 패널 내용 | 시안은 미완료 1 + 완료 1. 현재 동작은 **미완료만 가까운 순**. **동작을 바꾸지 말 것.** 접힌 높이는 카드 약 2장 + 닷 정도로 줄이고, 완료 카드를 접힌 화면에 미리 넣지 말 것. |
| 「루틴」 라벨 | 시안에 없음. 접힌 패널에서 **라벨을 숨김**. PageView 동작은 유지. |
| 샘플 할 일 문구 | 영어 더미 유지. 시안 문장으로 바꾸지 말 것. 표시용 `memo`만 샘플에 넣어도 됨. |
| 탭 선택 시각 | 시안에 차이 없음. **네 아이콘을 동일하게.** `selectedIndex` 동작은 유지. |
| 펼침 시 헤더·FAB | 시각 패리티를 위해 펼쳐진 동안 **홈 헤더와 + 버튼을 숨김**. 접으면 다시 보임. 새 제스처/기능을 넣지 말 것. |
| 분석 페이지 | 시안 홈에 없음. 스와이프 동작 유지, 토큰만 맞춤. 이 단계에서 분석 UI를 새로 만들지 말 것. |
| 상태바 | 시스템/`SafeArea`에 맡김. 시계를 그리지 말 것. |
| 완료 취소선 | 시안에 없음. TaskCard에서는 빼 것. |

공통 규칙 (모든 프롬프트에 적용):

- **시각만.** 새 동작(작성, 온보딩, 애니메이션, 챕터/기억 로직, 페이지 추가) 넣지 말 것. 있는 동작(토글, 가까운 순, 펼침, 스와이프, 골드 지급, 회수 안 함)은 유지.
- 위젯에 **hex, `assets/...` 경로, 고정 폭 px**를 쓰지 말 것. `AppColors` / `ArtAssets` / `AppSpacing` 비율.
- 문자열은 **l10n en/ja/ko/zh**. 위젯에 한국어를 박지 말 것.
- 날짜 경계는 `DayClock`만. 골드 회수 금지(`goldAwarded`).
- `mobile_frame.dart`, `day_clock.dart` 로직, 다른 탭의 기능 뼈대는 건드리지 말 것(탭 바 시각은 3-11만).
- 한 단계가 끝나면 그 단계 파일만 다시 쓰지 말 것. 다음 단계는 만든 공용 위젯을 **재사용**.

권장 순서: 토큰 → 에셋 등록 → 공용 위젯(GlassCard / RewardPill / QuestCheck) → 헤더 → 접힌 패널 → 섬 장면 → 기억 카드·플러스 → 탭 바 → 전체화면 시트.  
기억 카드·탭 바를 시트보다 먼저 두는 이유: 둘 다 접힌 홈에 보이고, 시트 높이가 새 탭 바를 기준으로 잡혀야 합니다.

---

## 4. 단계 한 줄 목록

- **3-1** 색·간격·타이포 토큰과 Noto/Pretendard 폰트 (`app_colors`, `app_spacing`, `app_text_styles`, `pubspec`, `app.dart` 테마)
- **3-2** 워드마크·미완료 체크 경로를 `ArtAssets`에 등록
- **3-3** `GlassCard` 공용 위젯을 만들고 기존 상단 패널 상자에 적용
- **3-4** `RewardPill` 공용 위젯을 만들고 할 일 행 오른쪽에 `+N` 표시
- **3-5** 시안형 체크(`QuestCheck`: 미완료 회색 칸 / 완료 금색)
- **3-6** 홈 헤더: 기본=워드마크 이미지, 커스텀 이름=텍스트, 스탯은 Pretendard `#4E4A71`
- **3-7** `_TaskRow`를 `TaskCard`로 분리(개별 유리 카드, 제목·시간·메모·필·체크). 큰 상자와 핸들 위치는 아직 유지
- **3-8** 접힌 패널 레이아웃: 큰 상자 제거, 손잡이를 헤더 아래로, 높이·닷 스타일, 「루틴」 라벨 숨김
- **3-9** 섬 장면 비율 + 챕터 필, 이름표, 말풍선 (일행 이미지 유지, 모션 없음)
- **3-10** 기억 조각 카드와 나무 플러스(FAB 원형 배경 제거, 홈에만 시안 위치로)
- **3-11** 하단 플로팅 유리 탭 바(라벨·선택 알약 없음, 동작 유지)
- **3-12** 전체화면 시트 시각(풀블리드 블러 시트, 진행 헤더, 구분선, 펼침 시 헤더/+ 숨김)

---

## 5. 단계별 Cursor 프롬프트

각 블록을 Cursor 에이전트에 **그대로** 붙여넣으면 됩니다. 한 번에 하나만. 끝난 뒤 웹/시뮬레이터로 홈을 확인하고 커밋하세요.

------------------------------------------------
### 3-1 토큰과 폰트

```
실전 3-1단계: 홈 시각 토큰과 폰트만 넣는다. 레이아웃·위젯 구조는 바꾸지 말고, 테마 기본 폰트와 토큰만 추가/수정한다.

읽을 것
- docs/design/home_visual_spec.md 섹션 1 (색, 라운드, 간격, 폰트)
- lib/theme/app_colors.dart
- lib/theme/app_spacing.dart
- lib/theme/app_text_styles.dart
- lib/theme/background_palette.dart
- lib/app.dart (ThemeData만)
- pubspec.yaml

이미 있는지 확인
- assets/fonts/Pretendard-SemiBold.otf
- docs/design/home_visual_spec.md
없으면 작업을 멈추고 이 파일이 필요하다고만 알려라. 폰트를 임의 사이트에서 다운로드하지 마라.

할 일
1) app_colors.dart에 스펙 섹션 1의 색을 상수로 추가한다. 기존 상수 이름/의미는 깨지 말고, 시안용은 새 이름으로 추가한다. 최소:
   - skyFallback #50C9F4 (기존 skyTeal #2F86A6을 쓰는 곳이 폴백 배경이면, BackgroundPalettes.sky.screenBg와 AppColors.skyTeal을 skyFallback과 같게 업데이트하거나 skyTeal을 skyFallback으로 명확히 바꾸고 주석을 남긴다)
   - ink #141210 (기존 ink #1A1A1A와 다르면 시안용 이름을 inkPixel 등으로 추가하고, 시안 요소는 이쪽을 쓰게 토큰만 준비)
   - textDark #1F2A2E, textPurple #4E4A71, textOnLight #6E6A75, textOnGold #6A4A00, textMuted #6E6A64
   - subtitle #F7F7F7, cardTeal #25363C
   - gold #F2C14E, goldHi #FFE08A, rewardGold #FFE7A0
   - checkUncheckedFill #656565 54%, checkUncheckedHi #DCDCDC
   - sheetFill 흰 10.2%, sheetStroke 흰 34.9%, track 흰 30.2%, section 흰 74.1%, sectionLine 흰 25.1%, pillWhite 흰 54%, tabBar 흰 20%, nameTag 흰 82%, toastBg #1F2A2E 92%, memoryFill #FFF9EC, handle 검정 50%, plusShadow 검정 25%
   알파가 있는 색은 Color(0xAARRGGBB)로 토큰화한다. 위젯에 hex를 쓰지 않게 하려는 기반이다.
2) app_spacing.dart에 시안 라운드·비율을 추가한다. 기존 xs/sm/md 등은 유지.
   - radiusCard = 20, radiusSheetBottom = 32, radiusHandle = 3, radiusGoldPill = 14
   - 접힌 손잡이 너비 비율 134/402, 높이 5, 펼친 손잡이 너비 비율 177/402
   - 카드 폭 비율 345/402, 카드 높이 비율 68/874 (완료 배경은 350/402 × 70/874 — 토큰으로 구분해도 됨)
   - 홈 요소 위치 비율은 스펙 섹션 2 표를 이름으로 추가 (header, handleCollapsed, chapter, islandGroup, plus, memory, tabBar 등의 left/top/width/height factor). 나중에 위젯이 이 토큰만 보게 한다.
   - taskAreaCollapsedHeightFactor는 아직 바꾸지 말 것 (3-8에서 레이아웃과 함께 변경).
   - 고정 폭 345 같은 raw px를 위젯이 쓰게 유도하지 말고, 항상 화면 폭/높이 비율로 둔다.
3) app_text_styles.dart에 스펙 폰트를 추가한다. 기존 title/body/caption/label은 삭제하지 말고 유지하되, fontFamily만 기본 Noto Sans KR로 맞춰도 된다.
   새 스타일 예: cardTitle (Noto KR Bold 16, 흰), cardTime (Noto KR Medium 14), cardMemo (Noto KR Medium 12), reward (Noto KR Bold 12), headerStat (Pretendard SemiBold 10, height 22/15.43는 스펙대로), chapterTitle (Noto KR Bold 13, goldHi), chapterSub (Noto KR Medium 12, 흰 85%), nameTag (Noto KR Bold 10, textDark), speech (Noto KR Bold 12, ink), memoryTitle (Noto KR Bold 13, ink), memorySub (Noto KR Medium 11, textMuted), todayProgress (Noto KR Bold 14, 흰), goldPill (Noto KR Bold 9), sectionLabel (Noto KR Bold 12, 흰 74%).
   색은 스타일에 하드코딩하지 말고, 색이 필요한 경우 AppColors 토큰을 참조하거나 위젯에서 copyWith 하게 둔다. (헤더 스탯 색 textPurple 등)
4) pubspec.yaml
   - google_fonts 패키지 추가 (Noto Sans KR).
   - flutter.fonts에 Pretendard family, weight 600, Pretendard-SemiBold.otf.
   - assets에 assets/fonts/가 필요하면 추가. icons 폴더는 이미 있음.
5) lib/app.dart ThemeData에 Noto Sans KR을 기본 fontFamily로 연결한다(google_fonts). 레이아웃, NavigationBar, 라우트는 변경하지 말 것.

하지 말 것
- home_header, home_task_area, home_scene, main_shell, 화면 파일의 레이아웃 변경
- 새 화면/새 동작
- day_clock, 골드 로직, MobileFrame 수정
- 위젯 안에 hex나 에셋 경로 추가

확인
- flutter pub get이 성공한다.
- flutter analyze에 새 에러가 없다.
- 앱을 실행하면 홈 글꼴이 Noto Sans KR로 바뀐 것이 보인다. 레이아웃은 이전과 같아야 한다.
- 위젯 디렉터리에 Color(0x 또는 assets/ 문자열이 생기지 않았다.

커밋 메시지: 실전 3-1단계: 홈 시각 토큰과 폰트
```

------------------------------------------------
### 3-2 에셋 등록

```
실전 3-2단계: 시안용 에셋 경로만 ArtAssets에 등록한다. 위젯에서 아직 쓰지 않아도 된다.

읽을 것
- docs/design/home_visual_spec.md 섹션 5
- lib/theme/art_assets.dart
- pubspec.yaml
- assets/icons/ 폴더

이미 있는지 확인
- assets/icons/logo_todoquest_wordmark.png
- assets/icons/icon_check_unchecked.png
없으면 멈추고 필요하다고 알려라. 파일을 임의로 생성/다운로드하지 마라.

할 일
1) ArtAssets에 상수 추가:
   - logoTodoquestWordmark = 'assets/icons/logo_todoquest_wordmark.png'
   - iconCheckUnchecked = 'assets/icons/icon_check_unchecked.png'
   기존 logoTodoquest, iconCheckOff, iconCheckOn은 유지. iconCheckOff는 공식 Off(흰 칸)이고 홈 미완료 체크가 아님을 주석으로 남긴다. 홈 미완료는 iconCheckUnchecked를 쓴다(3-5에서).
2) 위젯에 assets/ 문자열을 쓰지 말 것. 이번 단계는 art_assets.dart와 주석만.
3) pubspec의 assets/icons/가 이미 있으면 추가 등록은 필요 없다.

하지 말 것
- 헤더/체크 UI를 이번 단계에서 바꾸기 (3-5, 3-6에서)
- 다른 에셋 경로 리네이밍
- 새 동작

확인
- 두 파일이 프로젝트에 있고, ArtAssets 상수가 그것들을 가리킨다.
- flutter analyze 통과.
- grep으로 lib/widgets, lib/screens에 새 assets/ 문자열이 없다.

커밋 메시지: 실전 3-2단계: 워드마크와 미완료 체크 에셋 등록
```

------------------------------------------------
### 3-3 GlassCard

```
실전 3-3단계: 시안 유리 카드를 위한 공용 위젯 GlassCard만 추가하고, 지금 홈 상단 할 일 영역의 큰 DecoratedBox 상자에만 적용해 눈으로 확인한다. 리스트 행 구조, 핸들, PageView는 그대로 둔다.

읽을 것
- docs/design/home_visual_spec.md 섹션 1 유리/블러, 3.5, 3.12, 4.1
- lib/theme/app_colors.dart, app_spacing.dart
- lib/widgets/home_task_area.dart (상자 decoration이 있는 부분만)

할 일
1) lib/widgets/glass_card.dart를 새로 만든다.
   - 파라미터: child, borderRadius, background color (Color, 호출측이 AppColors 토큰을 넘김), 선택적 border, 선택적 blur sigma, 패딩.
   - 구현: ClipRRect + BackdropFilter(ImageFilter.blur) + 반투명 채움. Figma Glass를 완벽히 복제할 필요는 없고, 반투명+블러로 맞춘다.
   - hex, 에셋 경로, 고정 폭을 위젯 안에 쓰지 말 것. 기본 radius는 AppSpacing.radiusCard.
   - 용도 주석: 할 일 카드(#25363C 20%/70%), 탭 바(흰 20%), 필요 시 시트.
2) home_task_area.dart에서 접힌/펼친 공통의 큰 DecoratedBox( palette.fieldBg, radiusMd )를 GlassCard로 교체한다.
   - 지금은 기존 fieldBg/fieldBorder를 넘겨도 된다. 카드 개별 색(#25363C)은 3-7에서.
   - 핸들, PageView, _TaskRow, 펼침 로직은 수정하지 말 것.
3) GlassCard는 별도 파일이어야 한다. home_task_area.dart에 클래스를 넣지 말 것.

하지 말 것
- 헤더, 탭 바, 섬, 새 동작
- 할 일 행을 개별 카드로 나누기 (3-7)
- MobileFrame, day_clock, app_state

확인
- 홈 상단 큰 패널이 조금 더 유리처럼 보이고, 내용(할 일 4개, 닷, 루틴 라벨, 핸들)과 동작(스와이프, 토글, 펼침)은 이전과 같다.
- flutter analyze 통과.
- GlassCard 파일에 hex/에셋 경로가 없다.

커밋 메시지: 실전 3-3단계: GlassCard 공용 위젯
```

------------------------------------------------
### 3-4 RewardPill

```
실전 3-4단계: 리워드 필 공용 위젯을 만들고, 기존 할 일 행 오른쪽에 +N을 표시한다. 카드 전체를 다시 디자인하지 말 것.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.5, 3.6 (리워드 필 패딩 [2,8,2,6], 갭 3, radius 20, 스파클 아이콘, 글자 Noto KR Bold 12)
- lib/theme/app_colors.dart, app_spacing.dart, app_text_styles.dart, art_assets.dart
- lib/widgets/home_task_area.dart 의 _TaskRow
- lib/state/task_item.dart (goldReward 이미 있음)

할 일
1) lib/widgets/reward_pill.dart를 새로 만든다.
   - 완료/미완료 두 가지 시각: 미완료는 흰 배경 + textOnLight 글자, 완료는 rewardGold 배경 + textOnGold 글자.
   - 왼쪽 ArtAssets.iconSparkleGold, 오른쪽 '+{amount}'. '+'와 숫자는 l10n으로 빼기 어렵면 숫자만 넣고 접두 '+'는 포맷 함수/기존 관례로 처리하되, 언어별로 깨지지 않게 고정 폭을 주지 말 것.
   - 색·반경·패딩은 토큰. hex/에셋 경로 하드코딩 금지.
2) _TaskRow 오른쪽 시간 옆에(또는 시간 대신 오른쪽 끝 필 + 시간은 아직 행 오른쪽에 두어도 됨) RewardPill을 넣는다. 시간은 3-7에서 메모 줄로 내려가므로, 이번엔 행이 너무 넘치지 않게만 배치. 필을 아예 빼지는 말 것. 가장 단순히는 시간 오른쪽 또는 시간 자리에 필을 두고, 시간은 임시로 제목 옆에 남겨도 된다. 레이아웃이 깨지면 시간은 그대로 두고 필만 제목 행 오른쪽 끝에 둔다.
3) 토글, 골드 지급, 회수 금지 로직은 건드리지 말 것. goldReward 값만 표시한다.

하지 말 것
- TaskCard 전면 재작성 (3-7)
- 큰 패널/핸들/닷 변경
- 새 보상 동작

확인
- 각 할 일 행 오른쪽에 스파클과 +N 필이 보인다. 샘플 보상(5, 10, 15)이 값대로 나온다.
- 완료 토글 후에도 필이 보이고, 완료면 금색 필 스타일이 적용된다.
- flutter analyze 통과. reward_pill.dart에 hex/에셋 경로 문자열이 없다.

커밋 메시지: 실전 3-4단계: RewardPill 공용 위젯
```

------------------------------------------------
### 3-5 시안형 체크

```
실전 3-5단계: 홈 할 일 체크를 시안 모양으로 교체한다. 토글 동작은 그대로 둔다.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.5.1, 3.6.1, 섹션 6.1
- lib/theme/art_assets.dart (iconCheckUnchecked, iconCheckOn)
- lib/theme/app_spacing.dart, app_colors.dart
- lib/widgets/home_task_area.dart _TaskRow
- 기존 SafeAssetImage 사용법

중요: 공식 Off(iconCheckOff, 흰 칸)는 시안 미완료와 다르다. 홈 미완료는 iconCheckUnchecked (회색 54% 채움 + #DCDCDC 하이라이트 + 마크 없음)를 쓴다. 완료는 기존 iconCheckOn.

할 일
1) lib/widgets/quest_check.dart를 새로 만든다.
   - 파라미터: isCompleted, 선택적 크기(기본 AppSpacing, 시안 20은 화면 폭 비율 20/402 토큰이 있으면 그것).
   - 미완료: ArtAssets.iconCheckUnchecked
   - 완료: ArtAssets.iconCheckOn
   - 경로 문자열 하드코딩 금지. 색을 코드로 그리는 방식을 써도 되지만, 그때도 AppColors만 사용하고 결과는 스펙 3.5.1 / 3.6.1과 같아야 한다. 에셋이 있으면 에셋 우선을 권장.
2) _TaskRow의 체크 SafeAssetImage를 QuestCheck로 교체한다. onTap 토글은 기존 InkWell/행 탭을 유지.
3) iconCheckOff는 이 홈 카드에서 쓰지 말 것.

하지 말 것
- 토글/골드 로직 변경, 회수 로직 추가
- 카드 레이아웃 전면 수정 (3-7)
- 다른 아이콘 교체

확인
- 미완료 체크가 흰 칸이 아니라 회색 픽셀 칸으로 보인다.
- 완료 체크는 노란 칸 + 체크 마크 (기존 on 에셋).
- 탭하면 이전처럼 완료/미완료가 바뀌고, 완료 시 골드는 한 번만 오른다.
- flutter analyze 통과.

커밋 메시지: 실전 3-5단계: 시안형 퀘스트 체크
```

------------------------------------------------
### 3-6 홈 헤더

```
실전 3-6단계: 홈 헤더만 시안에 맞춘다. 할 일 패널, 섬, 탭 바는 건드리지 말 것.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.3
- lib/widgets/home_header.dart
- lib/theme/art_assets.dart, app_text_styles.dart, app_colors.dart, app_spacing.dart
- lib/state/app_state.dart 의 islandName (커스텀이면 문자열, 없으면 null → 기본)
- l10n adventureDay, defaultIslandName

할 일
1) 기본 섬 이름(state.islandName == null)일 때 왼쪽은 Text('Todoquest')가 아니라 ArtAssets.logoTodoquestWordmark 이미지.
   - 시안 크기 비율: x=19/402, y는 SafeArea 아래 헤더 행, 워드마크 89×16 (폭 89/402, 높이 16/874 또는 행 높이 26에 맞춰 contain).
   - 체크가 포함된 logoTodoquest 전체 로고를 쓰지 말 것. 워드마크만.
2) 커스텀 islandName이 있을 때는 이미지를 쓰지 않고, 그 이름을 텍스트로 표시 (maxLines 1, ellipsis, 고정 폭 금지). 스타일은 헤더에 맞는 Noto/기존 title이되 색은 워드마크와 어울리게 흰 계열.
3) 오른쪽 스탯(책 아이콘 + adventureDay, 스파클 + gold):
   - 폰트 AppTextStyles.headerStat (Pretendard SemiBold 10)
   - 색 AppColors.textPurple (#4E4A71) — palette.textPrimary(흰)를 쓰지 말 것. 이 두 숫자는 시안에서 어두운 보라다.
   - 아이콘 약 21×22 (비율 토큰), 갭은 스펙(그룹 갭 7, 골드 내부 갭 ≈6.3, 좌우 패딩 ≈7).
   - 골드 필에 배경을 넣지 말 것 (시안은 알약 형태지만 채움 없음).
4) 헤더 행 위치/높이 비율은 AppSpacing 토큰(3-1에서 넣었으면). 가로 패딩도 19/402 비율.
5) islandName 저장/불러오기 로직, adventureDay, gold 계산은 변경하지 말 것.
6) 새 l10n 키는 이 단계에서 필수는 아님. 기존 키를 유지.

하지 말 것
- 손잡이를 헤더 아래로 옮기기 (3-8)
- 패널/장면/탭 변경
- 온보딩, 이름 편집 UI 추가

확인
- 기본 상태에서 왼쪽에 픽셀 워드마크 'Todoquest' 이미지가 보인다 (일반 산세리프 텍스트가 아님).
- 모험 N일째와 골드 숫자가 작고 어두운 보라색 Pretendard로 보인다.
- 일시적으로 setIslandName을 호출하거나 기존 저장값이 있으면 워드마크 대신 그 텍스트가 나온다. (테스트로 값을 커밋에 남기지 말 것.)
- flutter analyze 통과. home_header에 hex/에셋 경로 문자열이 없다.

커밋 메시지: 실전 3-6단계: 홈 헤더를 시안에 맞추기
```

------------------------------------------------
### 3-7 TaskCard 분리

```
실전 3-7단계: 할 일 한 줄을 시안형 TaskCard 공용 위젯으로 분리한다. 큰 패널 상자, 핸들 위치, 패널 높이는 아직 유지한다. 펼침/접힘 동작과 토글/골드 로직은 그대로 둔다.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.5, 3.6, 4.3, 4.5
- lib/widgets/home_task_area.dart (_TaskRow, _RoutinePage, _ExpandedBody)
- lib/widgets/glass_card.dart, reward_pill.dart, quest_check.dart
- lib/state/task_item.dart
- lib/theme/* 토큰

할 일
1) TaskItem에 표시 전용 optional 필드 `String? memo`를 추가한다. 새 동작, 입력 UI, 저장 로직은 넣지 말 것. 기존 생성자 호출이 깨지지 않게 기본값 null.
   - 샘플 태스크에만 영어 더미 memo를 넣어도 된다. 한국어를 코드에 박지 말 것. 제목을 시안 문구로 바꾸지 말 것.
2) lib/widgets/task_card.dart를 새로 만든다. 기존 GlassCard, QuestCheck, RewardPill을 재사용한다. 다시 그리지 말 것.
   - 미완료: GlassCard 배경 AppColors.cardTeal 20%, radius 20, 체크=미완료, 제목 흰 Noto Bold 16, 둘째 줄은 시간(Medium 14, subtitle/F7F7F7) + 공백 + 메모(Medium 12). 메모가 없으면 시간만. 오른쪽 RewardPill 미완료 스타일.
   - 완료: 배경 cardTeal 70%, 체크=완료, 제목 흰 Bold 16 (취소선 넣지 말 것 — 시안에 없음), 둘째 줄 시간/메모는 흰 74%. RewardPill 완료(금) 스타일.
   - 내부 간격: 체크는 왼쪽에서 18 비율, 제목은 체크 오른쪽 12 비율 (스펙 3.5). 카드 높이/폭은 부모 폭 대비 비율 토큰. 고정 345px 금지.
   - 완료 카드 배경이 미완료보다 살짝 큰 것(350×70 vs 345×68)은 비율 토큰으로만. 과하게 틀어지지 않게.
   - 탭하면 기존처럼 state.toggleTaskCompleted(id). 골드 로직은 app_state에 그대로.
   - 문자열 하드코딩 금지.
3) _TaskRow를 TaskCard로 교체하고, _TaskRow 클래스는 제거한다. _RoutinePage와 _ExpandedBody의 리스트가 TaskCard를 쓰게 한다. 분석 페이지는 할 일 카드가 없으면 그대로 둔다.
4) 큰 GlassCard 상자, 핸들, 닷, 「루틴」 라벨, 높이 factor는 이번 단계에서 바꾸지 말 것. 카드가 상자 안에 들어가는 일시적 중첩은 3-8에서 상자를 제거하며 해결한다.
5) home_task_area.dart를 더 키우지 말 것. 새 UI는 task_card.dart.

하지 말 것
- 손잡이 위치 변경, 상자 제거 (3-8)
- 접힌 영역에 완료 카드를 일부러 넣기
- 샘플 제목을 한국어로 교체
- day_clock, 회수 로직, MobileFrame

확인
- 할 일이 개별 유리 카드처럼 보이고, 제목 아래 시간·메모, 오른쪽에 +N 필, 왼쪽 시안형 체크가 있다.
- 완료 카드는 더 어둡고 금색 필, 취소선이 없다.
- 토글·스와이프·펼침이 이전처럼 동작한다.
- flutter analyze 통과. task_card.dart에 hex/에셋 경로/한국어 리터럴이 없다.

커밋 메시지: 실전 3-7단계: 할 일 TaskCard 분리
```

------------------------------------------------
### 3-8 접힌 패널 레이아웃

```
실전 3-8단계: 접힌 홈 할 일 영역의 레이아웃만 시안에 맞춘다. TaskCard, RewardPill, QuestCheck, GlassCard는 재사용하고 다시 쓰지 말 것. 펼친 시트의 최종 시각은 3-12에서 한다. 다만 접힘 레이아웃을 바꿔도 펼침/접힘과 스와이프가 죽으면 안 된다.

읽을 것
- docs/design/home_visual_spec.md 섹션 2, 3.4, 3.5, 3.7
- lib/widgets/home_task_area.dart
- lib/widgets/home_header.dart, lib/screens/home/home_screen.dart (핸들을 헤더 아래로 올리려면 구조만 최소 조정)
- lib/theme/app_spacing.dart 비율 토큰

할 일
1) 접힌 상태에서 할 일을 감싸던 큰 GlassCard 상자(한 덩어리 패널)를 제거한다. 카드들만 TaskCard로 따로 보이게 한다.
2) 손잡이를 접힌 상태에서는 헤더 바로 아래로 옮긴다. 스펙: 폭 비율 134/402, 높이 5, 검정 50%, radius 3, 수평 중앙.
   - lib/widgets/panel_handle.dart로 분리. 접힘/펼침 폭은 토큰(134 vs 177). 이번 단계는 접힘 폭을 맞추고, 펼침 핸들은 기존처럼 패널 하단에 두되 깨지지 않게만 유지(최종 시트는 3-12).
   - 탭/세로 드래그로 펼치고 접는 기존 제스처를 이 핸들에 그대로 연결한다. 새 제스처를 만들지 말 것.
   - 드래그 히트 영역은 손잡이(와 약간의 패딩)만. 카드 목록 세로 스크롤, PageView 좌우 스와이프와 제스처가 겹치지 않게.
3) 접힌 높이: 카드 약 2장 + 갭 6px + 닷 영역이 보이게 AppSpacing 토큰을 조정한다(기존 0.34는 너무 큼). 스펙상 카드 y=125~201, 닷 y=285 근처. SafeArea를 고려해 비율로 맞춘다. 카드가 더 있으면 패널 안에서 세로 스크롤. 접힌 면이 섬을 거의 가리지 않아야 한다.
4) PageView를 3페이지로 바꾼다: 전체 / 할 일 / 분석 (이 순서).
   - 기존 루틴 페이지를 '할 일'로 이름 바꿔 가운데에 두고, 처음 열 때 '할 일' 페이지가 보이게.
   - '전체' 페이지는 오늘 할 일 전부(미완료+완료)를 같은 TaskCard로 보여주는 임시 내용(나중에 내용 확정).
   - '할 일' 페이지는 기존처럼 미완료만 현재 시각과 가까운 순. 완료 카드는 넣지 말 것.
   - '분석' 페이지는 기존 내용 유지.
   - 페이지 이름 l10n 키 추가(en/ja/ko/zh).
5) 지금 패널 안에 항상 떠 있는 「루틴」/「분석」 라벨은 지운다. 대신 6번의 닷 아래 페이지 이름만 사용.
6) 페이지 닷 + 페이지 이름: lib/widgets/page_dots.dart로 분리.
   - 닷 3개. 활성 8px 원 흰 100%, 비활성 8px 흰 25% 채움 + 흰 90% 스트로크 1.2 inside, 갭 8. 접힌 카드 아래 중앙.
   - 닷 바로 아래에 현재 페이지 이름 글자(전체 / 할 일 / 분석, l10n). 스타일은 sectionLabel 토큰.
   - 닷+페이지 이름은 평소엔 숨김. 좌우 슬라이드를 시작하면 나타나고, 마지막 슬라이드가 끝나고 5초 뒤 부드럽게 사라짐(AnimatedOpacity). 5초 안에 또 슬라이드하면 타이머 다시 시작. 위젯이 사라질 때 타이머 정리(dispose).
   - 숨김 시간 5초와 페이드 시간은 AppSpacing(또는 상수 파일)에 토큰으로.
   - 숨겨져도 자리는 유지해서 카드가 위아래로 흔들리지 않게.
7) home_task_area.dart는 조립과 펼침/접힘 애니메이션만 남기고, 핸들/닷/각 페이지 본문은 위 파일들(또는 lib/widgets/task_pages/ 아래)로 옮긴다.
8) 펼친 상태(_ExpandedBody)는 동작이 유지되면 시각을 이번에 완성하지 않아도 된다. 접힘 레이아웃 때문에 펼침이 깨지면 최소치만 고쳐라.

하지 말 것
- 챕터 필, 이름표, 기억 카드, 탭 바, 전체화면 시트 최종 시각 (다음 단계들)
- 위 4)~6) 외의 새 동작, 위젯 안 hex/에셋 경로, 고정 폭, l10n 밖 한국어 글자
- 할 일 완료를 풀 때 골드 회수, day_clock 외의 날짜 계산

확인
- 홈 접힘: 헤더 아래 얇은 손잡이, 그 아래 개별 유리 카드 약 2장. 큰 반투명 상자와 항상 떠 있는 「루틴」 라벨이 없다. 닷은 평소 안 보인다.
- 좌우 스와이프하면 닷 3개와 그 아래 페이지 이름(전체/할 일/분석)이 나타나고 바뀐다. 마지막 스와이프 5초 뒤 사라지고, 사라져도 카드 위치는 그대로다. 처음엔 가운데 '할 일'.
- 손잡이를 아래로 끌거나 탭하면 펼쳐지고, 다시 접힌다. 카드 목록 스크롤과 손잡이 드래그가 싸우지 않는다.
- 할 일 체크 토글이 된다.
- flutter analyze 통과.

커밋
- 커밋 전에, docs/design/home_parity_plan.md 의 "### 3-8" 블록(코드 블록 전체)을 지금 이 프롬프트 내용으로 통째로 교체해줘. 다른 단계 블록은 건드리지 마.
- 코드와 함께 docs 폴더(docs/design/ 전체)도 git에 추가해서 같이 커밋하고 푸시해줘. docs가 .gitignore에 있으면 빼줘.
- 커밋 메시지: 실전 3-8단계: 접힌 할 일 패널 레이아웃과 docs 추가
```

------------------------------------------------
### 3-9 섬 장면, 챕터, 이름표, 말풍선

```
실전 3-9단계: 홈 가운데 섬 장면을 시안 비율에 맞추고, 챕터 필·이름표·말풍선을 시각만 추가한다. 모션(섬이 둥둥, 캐릭터 애니메이션)은 넣지 말 것. 할 일 패널, 헤더, 탭 바는 건드리지 말 것. HomeScreen의 headerTopInsetFactor 여백, 워드마크 fitWidth, collapsedTaskAreaHeight, HomeTaskArea의 _deferHandlePlacement를 지우거나 되돌리지 말 것. 헤더의 섬 이름은 이름표와 별개라 헤더를 다시 쓰지 말 것.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.8, 3.9, 섹션 6.11
- lib/widgets/home_scene.dart, island_layer.dart, character_layer.dart
- lib/screens/home/home_screen.dart
- lib/theme/art_assets.dart, app_spacing.dart, app_text_styles.dart, app_colors.dart
- l10n arb 네 개

할 일
1) 섬+일행 배치를 스펙 비율로 맞춘다. 그룹 (13, 377) 376×310, 일행 이미지 (77.64, 401.78) 245.09×247.18 — 모두 402×874 대비 비율 토큰 사용.
   - 시안 y는 상태바 54px를 포함한 프레임 좌표다. HomeScene은 SafeArea 안에 있으므로 섬·챕터·이름표·말풍선 y는 (시안 y − 54)를 SafeArea 캔버스 기준 비율로 두거나 헤더 기준 상대 위치로 맞춰라.
   - ArtAssets.partyCharacterPath (characters_party.png)를 유지. 개별 char_*.png로 바꾸지 말 것 (크롭이 시안과 다름).
   - 하단 정렬+0.88 폭 같은 기존 상수는 스펙 비율로 교체.
   - IslandLayer / CharacterLayer는 호스트로 유지(나중에 모션을 넣을 자리). 이번엔 움직임 없음.
2) 챕터 필: lib/widgets/chapter_pill.dart
   - 위치 비율 (124, 346) 154×30.75, 배경 toastBg 92%, radius 20, 패딩 [6,14,6,12], 갭 6, 스파클 아이콘, 「챕터1」 Bold 13 goldHi, 「1/6 에피소드」 Medium 12 흰 85%.
   - 문구는 l10n (en/ja/ko/zh). 지금은 고정 시각 값이어도 되지만 키로 빼고, 위젯에 한국어를 박지 말 것. 챕터 진행 로직/상태는 만들지 말 것 (상수/더미 표시만).
3) 이름표: lib/widgets/name_tag.dart
   - 흰 82% 알약, 패딩 [1,7,1,7], Noto Bold 10, textDark.
   - 성희 Lv.100, 화노 Lv.1000, 버백이 Lv.1. 이름/레벨도 l10n 또는 표시용 상수+l10n. 위치는 스펙 비율(화노 190,432 등). Figma 표기는 「성희」.
   - 레벨 시스템/상태 로직은 만들지 말 것.
4) 말풍선: lib/widgets/speech_bubble.dart
   - 코드로 픽셀 박스+꼬리 (스펙 3.9 로컬 좌표 레시피). 외곽 inkPixel, 속 흰, 글자 Noto Bold 12 ink.
   - 문구 l10n: 「좋아, 하나 더!」, 「냐!」. 위치 스펙 비율.
5) 배경 하늘 이미지가 이미 있으면 유지. 스펙의 두 장 배치(상단/하단 구름)를 비율로 맞출 수 있으면 하되, 한 장 cover가 크게 어긋나지 않으면 무리해서 두 장 엔진을 만들지 않아도 된다. 섬/오버레이 위치가 우선이다.

하지 말 것
- 기억 카드, 플러스, 탭 바, 시트 (3-10~12)
- 모션, 캐릭터 교체 UI, 새 상태
- home_task_area 재작성

확인
- 섬이 시안처럼 화면 중하단에 더 크게 보이고, 세 캐릭터 일행이 섬 위에 시안과 비슷한 크기로 놓인다.
- 섬 위에 챕터 필, 캐릭터 곁에 이름표와 말풍선이 보인다. 한국어 로케일에서 시안과 같은 문구, 다른 로케일에서 번역문.
- 움직임이 없다.
- flutter analyze 통과. 새 위젯에 hex/에셋 경로/한국어 리터럴이 없다.

커밋 메시지: 실전 3-9단계: 섬 장면과 챕터·이름표·말풍선
```

------------------------------------------------
### 3-10 기억 카드와 나무 플러스

```
실전 3-10단계: 홈 하단의 기억 조각 카드와 나무 플러스 버튼을 시안에 맞춘다. 탭 바와 전체화면 시트는 나중에 한다. 작성 화면으로 가는 기존 + 동작은 유지한다.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.10, 3.11
- lib/widgets/main_shell.dart (현재 FAB)
- lib/screens/home/home_screen.dart
- lib/theme/art_assets.dart, app_colors, app_spacing, app_text_styles
- l10n (createQuest 이미 있음)

할 일
1) lib/widgets/memory_card.dart
   - 픽셀 프레임을 코드로 (스펙 3.10 로컬 좌표): 외곽 ink, 속 memoryFill #FFF9EC, 상단 1px 흰 하이라이트.
   - 스파클 아이콘, 제목/보조 문구는 l10n en/ja/ko/zh (ko: 「기억 조각 1개를 찾았어요!」, 「기억 도감에 추가됐어요 · 보러 가기 ›」).
   - 위치 비율 (23, 692) 268×64. 시안 y는 상태바 54px를 포함한 프레임 좌표이므로 같은 상태바 보정을 하거나 하단 기준으로 배치. 도감 화면/네비게이션을 새로 만들지 말 것. 탭해도 동작은 비우거나 추후용 no-op. 시각만.
2) 나무 플러스
   - 시안: (314, 687) 60×60, ArtAssets.iconPlusWood, 그림자는 코드로 (검정 25%, offset 0,4, blur 4). 이미지에 그림자를 굽지 말 것. 좌표도 같은 상태바 보정을 하거나 하단 기준으로 배치.
   - Material FloatingActionButton의 원형 반투명 배경을 홈에서는 쓰지 말 것. 이미지만 보이게.
   - onPressed는 기존처럼 /create 로 push. tooltip/semantics는 l10n.createQuest.
3) 배치: 기억 카드와 플러스는 홈 화면 위에, 탭 바 바로 위 줄에 나란히 (스펙 비율). main_shell의 FAB가 홈에서 중복되지 않게 한다.
   - 권장: 홈(인덱스 0)에서는 셸 FAB를 숨기고, HomeScreen 스택에 카드+플러스를 둔다.
   - 다른 탭(캐릭터/통계/설정)에서는 작성 진입이 사라지지 않게 기존 FAB를 남겨도 된다. 홈에서만 시안 위치를 맞춘다.
4) l10n 키를 en/ja/ko/zh에 같은 키로 추가한다.

하지 말 것
- 도감 기능, 기억 조각 상태, 알림 로직
- 탭 바 시각 (3-11), 시트 (3-12)
- 골드 회수, day_clock의 now()/circularMinuteDistance와 가까운 순 정렬을 되돌리거나 바꾸지 말 것

확인
- 홈 하단, 섬 아래/겹침 즈음에 픽셀 테두리 기억 카드와 나무 +가 나란히 보인다. + 뒤에 회색 원 FAB 배경이 없다.
- +를 누르면 기존 작성 화면으로 간다.
- 다른 탭에서 작성이 불가능해지면 안 된다.
- flutter analyze 통과. 위젯에 hex/에셋 경로/한국어 리터럴이 없다.

커밋 메시지: 실전 3-10단계: 기억 카드와 나무 플러스 버튼
```

------------------------------------------------
### 3-11 하단 탭 바

```
실전 3-11단계: 하단 탭 바만 시안 시각에 맞춘다. 탭 전환 동작, 라우트, 아이콘 에셋은 유지한다.

읽을 것
- docs/design/home_visual_spec.md 섹션 3.12, 4.6, 섹션 6.3
- lib/widgets/main_shell.dart
- lib/widgets/glass_card.dart (재사용)
- lib/theme/art_assets.dart, app_spacing, app_colors
- lib/app.dart NavigationBarTheme — 커스텀 바로 바꾸면 이 테마는 더 이상 쓰이지 않을 수 있다. 필요 없으면 과하게 정리하지 말고, 깨진 참조만 제거.

할 일
1) Material NavigationBar를 커스텀 하단 바로 교체한다. lib/widgets/home_tab_bar.dart (이름은 셸 공용이면 app_tab_bar.dart도 가능).
   - 위치/크기 비율: (29, 805) 345×48. 탭 바 (29, 805)는 top 비율이 아니라 하단 기준(아래 여백 21, 높이 48, 하단 SafeArea 존중)으로 배치. 화면 하단 SafeArea를 존중하되 시안처럼 떠 있는 알약(좌우 여백 29/402, 높이 48/874, 폭 345/402).
   - GlassCard 재사용: 배경 흰 20%, radius 20, 가벼운 블러.
   - 아이콘 4개, 각 40×40 (비율), 갭 35, 패딩 [4, 22, 4, 22], 가운데 정렬.
   - 에셋: tabHome, tabCharacter, tabAnalysis, tabSettings. 경로는 ArtAssets만.
   - 라벨 텍스트를 그리지 말 것. (semantics/툴팁으로는 기존 l10n 탭 이름을 붙여 접근성을 유지)
   - 선택/비선택 시각 차이를 넣지 말 것. 크기·색·배경·opacity를 네 개 동일하게. selectedIndex 동작과 goBranch는 유지.
2) 바가 본문을 가리지 않게 셸 패딩/높이를 조정한다. 홈의 기억 카드·플러스·섬이 바 아래로 파고들지 않게, 기존 홈 비율이 크게 무너지면 최소 패딩만 보정. 홈 위젯을 다시 만들지 말 것.
3) 배경을 화면 전체 청록 솔리드로 채우지 말 것. 하늘/장면이 바 좌우와 아래로 비쳐야 한다.
4) 접힌 패널 높이는 AppSpacing.collapsedTaskAreaHeight로 계산한다. 탭 바를 플로팅으로 바꿔도 이 함수와 HomeTaskArea 높이 로직을 깨지 말 것.

하지 말 것
- 새 탭, 라우트 변경, 아이콘 파일 교체
- 전체화면 시트 시각 (3-12)
- 선택 인디케이터를 ‘우리 쪽으로 개선’하며 시안에 없는 동그라미/색을 넣기

확인
- 하단이 떠 있는 반투명 둥근 탭 바이고, 픽셀 아이콘 네 개만 보인다. 라벨(홈/캐릭터/…)과 선택 알약이 없다.
- 탭을 누르면 이전처럼 해당 화면으로 이동하고, 홈으로 돌아올 수 있다.
- flutter analyze 통과. 새 바에 hex/에셋 경로가 없다.

커밋 메시지: 실전 3-11단계: 하단 플로팅 탭 바
```

------------------------------------------------
### 3-12 전체화면 시트 시각

```
실전 3-12단계: 펼친 할 일 영역의 시각을 시안 「투두 전체 (스크롤)」에 맞춘다. 이미 있는 TaskCard, 손잡이, 토글/골드/가까운 순을 재사용한다. 펼침 방식은 아래 「펼침 방식 변경」을 따른다.

읽을 것
- docs/design/home_visual_spec.md 섹션 4 전체
- lib/widgets/home_task_area.dart, home_header.dart
- lib/screens/home/home_screen.dart
- lib/widgets/main_shell.dart (펼침 중 + 버튼 숨김)
- 이미 만든 GlassCard, TaskCard, RewardPill, QuestCheck, PanelHandle, ExpandedTasksBody, TaskProgressBar(task_pages/task_progress_bar.dart), PageDots
- l10n: todayProgress, goldProgress, completedSection — 필요하면 「완료 · {n}」 형태 키를 en/ja/ko/zh에 추가

할 일
1) 펼친 시각
   - 홈 헤더를 숨긴다 (접으면 다시 보임).
   - 시트가 화면 상단부터 탭 바 위까지 풀블리드. 한 덩어리 작은 둥근 상자가 아니다.
   - 채움 sheetFill 흰 10.2%, 테두리 1px sheetStroke 흰 34.9%, 코너 상단 0 하단 radius 32, BackdropFilter blur sigma 24부터 시작 후 눈으로 조절(12가 더 나을 수 있음, 스펙 1).
   - 하단 손잡이: 폭 비율 177/402, 높이 5, 검정 50%, radius 3, 시트 하단 중앙. 전체 화면에서 접는 방법은 기존대로 유지(아래 손잡이/닫기).
2) 시트 상단 진행 헤더
   - 왼쪽 todayProgress (Noto Bold 14, 흰).
   - 오른쪽 골드 필: 배경 pillWhite 54%, radius 14, 스파클 + goldProgress(current/goal), Noto Bold 9, textPurple. 기존 gold / goldGoal 사용. 새 경제 로직 없음.
   - 그 아래 트랙 흰 30.2% height 6 radius 3, 채움 gold #F2C14E, 길이는 completed/total. 이미 있는 TaskProgressBar를 재사용하고 토큰 색·시안 스타일만 맞출 것. 새 진행 바를 만들지 말 것.
3) 리스트
   - 미완료 TaskCard들, 갭 16 (접힌 홈의 6px과 다름 — 펼침 전용 갭 토큰).
   - 구분: l10n 「완료 · {n}」 + 가로 선 sectionLine. 기존 completedSection만 있으면 새 키로 점을 포함한 형태를 네 언어에 추가.
   - 그 아래 완료 TaskCard들. 스크롤 가능.
4) 펼친 동안 홈의 나무 플러스/기억 카드는 시안처럼 보이지 않게 한다. 접으면 다시 보임. 셸 FAB도 홈 펼침 중에는 숨김.
   - 펼침 상태를 HomeTaskArea 안에만 가두면 헤더/FAB를 못 숨긴다. 콜백, ValueNotifier, 또는 기존 AppState에 UI 플래그만 최소로 올려서 HomeScreen/MainShell이 보게 한다. 영구 저장하지 말 것. 패널 코드를 다른 파일에 복제하지 말 것.
5) 분석 페이지 스와이프는 접힌 상태에서만 의미가 있다. 펼친 화면은 시안대로 단일 리스트. 기존 동작(접혀 있을 때 3페이지 PageView 전체/할 일/분석, 처음은 할 일, 닷은 스와이프 후에만 보이고 5초 뒤 숨김+IgnorePointer)을 유지.
6) 텍스트/색/반경은 모두 토큰. hex, 고정 폭, 한국어 리터럴 금지.

펼침 방식 변경
- 손잡이를 끌어서 펼치는 드래그 제스처는 없앤다. 손잡이는 모양만 남긴다(장식).
- 대신 접힌 패널 목록이 맨 위에 있을 때 아래로 더 당기면(오버스크롤) 목록 위에 iOS식 로딩 스피너(CupertinoActivityIndicator)가 나타난다. 당긴 거리에 따라 스피너 살이 하나씩 차오른다.
- 정해진 거리(약 80px, AppSpacing 상수로) 넘게 당긴 뒤 손을 떼면 스피너가 잠깐(약 0.4초) 돌고 할 일 전체 화면으로 펼친다. 덜 당기면 원래대로 돌아간다.
- 세로 당김은 3페이지 가로 스와이프(PageView)와 겹치지 않게 처리할 것.
- 전체 화면에서 접는 방법은 기존대로 유지(아래 손잡이/닫기).

하지 말 것
- 새 필터, 할 일 데이터 모델 개편
- 골드 회수, day_clock의 now()/circularMinuteDistance와 가까운 순 정렬을 되돌리거나 바꾸지 말 것
- TaskCard/탭 바를 처음부터 다시 작성
- 접힌 홈 레이아웃을 되돌리기

확인
- 접힌 패널 목록을 맨 위에서 아래로 당기면 스피너가 나타나고, 임계 거리 이상 당긴 뒤 손을 떼면 잠깐 돈 뒤 헤더가 사라지고 흐린 풀폭 시트가 탭 바 위까지 덮는다. 「오늘 n/m 완료」, 오른쪽 골드 필, 노란 진행 바, 유리 카드, 「완료 · n」 구분선, 하단 손잡이가 보인다.
- 섬/워드마크/기억 카드/+는 펼친 동안 가려지거나 사라진다.
- 할 일 토글, 골드 지급(한 번만), 다시 접기(아래 손잡이/닫기)가 된다.
- 접으면 3-8~3-11의 홈 시안 레이아웃으로 돌아온다.
- flutter analyze 통과.

커밋 메시지: 실전 3-12단계: 전체화면 할 일 시트 시각
```


---

## 6. 진행 팁

- 한 단계씩 웹 배포 후 `compare_home.png`처럼 시안과 나란히 놓고 본다. 402폭(또는 MobileFrame) 기준.
- 3-8 이후 섬이 더 잘 보여야 하고, 3-11 이후 하단이 시안에 가까워지며, 3-12에서 펼침이 맞는다.
- 막히면 해당 단계만 스펙 섹션을 다시 읽고, 이전 단계에서 만든 공용 위젯을 수정해야 할 때는 **호출부만** 고치고 위젯 계약을 깨지 않는다.
