// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => '홈';

  @override
  String get tabCharacter => '캐릭터';

  @override
  String get tabStats => '통계';

  @override
  String get tabSettings => '설정';

  @override
  String adventureDay(int day) {
    return '모험 $day일째';
  }

  @override
  String get pageAll => '전체';

  @override
  String get pageTasks => '할 일';

  @override
  String get pageAnalysis => '분석';

  @override
  String todayProgress(int completed, int total) {
    return '오늘 $completed/$total 완료';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String completedSectionCount(int count) {
    return '완료 · $count';
  }

  @override
  String get createQuest => '퀘스트 만들기';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String get sampleTaskWakeUp => '오전 7시 기상';

  @override
  String chapterTitle(int number) {
    return '챕터$number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total 에피소드';
  }

  @override
  String get characterTagHwano => '화노 Lv.1000';

  @override
  String get characterTagSeonghi => '성희 Lv.100';

  @override
  String get characterTagBeobaek => '버백이 Lv.1';

  @override
  String get speechHwanoEncourage => '좋아, 하나 더!';

  @override
  String get speechSeonghiEncourage => '잘했어!';

  @override
  String get speechWelcomeSeonghi => '안녕!';

  @override
  String get speechWelcomeHwano => '어서 와!';

  @override
  String get speechBeobaekMeow => '냐!';

  @override
  String get memoryCardTitle => '기억 조각 1개를 찾았어요!';

  @override
  String get memoryCardSubtitle => '기억 도감에 추가됐어요 · 보러 가기 ›';

  @override
  String get islandSelectDone => '완료';

  @override
  String get allTasksDone => '모두 완료!';

  @override
  String get createMenuTask => '할 일 만들기';

  @override
  String get createMenuBundle => '목표 묶음 만들기';

  @override
  String get createTaskTitle => '할 일 작성하기';

  @override
  String get createBundleTitle => '목표 묶음 만들기';

  @override
  String get formTitleLabel => '제목';

  @override
  String get formChecklistLabel => '세부 체크리스트';

  @override
  String get formDateTimeLabel => '날짜 · 시간';

  @override
  String get formDateLabel => '날짜';

  @override
  String get formTimeLabel => '시간';

  @override
  String get formRepeatLabel => '반복';

  @override
  String get formTagLabel => '태그';

  @override
  String get formTitleHint => '예: 아침 운동';

  @override
  String get formChecklistHint => '항목 입력';

  @override
  String get formTagFloatLabel => '태그 선택';

  @override
  String get formTagHint => '태그를 선택하세요';

  @override
  String get formTimeNone => '선택 안 함';

  @override
  String get formRepeatOff => '반복 안 함';

  @override
  String get formRepeatDaily => '매일';

  @override
  String get formRepeatWeekly => '매주';

  @override
  String get formRepeatMonthly => '매월';

  @override
  String get formRepeatYearly => '매년';

  @override
  String repeatWeeklyOn(String weekday) {
    return '매주 $weekday';
  }

  @override
  String repeatMonthlyOn(int day) {
    return '매월 $day일';
  }

  @override
  String repeatYearlyOn(int month, int day) {
    return '매년 $month월 $day일';
  }

  @override
  String get noTasksToday => '오늘은 할 일이 없어요. + 로 만들어 보세요';

  @override
  String get tagExercise => '운동';

  @override
  String get tagStudy => '공부';

  @override
  String get tagHealth => '건강';

  @override
  String get tagDaily => '일상';

  @override
  String get tagEtc => '기타';

  @override
  String get formSubmit => '등록';

  @override
  String get a11yClose => '닫기';

  @override
  String get a11yAddItem => '항목 추가';

  @override
  String get a11yRemoveItem => '항목 삭제';

  @override
  String get calendarSave => '저장';

  @override
  String get calendarPickDateHint => '날짜를 골라 보세요';

  @override
  String get a11yPrevMonth => '이전 달';

  @override
  String get a11yNextMonth => '다음 달';

  @override
  String get bundleNameLabel => '묶음 이름';

  @override
  String get bundleNameHint => '예: 공부';

  @override
  String get bundleKindLabel => '종류';

  @override
  String get bundleKindAmount => '양';

  @override
  String get bundleKindTime => '시간';

  @override
  String bundleItemLabel(int number) {
    return '항목 $number';
  }

  @override
  String get bundleItemNameLabel => '항목 이름';

  @override
  String get bundleItemNameHint => '예: 물 마시기';

  @override
  String get bundlePeriodLabel => '기간';

  @override
  String get bundlePeriodWeek => '주';

  @override
  String get bundlePeriodMonth => '월';

  @override
  String get bundleWeekTargetLabel => '주 목표량';

  @override
  String get bundleMonthTargetLabel => '월 목표량';

  @override
  String get bundleTargetHint => '예: 700';

  @override
  String get bundleUnitLabel => '단위';

  @override
  String get bundleUnitHint => '예: ml';

  @override
  String get bundleStepLabel => '1회 증감값';

  @override
  String get bundleStepHint => '예: 100';

  @override
  String get bundleAddItem => '항목 추가';

  @override
  String get bundleSubmit => '만들기';

  @override
  String get bundleMinutes => '분';

  @override
  String get statsSelectBundle => '목표 묶음 선택';

  @override
  String get statsPickBundleHint => '목표 묶음을 골라 보세요';

  @override
  String get statsPickBundleBody => '위의 \'목표 묶음 선택\'에서 골라 보세요';

  @override
  String get statsResultsTitle => '결과표';

  @override
  String get statsNoBundles => '+ 에서 만든 목표 묶음이 여기에 표시됩니다';

  @override
  String get statsNoWeeklyGoalItems => '주간 목표 항목이 없어요.';

  @override
  String get statsNoMonthlyGoalItems => '월간 목표 항목이 없어요.';

  @override
  String get statsThisWeek => '이번 주';

  @override
  String get statsThisMonth => '이번 달';

  @override
  String get statsAchieved => '달성!';

  @override
  String statsItemCount(int count) {
    return '항목 $count개';
  }

  @override
  String get statsWeeklyPerformance => '주간 성과 보기';

  @override
  String get statsMonthlyPerformance => '월간 성과 보기';

  @override
  String get statsPickPerformanceHint => '주간 또는 월간 성과를 눌러 보세요';

  @override
  String get homeBundleSection => '목표 묶음';

  @override
  String get statsTimerStart => '시작';

  @override
  String get statsTimerStop => '정지';

  @override
  String get a11yDecrease => '줄이기';

  @override
  String get a11yIncrease => '늘리기';

  @override
  String get shopTitle => '상점';

  @override
  String get shopCurrency => '빛의 힘';

  @override
  String get shopTabTop => '상의';

  @override
  String get shopTabBottom => '하의';

  @override
  String get shopTabWeapon => '무기';

  @override
  String get shopItemTopWhiteTee => '흰 티';

  @override
  String get shopItemTopHoodie => '후드티';

  @override
  String get shopItemTopArmor => '갑옷 상의';

  @override
  String get shopItemBottomJeans => '청바지';

  @override
  String get shopItemBottomSkirt => '치마';

  @override
  String get shopItemBottomArmor => '갑옷 하의';

  @override
  String get shopItemWeaponWoodSword => '나무 검';

  @override
  String get shopItemWeaponBow => '활';

  @override
  String get shopItemWeaponKnightSword => '기사의 검';

  @override
  String get shopItemWeaponStaff => '지팡이';

  @override
  String get battleSkeletonName => '해골';

  @override
  String get battleMonkeySidekickName => '원숭이 부하';

  @override
  String get battleMonkeyBossName => '원숭이 보스';

  @override
  String get battleBossBadge => 'BOSS';

  @override
  String get battleBeachBossCleared => '해변 섬의 원숭이 보스가 잠잠해졌어요!';

  @override
  String get battleGreenBossCleared => '초록 섬의 악어 보스가 잠잠해졌어요!';

  @override
  String get battleVolcanoBossCleared => '화산 섬의 뱀 보스가 잠잠해졌어요!';

  @override
  String get battleSnowBossCleared => '눈 섬의 얼음 왕 보스가 잠잠해졌어요!';

  @override
  String get monsterNameBat => '박쥐';

  @override
  String get monsterNameGoblin => '고블린';

  @override
  String get monsterNameSpider => '거미';

  @override
  String get monsterNameSpirit => '정령';

  @override
  String get monsterNameSprout => '새싹';

  @override
  String get monsterNameGolem => '골렘';

  @override
  String get monsterNameFlower => '꽃';

  @override
  String get monsterNameCroc => '악어 보스';

  @override
  String get monsterNameOgre => '오우거';

  @override
  String get monsterNameFirecat => '불꽃 고양이';

  @override
  String get monsterNamePumpkin => '호박';

  @override
  String get monsterNameCrystal => '수정';

  @override
  String get monsterNameSnake => '뱀 보스';

  @override
  String get monsterNameIceImp => '얼음 도깨비';

  @override
  String get monsterNameWisp => '도깨비불';

  @override
  String get monsterNameIceBear => '얼음곰';

  @override
  String get monsterNameSnowBeast => '눈 괴물';

  @override
  String get monsterNameIceKing => '얼음 왕';

  @override
  String get shopDetailTitle => '아이템 정보';

  @override
  String get shopBuy => '구매하기';

  @override
  String get shopEquip => '착용하기';

  @override
  String get shopUnequip => '착용 해제';

  @override
  String get shopBadgeOwned => '보유 중';

  @override
  String get shopBadgeEquipped => '장착 중';

  @override
  String get shopInfoCategory => '종류';

  @override
  String get shopInfoPrice => '가격';

  @override
  String get shopNotEnoughLight => '빛의 힘이 부족해요';

  @override
  String get shopPopupBack => '뒤로';

  @override
  String get shopPopupClose => '닫기';

  @override
  String get lightCapReachedNotice =>
      '이미 하루 제한을 넘겼어요. 새로운 업무를 만들어도 빛의 힘은 받을 수 없어요.';

  @override
  String get freeTaskLimitNotice =>
      '무료 플랜은 할 일을 10개까지 만들 수 있어요. 프리미엄으로 제한을 해제할 수 있어요.';

  @override
  String get freeBundleLimitNotice =>
      '무료 플랜은 목표 묶음을 3개까지 만들 수 있어요. 프리미엄으로 제한을 해제할 수 있어요.';

  @override
  String get tabSocial => '소셜';

  @override
  String get tabCalendar => '캘린더';

  @override
  String get tabMyHome => '마이홈';

  @override
  String get socialComingSoon => '소셜 기능 준비 중이에요';

  @override
  String get myHomeDecorate => '꾸미기';

  @override
  String get myHomeSettings => '설정';

  @override
  String get myHomeDrawerFurniture => '가구';

  @override
  String get myHomeDrawerWardrobe => '옷장';

  @override
  String get myHomeDrawerBackground => '배경';

  @override
  String get myHomeDrawerPet => '펫';

  @override
  String get myHomeFurnitureChair => '의자';

  @override
  String get myHomeFurnitureSofa => '소파';

  @override
  String get myHomeFurnitureTv => 'TV';

  @override
  String get myHomeFurniturePlant => '화분';

  @override
  String get myHomeFurnitureWardrobe => '옷장';

  @override
  String get myHomeFurnitureLamp => '스탠드 조명';

  @override
  String get myHomeFurnitureWeaponRack => '무기저장고';

  @override
  String get myHomeThemeWarmWood => '따뜻한 나무';

  @override
  String get myHomeThemeOceanBreeze => '바다빛';

  @override
  String get myHomeThemeForestCabin => '숲속 오두막';

  @override
  String get myHomePetComingSoon => '귀여운 펫이 곧 찾아올 거예요';

  @override
  String get myHomePlaced => '배치됨';

  @override
  String get myHomeStored => '보관 중';

  @override
  String get myHomeCloseDrawer => '닫기';

  @override
  String get myHomeWardrobe => '옷장';

  @override
  String get myHomeBubbleChair => '잠깐 쉬자~ 🪑';

  @override
  String get myHomeBubbleSofa => '푹신하다~ 💤';

  @override
  String get myHomeBubbleTv => '재밌다! 📺';

  @override
  String get myHomeBubblePlant => '쑥쑥 자라라 🌱';

  @override
  String get myHomeAutoBadge => 'AUTO';

  @override
  String get myHomeZoomIn => '확대';

  @override
  String get myHomeZoomOut => '축소';

  @override
  String get myHomeZoomWhole => '방 전체 보기';

  @override
  String get myHomeTapLine1 => '오늘도 같이 파이팅!';

  @override
  String get myHomeTapLine2 => '방이 점점 아늑해지네~';

  @override
  String get myHomeTapLine3 => '잠깐 쉬었다 가도 좋아!';

  @override
  String get myHomeTapLine4 => '할 일 하나만 더 해볼까?';

  @override
  String get myHomeTapLine5 => '나 불렀어?';

  @override
  String get myHomeTapLine6 => '기분 좋은 하루야 ✨';

  @override
  String get myHomeCarryLine => '어어, 높다!';

  @override
  String get myHomeWardrobeMyClothes => '내 옷';

  @override
  String get myHomeWardrobeFilterAll => '전체';

  @override
  String get myHomeWardrobeFilterOwned => '보유중';

  @override
  String get myHomeWardrobeFilterUnowned => '미보유';

  @override
  String get myHomeWardrobeEquipped => '착용중';

  @override
  String myHomeWardrobeItemCount(String tab, int count) {
    return '$tab $count개';
  }

  @override
  String get myHomeWardrobeClose => '옷장 닫기';

  @override
  String get myHomeWeaponShopTitle => '무기 거래소';

  @override
  String get myHomeWeaponShopModeShop => '거래소';

  @override
  String get myHomeWeaponShopOwnedWeapons => '보유 무기';

  @override
  String get myHomeWeaponShopTodayDeals => '오늘의 거래';

  @override
  String get myHomeWeaponShopLevelUnlock => '레벨 해금 무기';

  @override
  String get myHomeWeaponShopSword => '검';

  @override
  String get myHomeWeaponShopBow => '활';

  @override
  String get myHomeWeaponShopStaff => '지팡이';

  @override
  String get myHomeWeaponShopSale => '특가';

  @override
  String get myHomeWeaponShopSteelSword => '강철 검';

  @override
  String get myHomeWeaponShopMagicStaff => '마법 지팡이';

  @override
  String get myHomeWeaponShopHunterBow => '사냥꾼의 활';

  @override
  String get myHomeWeaponShopClose => '무기 거래소 닫기';

  @override
  String myHomeWeaponShopOwnedEquipped(int level) {
    return 'Lv.$level · 장착중 / 강화 ↑';
  }

  @override
  String myHomeWeaponShopOwnedUpgrade(int level) {
    return 'Lv.$level · 강화 ↑';
  }

  @override
  String get myHomeWeaponLevelUpTitle => '무기 레벨업';

  @override
  String get myHomeWeaponLevelUpBack => '< 거래소로';

  @override
  String get myHomeWeaponLevelUpAttack => '공격력';

  @override
  String get myHomeWeaponLevelUpBossDamage => '보스 추가 피해';

  @override
  String get myHomeWeaponLevelUpTodoBonus => '투두 완료 보너스';

  @override
  String myHomeWeaponLevelUpRequiredCost(int cost, String currency) {
    return '필요 비용 $cost $currency';
  }

  @override
  String myHomeWeaponLevelUpOwned(int gold, String currency) {
    return '보유 $gold $currency';
  }

  @override
  String myHomeWeaponLevelUpAction(int cost) {
    return '레벨업 하기 | $cost';
  }

  @override
  String get myHomeWeaponLevelUpMaxLevel => '최대 레벨';

  @override
  String get myHomeWeaponLevelUpMax => 'MAX';

  @override
  String get myHomeWeaponLevelUpEquip => '장착하기';

  @override
  String get myHomeWeaponLevelUpCommon => '일반';

  @override
  String get myHomeWeaponLevelUpRare => '희귀';

  @override
  String myHomeWeaponShopLevel(int level) {
    return 'Lv.$level';
  }

  @override
  String myHomeWeaponShopLocked(int level) {
    return 'Lv.$level에 해금되는 무기예요';
  }

  @override
  String get settingsSectionGeneral => '일반';

  @override
  String get settingsSectionNotifications => '알림 및 사운드';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsSectionAbout => '앱 정보';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageSystem => '시스템 기본';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsIslandName => '섬 이름 변경';

  @override
  String get settingsDailyReminder => '매일 리마인더';

  @override
  String get settingsReminderTime => '리마인더 시간';

  @override
  String get settingsSoundEffects => '효과음';

  @override
  String get settingsResetAll => '모든 데이터 초기화';

  @override
  String get settingsResetFirstMessage => '모든 데이터를 초기화할까요?';

  @override
  String get settingsResetContinue => '계속';

  @override
  String get settingsResetWarningMessage => '모든 할일, 섬 진행도, 빛의 힘, 아이템이 초기화돼요';

  @override
  String get settingsResetConfirm => '초기화';

  @override
  String get settingsResetDone => '모든 데이터를 초기화했어요';

  @override
  String get settingsAppDisplayName => '컴플힛 (Complehit)';

  @override
  String get settingsVersion => 'v1.0.0';

  @override
  String get settingsPrivacyPolicy => '개인정보 처리방침';

  @override
  String get settingsPrivacyBody =>
      '컴플힛은 할일, 목표, 섬 진행도와 설정 같은 데이터를 이 기기에만 저장해요. 개인정보를 수집하거나 외부 서버로 전송하지 않아요. 모든 데이터 초기화를 누르면 기기에 저장된 데이터가 삭제돼요.';

  @override
  String get settingsCancel => '취소';

  @override
  String get settingsSave => '저장';

  @override
  String get settingsClose => '닫기';

  @override
  String get settingsBack => '뒤로';
}
