// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => 'Home';

  @override
  String get tabCharacter => 'Character';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String adventureDay(int day) {
    return 'Adventure day $day';
  }

  @override
  String get pageAll => 'All';

  @override
  String get pageTasks => 'Tasks';

  @override
  String get pageAnalysis => 'Analysis';

  @override
  String todayProgress(int completed, int total) {
    return 'Today $completed/$total done';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String completedSectionCount(int count) {
    return 'Completed · $count';
  }

  @override
  String get createQuest => 'Create quest';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String get sampleTaskWakeUp => 'Wake up at 7 AM';

  @override
  String chapterTitle(int number) {
    return 'Chapter $number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total episodes';
  }

  @override
  String get characterTagHwano => 'Hwano Lv.1000';

  @override
  String get characterTagSeonghi => 'Seonghi Lv.100';

  @override
  String get characterTagBeobaek => 'Beobaek Lv.1';

  @override
  String get speechHwanoEncourage => 'Nice, one more!';

  @override
  String get speechSeonghiEncourage => 'Nice work!';

  @override
  String get speechWelcomeSeonghi => 'Hi!';

  @override
  String get speechWelcomeHwano => 'Welcome!';

  @override
  String get speechBeobaekMeow => 'Nya!';

  @override
  String get memoryCardTitle => 'You found 1 memory shard!';

  @override
  String get memoryCardSubtitle => 'Added to the memory codex · View ›';

  @override
  String get islandSelectDone => 'Done';

  @override
  String get allTasksDone => 'All done!';

  @override
  String get createMenuTask => 'Create a task';

  @override
  String get createMenuBundle => 'Create a goal bundle';

  @override
  String get createTaskTitle => 'New task';

  @override
  String get createBundleTitle => 'New goal bundle';

  @override
  String get formTitleLabel => 'Title';

  @override
  String get formChecklistLabel => 'Checklist';

  @override
  String get formDateTimeLabel => 'Date · Time';

  @override
  String get formDateLabel => 'Date';

  @override
  String get formTimeLabel => 'Time';

  @override
  String get formRepeatLabel => 'Repeat';

  @override
  String get formTagLabel => 'Tag';

  @override
  String get formTitleHint => 'e.g. Morning workout';

  @override
  String get formChecklistHint => 'Add an item';

  @override
  String get formTagFloatLabel => 'Select tag';

  @override
  String get formTagHint => 'Choose a tag';

  @override
  String get formTimeNone => 'Not set';

  @override
  String get formRepeatOff => 'No repeat';

  @override
  String get formRepeatDaily => 'Daily';

  @override
  String get formRepeatWeekly => 'Weekly';

  @override
  String get formRepeatMonthly => 'Monthly';

  @override
  String get formRepeatYearly => 'Yearly';

  @override
  String repeatWeeklyOn(String weekday) {
    return 'Every $weekday';
  }

  @override
  String repeatMonthlyOn(int day) {
    return 'Monthly on day $day';
  }

  @override
  String repeatYearlyOn(int month, int day) {
    return 'Every year on $month/$day';
  }

  @override
  String get noTasksToday => 'No tasks today. Tap + to create one';

  @override
  String get tagExercise => 'Exercise';

  @override
  String get tagStudy => 'Study';

  @override
  String get tagHealth => 'Health';

  @override
  String get tagDaily => 'Daily life';

  @override
  String get tagEtc => 'Other';

  @override
  String get formSubmit => 'Add';

  @override
  String get a11yClose => 'Close';

  @override
  String get a11yAddItem => 'Add item';

  @override
  String get a11yRemoveItem => 'Remove item';

  @override
  String get calendarSave => 'Save';

  @override
  String get calendarPickDateHint => 'Pick a date';

  @override
  String get a11yPrevMonth => 'Previous month';

  @override
  String get a11yNextMonth => 'Next month';

  @override
  String get bundleNameLabel => 'Bundle name';

  @override
  String get bundleNameHint => 'e.g. Study';

  @override
  String get bundleKindLabel => 'Type';

  @override
  String get bundleKindAmount => 'Amount';

  @override
  String get bundleKindTime => 'Time';

  @override
  String bundleItemLabel(int number) {
    return 'Item $number';
  }

  @override
  String get bundleItemNameLabel => 'Item name';

  @override
  String get bundleItemNameHint => 'e.g. Drink water';

  @override
  String get bundlePeriodLabel => 'Period';

  @override
  String get bundlePeriodWeek => 'Week';

  @override
  String get bundlePeriodMonth => 'Month';

  @override
  String get bundleWeekTargetLabel => 'Weekly goal';

  @override
  String get bundleMonthTargetLabel => 'Monthly goal';

  @override
  String get bundleTargetHint => 'e.g. 700';

  @override
  String get bundleUnitLabel => 'Unit';

  @override
  String get bundleUnitHint => 'e.g. ml';

  @override
  String get bundleStepLabel => 'Step per tap';

  @override
  String get bundleStepHint => 'e.g. 100';

  @override
  String get bundleAddItem => 'Add item';

  @override
  String get bundleSubmit => 'Create';

  @override
  String get bundleMinutes => 'min';

  @override
  String get statsSelectBundle => 'Choose bundle';

  @override
  String get statsPickBundleHint => 'Pick a goal bundle';

  @override
  String get statsPickBundleBody => 'Choose one from \'Choose bundle\' above';

  @override
  String get statsResultsTitle => 'Results';

  @override
  String get statsNoBundles =>
      'Goal bundles you create with + will show up here';

  @override
  String get statsNoWeeklyGoalItems => 'There are no weekly goal items.';

  @override
  String get statsNoMonthlyGoalItems => 'There are no monthly goal items.';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsThisMonth => 'This month';

  @override
  String get statsAchieved => 'Achieved!';

  @override
  String statsItemCount(int count) {
    return '$count items';
  }

  @override
  String get statsWeeklyPerformance => 'Weekly results';

  @override
  String get statsMonthlyPerformance => 'Monthly results';

  @override
  String get statsPickPerformanceHint => 'Tap weekly or monthly results';

  @override
  String get homeBundleSection => 'Goal bundles';

  @override
  String get statsTimerStart => 'Start';

  @override
  String get statsTimerStop => 'Stop';

  @override
  String get a11yDecrease => 'Decrease';

  @override
  String get a11yIncrease => 'Increase';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopCurrency => 'Light';

  @override
  String get shopTabTop => 'Tops';

  @override
  String get shopTabBottom => 'Bottoms';

  @override
  String get shopTabWeapon => 'Weapons';

  @override
  String get shopItemTopWhiteTee => 'White Tee';

  @override
  String get shopItemTopHoodie => 'Hoodie';

  @override
  String get shopItemTopArmor => 'Armor Top';

  @override
  String get shopItemBottomJeans => 'Jeans';

  @override
  String get shopItemBottomSkirt => 'Skirt';

  @override
  String get shopItemBottomArmor => 'Armor Bottoms';

  @override
  String get shopItemWeaponWoodSword => 'Wooden Sword';

  @override
  String get shopItemWeaponBow => 'Bow';

  @override
  String get shopItemWeaponKnightSword => 'Knight\'s Sword';

  @override
  String get shopItemWeaponStaff => 'Staff';

  @override
  String get battleSkeletonName => 'Skeleton';

  @override
  String get battleMonkeySidekickName => 'Monkey sidekick';

  @override
  String get battleMonkeyBossName => 'Monkey boss';

  @override
  String get battleBossBadge => 'BOSS';

  @override
  String get battleBeachBossCleared =>
      'The beach island\'s monkey boss has calmed down!';

  @override
  String get battleGreenBossCleared =>
      'The green island\'s crocodile boss has calmed down!';

  @override
  String get battleVolcanoBossCleared =>
      'The volcano island\'s snake boss has calmed down!';

  @override
  String get battleSnowBossCleared =>
      'The snow island\'s ice king boss has calmed down!';

  @override
  String get monsterNameBat => 'Bat';

  @override
  String get monsterNameGoblin => 'Goblin';

  @override
  String get monsterNameSpider => 'Spider';

  @override
  String get monsterNameSpirit => 'Spirit';

  @override
  String get monsterNameSprout => 'Sprout';

  @override
  String get monsterNameGolem => 'Golem';

  @override
  String get monsterNameFlower => 'Flower';

  @override
  String get monsterNameCroc => 'Crocodile boss';

  @override
  String get monsterNameOgre => 'Ogre';

  @override
  String get monsterNameFirecat => 'Fire cat';

  @override
  String get monsterNamePumpkin => 'Pumpkin';

  @override
  String get monsterNameCrystal => 'Crystal';

  @override
  String get monsterNameSnake => 'Snake boss';

  @override
  String get monsterNameIceImp => 'Ice imp';

  @override
  String get monsterNameWisp => 'Wisp';

  @override
  String get monsterNameIceBear => 'Ice bear';

  @override
  String get monsterNameSnowBeast => 'Snow beast';

  @override
  String get monsterNameIceKing => 'Ice king';

  @override
  String get shopDetailTitle => 'Item details';

  @override
  String get shopBuy => 'Buy';

  @override
  String get shopEquip => 'Equip';

  @override
  String get shopUnequip => 'Unequip';

  @override
  String get shopBadgeOwned => 'Owned';

  @override
  String get shopBadgeEquipped => 'Equipped';

  @override
  String get shopInfoCategory => 'Type';

  @override
  String get shopInfoPrice => 'Price';

  @override
  String get shopNotEnoughLight => 'Not enough Light';

  @override
  String get shopPopupBack => 'Back';

  @override
  String get shopPopupClose => 'Close';

  @override
  String get lightCapReachedNotice =>
      'You\'ve already reached today\'s limit. New tasks won\'t earn Light Power.';

  @override
  String get freeTaskLimitNotice =>
      'Free plan: up to 10 tasks. Upgrade to Premium to remove the limit.';

  @override
  String get freeBundleLimitNotice =>
      'Free plan: up to 3 goal bundles. Upgrade to Premium to remove the limit.';

  @override
  String get tabSocial => 'Social';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabMyHome => 'My Home';

  @override
  String get socialComingSoon => 'Social features are coming soon';

  @override
  String get myHomeDecorate => 'Decorate';

  @override
  String get myHomeSettings => 'Settings';

  @override
  String get myHomeDrawerFurniture => 'Furniture';

  @override
  String get myHomeDrawerWardrobe => 'Wardrobe';

  @override
  String get myHomeDrawerBackground => 'Background';

  @override
  String get myHomeDrawerPet => 'Pet';

  @override
  String get myHomeFurnitureChair => 'Chair';

  @override
  String get myHomeFurnitureSofa => 'Sofa';

  @override
  String get myHomeFurnitureTv => 'TV';

  @override
  String get myHomeFurniturePlant => 'Plant';

  @override
  String get myHomeFurnitureWardrobe => 'Wardrobe';

  @override
  String get myHomeFurnitureLamp => 'Floor Lamp';

  @override
  String get myHomeFurnitureWeaponRack => 'Weapon Rack';

  @override
  String get myHomeThemeWarmWood => 'Warm Wood';

  @override
  String get myHomeThemeOceanBreeze => 'Ocean Breeze';

  @override
  String get myHomeThemeForestCabin => 'Forest Cabin';

  @override
  String get myHomePetComingSoon => 'A cute pet will visit soon';

  @override
  String get myHomePlaced => 'Placed';

  @override
  String get myHomeStored => 'Stored';

  @override
  String get myHomeCloseDrawer => 'Close';

  @override
  String get myHomeWardrobe => 'Wardrobe';

  @override
  String get myHomeBubbleChair => 'Let\'s take a break~ 🪑';

  @override
  String get myHomeBubbleSofa => 'So comfy~ 💤';

  @override
  String get myHomeBubbleTv => 'This is fun! 📺';

  @override
  String get myHomeBubblePlant => 'Grow nice and tall 🌱';

  @override
  String get myHomeAutoBadge => 'AUTO';

  @override
  String get myHomeZoomIn => 'Zoom in';

  @override
  String get myHomeZoomOut => 'Zoom out';

  @override
  String get myHomeZoomWhole => 'Show whole room';

  @override
  String get myHomeTapLine1 => 'Let\'s keep going together today!';

  @override
  String get myHomeTapLine2 => 'This room is getting cozier~';

  @override
  String get myHomeTapLine3 => 'It\'s okay to take a little break!';

  @override
  String get myHomeTapLine4 => 'Shall we try one more task?';

  @override
  String get myHomeTapLine5 => 'Did you call me?';

  @override
  String get myHomeTapLine6 => 'What a lovely day ✨';

  @override
  String get myHomeCarryLine => 'Whoa, this is high!';

  @override
  String get myHomeWardrobeMyClothes => 'My Clothes';

  @override
  String get myHomeWardrobeFilterAll => 'All';

  @override
  String get myHomeWardrobeFilterOwned => 'Owned';

  @override
  String get myHomeWardrobeFilterUnowned => 'Not Owned';

  @override
  String get myHomeWardrobeEquipped => 'Equipped';

  @override
  String myHomeWardrobeItemCount(String tab, int count) {
    return '$tab $count';
  }

  @override
  String get myHomeWardrobeClose => 'Close wardrobe';

  @override
  String get myHomeWeaponShopTitle => 'Weapon Shop';

  @override
  String get myHomeWeaponShopModeShop => 'Shop';

  @override
  String get myHomeWeaponShopOwnedWeapons => 'Owned Weapons';

  @override
  String get myHomeWeaponShopTodayDeals => 'Today\'s Deals';

  @override
  String get myHomeWeaponShopLevelUnlock => 'Level Unlock Weapons';

  @override
  String get myHomeWeaponShopSword => 'Sword';

  @override
  String get myHomeWeaponShopBow => 'Bow';

  @override
  String get myHomeWeaponShopStaff => 'Staff';

  @override
  String get myHomeWeaponShopSale => 'Sale';

  @override
  String get myHomeWeaponShopSteelSword => 'Steel Sword';

  @override
  String get myHomeWeaponShopMagicStaff => 'Magic Staff';

  @override
  String get myHomeWeaponShopHunterBow => 'Hunter\'s Bow';

  @override
  String get myHomeWeaponShopClose => 'Close weapon shop';

  @override
  String myHomeWeaponShopOwnedEquipped(int level) {
    return 'Lv.$level · Equipped / Upgrade ↑';
  }

  @override
  String myHomeWeaponShopOwnedUpgrade(int level) {
    return 'Lv.$level · Upgrade ↑';
  }

  @override
  String get myHomeWeaponLevelUpTitle => 'Weapon Level Up';

  @override
  String get myHomeWeaponLevelUpBack => '< To Shop';

  @override
  String get myHomeWeaponLevelUpAttack => 'Attack';

  @override
  String get myHomeWeaponLevelUpBossDamage => 'Bonus Boss Damage';

  @override
  String get myHomeWeaponLevelUpTodoBonus => 'Todo Completion Bonus';

  @override
  String myHomeWeaponLevelUpRequiredCost(int cost, String currency) {
    return 'Cost $cost $currency';
  }

  @override
  String myHomeWeaponLevelUpOwned(int gold, String currency) {
    return 'Owned $gold $currency';
  }

  @override
  String myHomeWeaponLevelUpAction(int cost) {
    return 'Level Up | $cost';
  }

  @override
  String get myHomeWeaponLevelUpMaxLevel => 'Max Level';

  @override
  String get myHomeWeaponLevelUpMax => 'MAX';

  @override
  String get myHomeWeaponLevelUpEquip => 'Equip';

  @override
  String get myHomeWeaponLevelUpCommon => 'Common';

  @override
  String get myHomeWeaponLevelUpRare => 'Rare';

  @override
  String myHomeWeaponShopLevel(int level) {
    return 'Lv.$level';
  }

  @override
  String myHomeWeaponShopLocked(int level) {
    return 'This weapon unlocks at Lv.$level';
  }

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionNotifications => 'Notifications & Sound';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsIslandName => 'Change island name';

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsResetAll => 'Reset all data';

  @override
  String get settingsResetFirstMessage => 'Do you want to reset all data?';

  @override
  String get settingsResetContinue => 'Continue';

  @override
  String get settingsResetWarningMessage =>
      'All tasks, island progress, light power, and items will be reset';

  @override
  String get settingsResetConfirm => 'Reset';

  @override
  String get settingsResetDone => 'All data has been reset';

  @override
  String get settingsAppDisplayName => '컴플힛 (Complehit)';

  @override
  String get settingsVersion => 'v1.0.0';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsPrivacyBody =>
      'Complehit stores data such as tasks, goals, island progress, and settings only on this device. It does not collect personal information or send it to an external server. Resetting all data deletes the data stored on this device.';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsClose => 'Close';

  @override
  String get settingsBack => 'Back';
}
