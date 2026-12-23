// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => '首页';

  @override
  String get tabCharacter => '角色';

  @override
  String get tabStats => '统计';

  @override
  String get tabSettings => '设置';

  @override
  String adventureDay(int day) {
    return '冒险第$day天';
  }

  @override
  String get pageAll => '全部';

  @override
  String get pageTasks => '待办';

  @override
  String get pageAnalysis => '分析';

  @override
  String todayProgress(int completed, int total) {
    return '今日 $completed/$total 完成';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String completedSectionCount(int count) {
    return '已完成 · $count';
  }

  @override
  String get createQuest => '创建任务';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String get sampleTaskWakeUp => '早上7点起床';

  @override
  String chapterTitle(int number) {
    return '章节$number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total 集';
  }

  @override
  String get characterTagHwano => '华诺 Lv.1000';

  @override
  String get characterTagSeonghi => '成熙 Lv.100';

  @override
  String get characterTagBeobaek => '白白 Lv.1';

  @override
  String get speechHwanoEncourage => '好，再来一个！';

  @override
  String get speechSeonghiEncourage => '做得好！';

  @override
  String get speechWelcomeSeonghi => '你好！';

  @override
  String get speechWelcomeHwano => '欢迎！';

  @override
  String get speechBeobaekMeow => '喵！';

  @override
  String get memoryCardTitle => '找到了1个记忆碎片！';

  @override
  String get memoryCardSubtitle => '已加入记忆图鉴 · 去看看 ›';

  @override
  String get islandSelectDone => '完成';

  @override
  String get allTasksDone => '全部完成！';

  @override
  String get createMenuTask => '创建待办';

  @override
  String get createMenuBundle => '创建目标组';

  @override
  String get createTaskTitle => '新建待办';

  @override
  String get createBundleTitle => '创建目标组';

  @override
  String get formTitleLabel => '标题';

  @override
  String get formChecklistLabel => '详细清单';

  @override
  String get formDateTimeLabel => '日期 · 时间';

  @override
  String get formDateLabel => '日期';

  @override
  String get formTimeLabel => '时间';

  @override
  String get formRepeatLabel => '重复';

  @override
  String get formTagLabel => '标签';

  @override
  String get formTitleHint => '例：晨练';

  @override
  String get formChecklistHint => '输入项目';

  @override
  String get formTagFloatLabel => '选择标签';

  @override
  String get formTagHint => '请选择标签';

  @override
  String get formTimeNone => '未设置';

  @override
  String get formRepeatOff => '不重复';

  @override
  String get formRepeatDaily => '每天';

  @override
  String get formRepeatWeekly => '每周';

  @override
  String get formRepeatMonthly => '每月';

  @override
  String get formRepeatYearly => '每年';

  @override
  String repeatWeeklyOn(String weekday) {
    return '每周$weekday';
  }

  @override
  String repeatMonthlyOn(int day) {
    return '每月$day日';
  }

  @override
  String repeatYearlyOn(int month, int day) {
    return '每年$month月$day日';
  }

  @override
  String get noTasksToday => '今天没有待办事项。点 + 创建一个吧';

  @override
  String get tagExercise => '运动';

  @override
  String get tagStudy => '学习';

  @override
  String get tagHealth => '健康';

  @override
  String get tagDaily => '日常';

  @override
  String get tagEtc => '其他';

  @override
  String get formSubmit => '添加';

  @override
  String get a11yClose => '关闭';

  @override
  String get a11yAddItem => '添加项目';

  @override
  String get a11yRemoveItem => '删除项目';

  @override
  String get calendarSave => '保存';

  @override
  String get calendarPickDateHint => '请选择日期';

  @override
  String get a11yPrevMonth => '上个月';

  @override
  String get a11yNextMonth => '下个月';

  @override
  String get bundleNameLabel => '目标组名称';

  @override
  String get bundleNameHint => '例：学习';

  @override
  String get bundleKindLabel => '类型';

  @override
  String get bundleKindAmount => '数量';

  @override
  String get bundleKindTime => '时间';

  @override
  String bundleItemLabel(int number) {
    return '项目 $number';
  }

  @override
  String get bundleItemNameLabel => '项目名称';

  @override
  String get bundleItemNameHint => '例：喝水';

  @override
  String get bundlePeriodLabel => '周期';

  @override
  String get bundlePeriodWeek => '周';

  @override
  String get bundlePeriodMonth => '月';

  @override
  String get bundleWeekTargetLabel => '每周目标';

  @override
  String get bundleMonthTargetLabel => '每月目标';

  @override
  String get bundleTargetHint => '例：700';

  @override
  String get bundleUnitLabel => '单位';

  @override
  String get bundleUnitHint => '例：ml';

  @override
  String get bundleStepLabel => '每次增减量';

  @override
  String get bundleStepHint => '例：100';

  @override
  String get bundleAddItem => '添加项目';

  @override
  String get bundleSubmit => '创建';

  @override
  String get bundleMinutes => '分钟';

  @override
  String get statsSelectBundle => '选择目标组';

  @override
  String get statsPickBundleHint => '请选择一个目标组';

  @override
  String get statsPickBundleBody => '请在上方的“选择目标组”中选择';

  @override
  String get statsResultsTitle => '结果';

  @override
  String get statsNoBundles => '用 + 创建的目标组会显示在这里';

  @override
  String get statsNoWeeklyGoalItems => '没有每周目标项目。';

  @override
  String get statsNoMonthlyGoalItems => '没有每月目标项目。';

  @override
  String get statsThisWeek => '本周';

  @override
  String get statsThisMonth => '本月';

  @override
  String get statsAchieved => '已达成！';

  @override
  String statsItemCount(int count) {
    return '$count 个项目';
  }

  @override
  String get statsWeeklyPerformance => '查看每周成果';

  @override
  String get statsMonthlyPerformance => '查看每月成果';

  @override
  String get statsPickPerformanceHint => '请点按每周或每月成果';

  @override
  String get homeBundleSection => '目标组';

  @override
  String get statsTimerStart => '开始';

  @override
  String get statsTimerStop => '停止';

  @override
  String get a11yDecrease => '减少';

  @override
  String get a11yIncrease => '增加';

  @override
  String get shopTitle => '商店';

  @override
  String get shopCurrency => '光之力';

  @override
  String get shopTabTop => '上衣';

  @override
  String get shopTabBottom => '下装';

  @override
  String get shopTabWeapon => '武器';

  @override
  String get shopItemTopWhiteTee => '白T恤';

  @override
  String get shopItemTopHoodie => '连帽衫';

  @override
  String get shopItemTopArmor => '铠甲上衣';

  @override
  String get shopItemBottomJeans => '牛仔裤';

  @override
  String get shopItemBottomSkirt => '裙子';

  @override
  String get shopItemBottomArmor => '铠甲下装';

  @override
  String get shopItemWeaponWoodSword => '木剑';

  @override
  String get shopItemWeaponBow => '弓';

  @override
  String get shopItemWeaponKnightSword => '骑士之剑';

  @override
  String get shopItemWeaponStaff => '法杖';

  @override
  String get battleSkeletonName => '骷髅';

  @override
  String get battleMonkeySidekickName => '猴子手下';

  @override
  String get battleMonkeyBossName => '猴子首领';

  @override
  String get battleBossBadge => 'BOSS';

  @override
  String get battleBeachBossCleared => '海滩岛的猴子首领平静下来了！';

  @override
  String get battleGreenBossCleared => '绿色岛的鳄鱼首领平静下来了！';

  @override
  String get battleVolcanoBossCleared => '火山岛的蛇首领平静下来了！';

  @override
  String get battleSnowBossCleared => '雪岛的冰王首领平静下来了！';

  @override
  String get monsterNameBat => '蝙蝠';

  @override
  String get monsterNameGoblin => '哥布林';

  @override
  String get monsterNameSpider => '蜘蛛';

  @override
  String get monsterNameSpirit => '精灵';

  @override
  String get monsterNameSprout => '新芽';

  @override
  String get monsterNameGolem => '石魔';

  @override
  String get monsterNameFlower => '花';

  @override
  String get monsterNameCroc => '鳄鱼首领';

  @override
  String get monsterNameOgre => '食人魔';

  @override
  String get monsterNameFirecat => '火焰猫';

  @override
  String get monsterNamePumpkin => '南瓜';

  @override
  String get monsterNameCrystal => '水晶';

  @override
  String get monsterNameSnake => '蛇首领';

  @override
  String get monsterNameIceImp => '冰小鬼';

  @override
  String get monsterNameWisp => '鬼火';

  @override
  String get monsterNameIceBear => '冰熊';

  @override
  String get monsterNameSnowBeast => '雪怪';

  @override
  String get monsterNameIceKing => '冰王';

  @override
  String get shopDetailTitle => '物品信息';

  @override
  String get shopBuy => '购买';

  @override
  String get shopEquip => '装备';

  @override
  String get shopUnequip => '取消装备';

  @override
  String get shopBadgeOwned => '已拥有';

  @override
  String get shopBadgeEquipped => '装备中';

  @override
  String get shopInfoCategory => '类型';

  @override
  String get shopInfoPrice => '价格';

  @override
  String get shopNotEnoughLight => '光之力不足';

  @override
  String get shopPopupBack => '返回';

  @override
  String get shopPopupClose => '关闭';

  @override
  String get lightCapReachedNotice => '已达到今日上限。即使创建新任务也无法获得光之力量。';

  @override
  String get freeTaskLimitNotice => '免费版最多可创建10个待办。升级高级版可解除限制。';

  @override
  String get freeBundleLimitNotice => '免费版最多可创建3个目标组。升级高级版可解除限制。';

  @override
  String get tabSocial => '社交';

  @override
  String get tabCalendar => '日历';

  @override
  String get tabMyHome => '我的家';

  @override
  String get socialComingSoon => '社交功能正在准备中';

  @override
  String get myHomeDecorate => '装扮';

  @override
  String get myHomeSettings => '设置';

  @override
  String get myHomeDrawerFurniture => '家具';

  @override
  String get myHomeDrawerWardrobe => '衣柜';

  @override
  String get myHomeDrawerBackground => '背景';

  @override
  String get myHomeDrawerPet => '宠物';

  @override
  String get myHomeFurnitureChair => '椅子';

  @override
  String get myHomeFurnitureSofa => '沙发';

  @override
  String get myHomeFurnitureTv => '电视';

  @override
  String get myHomeFurniturePlant => '盆栽';

  @override
  String get myHomeFurnitureWardrobe => '衣柜';

  @override
  String get myHomeFurnitureLamp => '落地灯';

  @override
  String get myHomeFurnitureWeaponRack => '武器架';

  @override
  String get myHomeThemeWarmWood => '温暖木色';

  @override
  String get myHomeThemeOceanBreeze => '海洋色';

  @override
  String get myHomeThemeForestCabin => '森林小屋';

  @override
  String get myHomePetComingSoon => '可爱的宠物很快就会来了';

  @override
  String get myHomePlaced => '已摆放';

  @override
  String get myHomeStored => '收纳中';

  @override
  String get myHomeCloseDrawer => '关闭';

  @override
  String get myHomeWardrobe => '衣柜';

  @override
  String get myHomeBubbleChair => '休息一下吧~ 🪑';

  @override
  String get myHomeBubbleSofa => '好软和~ 💤';

  @override
  String get myHomeBubbleTv => '真有趣！ 📺';

  @override
  String get myHomeBubblePlant => '快快长大 🌱';

  @override
  String get myHomeAutoBadge => 'AUTO';

  @override
  String get myHomeZoomIn => '放大';

  @override
  String get myHomeZoomOut => '缩小';

  @override
  String get myHomeZoomWhole => '查看整个房间';

  @override
  String get myHomeTapLine1 => '今天也一起加油！';

  @override
  String get myHomeTapLine2 => '房间越来越温馨了~';

  @override
  String get myHomeTapLine3 => '休息一下再走也没关系！';

  @override
  String get myHomeTapLine4 => '要不要再完成一件事？';

  @override
  String get myHomeTapLine5 => '叫我了吗？';

  @override
  String get myHomeTapLine6 => '心情愉快的一天 ✨';

  @override
  String get myHomeCarryLine => '哎呀，好高！';

  @override
  String get myHomeWardrobeMyClothes => '我的衣服';

  @override
  String get myHomeWardrobeFilterAll => '全部';

  @override
  String get myHomeWardrobeFilterOwned => '已拥有';

  @override
  String get myHomeWardrobeFilterUnowned => '未拥有';

  @override
  String get myHomeWardrobeEquipped => '穿戴中';

  @override
  String myHomeWardrobeItemCount(String tab, int count) {
    return '$tab $count个';
  }

  @override
  String get myHomeWardrobeClose => '关闭衣柜';

  @override
  String get myHomeWeaponShopTitle => '武器交易所';

  @override
  String get myHomeWeaponShopModeShop => '交易所';

  @override
  String get myHomeWeaponShopOwnedWeapons => '已拥有的武器';

  @override
  String get myHomeWeaponShopTodayDeals => '今日交易';

  @override
  String get myHomeWeaponShopLevelUnlock => '等级解锁武器';

  @override
  String get myHomeWeaponShopSword => '剑';

  @override
  String get myHomeWeaponShopBow => '弓';

  @override
  String get myHomeWeaponShopStaff => '法杖';

  @override
  String get myHomeWeaponShopSale => '特价';

  @override
  String get myHomeWeaponShopSteelSword => '钢剑';

  @override
  String get myHomeWeaponShopMagicStaff => '魔法法杖';

  @override
  String get myHomeWeaponShopHunterBow => '猎人的弓';

  @override
  String get myHomeWeaponShopClose => '关闭武器交易所';

  @override
  String myHomeWeaponShopOwnedEquipped(int level) {
    return 'Lv.$level · 装备中 / 强化 ↑';
  }

  @override
  String myHomeWeaponShopOwnedUpgrade(int level) {
    return 'Lv.$level · 强化 ↑';
  }

  @override
  String get myHomeWeaponLevelUpTitle => '武器升级';

  @override
  String get myHomeWeaponLevelUpBack => '< 返回交易所';

  @override
  String get myHomeWeaponLevelUpAttack => '攻击力';

  @override
  String get myHomeWeaponLevelUpBossDamage => '首领额外伤害';

  @override
  String get myHomeWeaponLevelUpTodoBonus => '待办完成奖励';

  @override
  String myHomeWeaponLevelUpRequiredCost(int cost, String currency) {
    return '所需费用 $cost $currency';
  }

  @override
  String myHomeWeaponLevelUpOwned(int gold, String currency) {
    return '持有 $gold $currency';
  }

  @override
  String myHomeWeaponLevelUpAction(int cost) {
    return '升级 | $cost';
  }

  @override
  String get myHomeWeaponLevelUpMaxLevel => '已达最高等级';

  @override
  String get myHomeWeaponLevelUpMax => 'MAX';

  @override
  String get myHomeWeaponLevelUpEquip => '装备';

  @override
  String get myHomeWeaponLevelUpCommon => '普通';

  @override
  String get myHomeWeaponLevelUpRare => '稀有';

  @override
  String myHomeWeaponShopLevel(int level) {
    return 'Lv.$level';
  }

  @override
  String myHomeWeaponShopLocked(int level) {
    return '该武器将在 Lv.$level 解锁';
  }

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionNotifications => '通知和声音';

  @override
  String get settingsSectionData => '数据';

  @override
  String get settingsSectionAbout => '应用信息';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsIslandName => '更改岛屿名称';

  @override
  String get settingsDailyReminder => '每日提醒';

  @override
  String get settingsReminderTime => '提醒时间';

  @override
  String get settingsSoundEffects => '音效';

  @override
  String get settingsResetAll => '重置所有数据';

  @override
  String get settingsResetFirstMessage => '要重置所有数据吗？';

  @override
  String get settingsResetContinue => '继续';

  @override
  String get settingsResetWarningMessage => '所有待办、岛屿进度、光之力和物品都将被重置';

  @override
  String get settingsResetConfirm => '重置';

  @override
  String get settingsResetDone => '所有数据已重置';

  @override
  String get settingsAppDisplayName => '컴플힛 (Complehit)';

  @override
  String get settingsVersion => 'v1.0.0';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsPrivacyBody =>
      'Complehit 仅在本设备上保存待办、目标、岛屿进度和设置等数据，不会收集个人信息，也不会将其发送到外部服务器。重置所有数据会删除保存在本设备上的数据。';

  @override
  String get settingsCancel => '取消';

  @override
  String get settingsSave => '保存';

  @override
  String get settingsClose => '关闭';

  @override
  String get settingsBack => '返回';
}
