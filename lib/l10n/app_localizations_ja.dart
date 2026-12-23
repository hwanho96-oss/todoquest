// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Todoquest';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabCharacter => 'キャラクター';

  @override
  String get tabStats => '統計';

  @override
  String get tabSettings => '設定';

  @override
  String adventureDay(int day) {
    return '冒険$day日目';
  }

  @override
  String get pageAll => 'すべて';

  @override
  String get pageTasks => 'タスク';

  @override
  String get pageAnalysis => '分析';

  @override
  String todayProgress(int completed, int total) {
    return '今日 $completed/$total 完了';
  }

  @override
  String goldProgress(int current, int goal) {
    return '$current/$goal';
  }

  @override
  String completedSectionCount(int count) {
    return '完了 · $count';
  }

  @override
  String get createQuest => 'クエスト作成';

  @override
  String get defaultIslandName => 'Todoquest';

  @override
  String get sampleTaskWakeUp => '朝7時に起きる';

  @override
  String chapterTitle(int number) {
    return 'チャプター$number';
  }

  @override
  String chapterEpisodeSub(int current, int total) {
    return '$current/$total エピソード';
  }

  @override
  String get characterTagHwano => 'ファノ Lv.1000';

  @override
  String get characterTagSeonghi => 'ソンヒ Lv.100';

  @override
  String get characterTagBeobaek => 'ボベキ Lv.1';

  @override
  String get speechHwanoEncourage => 'よし、もう一つ！';

  @override
  String get speechSeonghiEncourage => 'よくやった！';

  @override
  String get speechWelcomeSeonghi => 'こんにちは！';

  @override
  String get speechWelcomeHwano => 'おかえり！';

  @override
  String get speechBeobaekMeow => 'にゃ！';

  @override
  String get memoryCardTitle => '記憶のかけらを1つ見つけました！';

  @override
  String get memoryCardSubtitle => '記憶図鑑に追加されました · 見に行く ›';

  @override
  String get islandSelectDone => '完了';

  @override
  String get allTasksDone => 'すべて完了！';

  @override
  String get createMenuTask => 'やることを作る';

  @override
  String get createMenuBundle => '目標セットを作る';

  @override
  String get createTaskTitle => 'やることを作成';

  @override
  String get createBundleTitle => '目標セットを作る';

  @override
  String get formTitleLabel => 'タイトル';

  @override
  String get formChecklistLabel => 'チェックリスト';

  @override
  String get formDateTimeLabel => '日付 · 時間';

  @override
  String get formDateLabel => '日付';

  @override
  String get formTimeLabel => '時間';

  @override
  String get formRepeatLabel => '繰り返し';

  @override
  String get formTagLabel => 'タグ';

  @override
  String get formTitleHint => '例: 朝の運動';

  @override
  String get formChecklistHint => '項目を入力';

  @override
  String get formTagFloatLabel => 'タグを選択';

  @override
  String get formTagHint => 'タグを選んでください';

  @override
  String get formTimeNone => '指定なし';

  @override
  String get formRepeatOff => '繰り返さない';

  @override
  String get formRepeatDaily => '毎日';

  @override
  String get formRepeatWeekly => '毎週';

  @override
  String get formRepeatMonthly => '毎月';

  @override
  String get formRepeatYearly => '毎年';

  @override
  String repeatWeeklyOn(String weekday) {
    return '毎週$weekday';
  }

  @override
  String repeatMonthlyOn(int day) {
    return '毎月$day日';
  }

  @override
  String repeatYearlyOn(int month, int day) {
    return '毎年$month月$day日';
  }

  @override
  String get noTasksToday => '今日のタスクはありません。+ で作成しましょう';

  @override
  String get tagExercise => '運動';

  @override
  String get tagStudy => '勉強';

  @override
  String get tagHealth => '健康';

  @override
  String get tagDaily => '日常';

  @override
  String get tagEtc => 'その他';

  @override
  String get formSubmit => '登録';

  @override
  String get a11yClose => '閉じる';

  @override
  String get a11yAddItem => '項目を追加';

  @override
  String get a11yRemoveItem => '項目を削除';

  @override
  String get calendarSave => '保存';

  @override
  String get calendarPickDateHint => '日付を選んでください';

  @override
  String get a11yPrevMonth => '前の月';

  @override
  String get a11yNextMonth => '次の月';

  @override
  String get bundleNameLabel => 'セット名';

  @override
  String get bundleNameHint => '例: 勉強';

  @override
  String get bundleKindLabel => '種類';

  @override
  String get bundleKindAmount => '量';

  @override
  String get bundleKindTime => '時間';

  @override
  String bundleItemLabel(int number) {
    return '項目 $number';
  }

  @override
  String get bundleItemNameLabel => '項目名';

  @override
  String get bundleItemNameHint => '例: 水を飲む';

  @override
  String get bundlePeriodLabel => '期間';

  @override
  String get bundlePeriodWeek => '週';

  @override
  String get bundlePeriodMonth => '月';

  @override
  String get bundleWeekTargetLabel => '週の目標量';

  @override
  String get bundleMonthTargetLabel => '月の目標量';

  @override
  String get bundleTargetHint => '例: 700';

  @override
  String get bundleUnitLabel => '単位';

  @override
  String get bundleUnitHint => '例: ml';

  @override
  String get bundleStepLabel => '1回の増減量';

  @override
  String get bundleStepHint => '例: 100';

  @override
  String get bundleAddItem => '項目を追加';

  @override
  String get bundleSubmit => '作成';

  @override
  String get bundleMinutes => '分';

  @override
  String get statsSelectBundle => '目標セットを選択';

  @override
  String get statsPickBundleHint => '目標セットを選んでください';

  @override
  String get statsPickBundleBody => '上の「目標セットを選択」から選んでください';

  @override
  String get statsResultsTitle => '結果';

  @override
  String get statsNoBundles => '+ で作った目標セットがここに表示されます';

  @override
  String get statsNoWeeklyGoalItems => '週間の目標項目がありません。';

  @override
  String get statsNoMonthlyGoalItems => '月間の目標項目がありません。';

  @override
  String get statsThisWeek => '今週';

  @override
  String get statsThisMonth => '今月';

  @override
  String get statsAchieved => '達成！';

  @override
  String statsItemCount(int count) {
    return '$count項目';
  }

  @override
  String get statsWeeklyPerformance => '週間の成果を見る';

  @override
  String get statsMonthlyPerformance => '月間の成果を見る';

  @override
  String get statsPickPerformanceHint => '週間または月間の成果をタップしてください';

  @override
  String get homeBundleSection => '目標セット';

  @override
  String get statsTimerStart => '開始';

  @override
  String get statsTimerStop => '停止';

  @override
  String get a11yDecrease => '減らす';

  @override
  String get a11yIncrease => '増やす';

  @override
  String get shopTitle => 'ショップ';

  @override
  String get shopCurrency => '光の力';

  @override
  String get shopTabTop => 'トップス';

  @override
  String get shopTabBottom => 'ボトムス';

  @override
  String get shopTabWeapon => '武器';

  @override
  String get shopItemTopWhiteTee => '白Tシャツ';

  @override
  String get shopItemTopHoodie => 'パーカー';

  @override
  String get shopItemTopArmor => '鎧の上衣';

  @override
  String get shopItemBottomJeans => 'ジーンズ';

  @override
  String get shopItemBottomSkirt => 'スカート';

  @override
  String get shopItemBottomArmor => '鎧の下衣';

  @override
  String get shopItemWeaponWoodSword => '木の剣';

  @override
  String get shopItemWeaponBow => '弓';

  @override
  String get shopItemWeaponKnightSword => '騎士の剣';

  @override
  String get shopItemWeaponStaff => '杖';

  @override
  String get battleSkeletonName => 'スケルトン';

  @override
  String get battleMonkeySidekickName => 'サルの手下';

  @override
  String get battleMonkeyBossName => 'サルのボス';

  @override
  String get battleBossBadge => 'BOSS';

  @override
  String get battleBeachBossCleared => 'ビーチ島のサルのボスがおとなしくなりました！';

  @override
  String get battleGreenBossCleared => '緑の島のワニのボスがおとなしくなりました！';

  @override
  String get battleVolcanoBossCleared => '火山島のヘビのボスがおとなしくなりました！';

  @override
  String get battleSnowBossCleared => '雪の島の氷の王のボスがおとなしくなりました！';

  @override
  String get monsterNameBat => 'コウモリ';

  @override
  String get monsterNameGoblin => 'ゴブリン';

  @override
  String get monsterNameSpider => 'クモ';

  @override
  String get monsterNameSpirit => '精霊';

  @override
  String get monsterNameSprout => '新芽';

  @override
  String get monsterNameGolem => 'ゴーレム';

  @override
  String get monsterNameFlower => '花';

  @override
  String get monsterNameCroc => 'ワニのボス';

  @override
  String get monsterNameOgre => 'オーガ';

  @override
  String get monsterNameFirecat => '炎のネコ';

  @override
  String get monsterNamePumpkin => 'カボチャ';

  @override
  String get monsterNameCrystal => 'クリスタル';

  @override
  String get monsterNameSnake => 'ヘビのボス';

  @override
  String get monsterNameIceImp => '氷の小鬼';

  @override
  String get monsterNameWisp => 'ウィスプ';

  @override
  String get monsterNameIceBear => '氷のクマ';

  @override
  String get monsterNameSnowBeast => '雪の怪物';

  @override
  String get monsterNameIceKing => '氷の王';

  @override
  String get shopDetailTitle => 'アイテム情報';

  @override
  String get shopBuy => '購入する';

  @override
  String get shopEquip => '装備する';

  @override
  String get shopUnequip => '装備を外す';

  @override
  String get shopBadgeOwned => '所持中';

  @override
  String get shopBadgeEquipped => '装備中';

  @override
  String get shopInfoCategory => '種類';

  @override
  String get shopInfoPrice => '価格';

  @override
  String get shopNotEnoughLight => '光の力が足りません';

  @override
  String get shopPopupBack => '戻る';

  @override
  String get shopPopupClose => '閉じる';

  @override
  String get lightCapReachedNotice => '今日の上限に達しています。新しいタスクを作っても光の力はもらえません。';

  @override
  String get freeTaskLimitNotice => '無料プランではタスクを10個まで作れます。プレミアムで制限を解除できます。';

  @override
  String get freeBundleLimitNotice => '無料プランでは目標セットを3個まで作れます。プレミアムで制限を解除できます。';

  @override
  String get tabSocial => 'ソーシャル';

  @override
  String get tabCalendar => 'カレンダー';

  @override
  String get tabMyHome => 'マイホーム';

  @override
  String get socialComingSoon => 'ソーシャル機能は準備中です';

  @override
  String get myHomeDecorate => '模様替え';

  @override
  String get myHomeSettings => '設定';

  @override
  String get myHomeDrawerFurniture => '家具';

  @override
  String get myHomeDrawerWardrobe => 'クローゼット';

  @override
  String get myHomeDrawerBackground => '背景';

  @override
  String get myHomeDrawerPet => 'ペット';

  @override
  String get myHomeFurnitureChair => '椅子';

  @override
  String get myHomeFurnitureSofa => 'ソファ';

  @override
  String get myHomeFurnitureTv => 'テレビ';

  @override
  String get myHomeFurniturePlant => '植木鉢';

  @override
  String get myHomeFurnitureWardrobe => 'クローゼット';

  @override
  String get myHomeFurnitureLamp => 'スタンドライト';

  @override
  String get myHomeFurnitureWeaponRack => '武器ラック';

  @override
  String get myHomeThemeWarmWood => 'あたたかい木';

  @override
  String get myHomeThemeOceanBreeze => '海の色';

  @override
  String get myHomeThemeForestCabin => '森の小屋';

  @override
  String get myHomePetComingSoon => 'かわいいペットがもうすぐやってきます';

  @override
  String get myHomePlaced => '配置済み';

  @override
  String get myHomeStored => '収納中';

  @override
  String get myHomeCloseDrawer => '閉じる';

  @override
  String get myHomeWardrobe => 'クローゼット';

  @override
  String get myHomeBubbleChair => 'ちょっと休もう~ 🪑';

  @override
  String get myHomeBubbleSofa => 'ふかふかだ~ 💤';

  @override
  String get myHomeBubbleTv => 'おもしろい！ 📺';

  @override
  String get myHomeBubblePlant => 'すくすく育ってね 🌱';

  @override
  String get myHomeAutoBadge => 'AUTO';

  @override
  String get myHomeZoomIn => '拡大';

  @override
  String get myHomeZoomOut => '縮小';

  @override
  String get myHomeZoomWhole => '部屋全体を表示';

  @override
  String get myHomeTapLine1 => '今日も一緒にがんばろう！';

  @override
  String get myHomeTapLine2 => '部屋がだんだん居心地よくなるね~';

  @override
  String get myHomeTapLine3 => 'ちょっと休んでいってもいいよ！';

  @override
  String get myHomeTapLine4 => 'やること、もう一つだけやってみる？';

  @override
  String get myHomeTapLine5 => '呼んだ？';

  @override
  String get myHomeTapLine6 => '気分のいい一日だね ✨';

  @override
  String get myHomeCarryLine => 'おっと、高い！';

  @override
  String get myHomeWardrobeMyClothes => 'マイ服';

  @override
  String get myHomeWardrobeFilterAll => 'すべて';

  @override
  String get myHomeWardrobeFilterOwned => '所持中';

  @override
  String get myHomeWardrobeFilterUnowned => '未所持';

  @override
  String get myHomeWardrobeEquipped => '装備中';

  @override
  String myHomeWardrobeItemCount(String tab, int count) {
    return '$tab $count個';
  }

  @override
  String get myHomeWardrobeClose => 'クローゼットを閉じる';

  @override
  String get myHomeWeaponShopTitle => '武器取引所';

  @override
  String get myHomeWeaponShopModeShop => '取引所';

  @override
  String get myHomeWeaponShopOwnedWeapons => '所持武器';

  @override
  String get myHomeWeaponShopTodayDeals => '本日の取引';

  @override
  String get myHomeWeaponShopLevelUnlock => 'レベル解放武器';

  @override
  String get myHomeWeaponShopSword => '剣';

  @override
  String get myHomeWeaponShopBow => '弓';

  @override
  String get myHomeWeaponShopStaff => '杖';

  @override
  String get myHomeWeaponShopSale => '特価';

  @override
  String get myHomeWeaponShopSteelSword => '鋼の剣';

  @override
  String get myHomeWeaponShopMagicStaff => '魔法の杖';

  @override
  String get myHomeWeaponShopHunterBow => '狩人の弓';

  @override
  String get myHomeWeaponShopClose => '武器取引所を閉じる';

  @override
  String myHomeWeaponShopOwnedEquipped(int level) {
    return 'Lv.$level · 装備中 / 強化 ↑';
  }

  @override
  String myHomeWeaponShopOwnedUpgrade(int level) {
    return 'Lv.$level · 強化 ↑';
  }

  @override
  String get myHomeWeaponLevelUpTitle => '武器レベルアップ';

  @override
  String get myHomeWeaponLevelUpBack => '< 取引所へ';

  @override
  String get myHomeWeaponLevelUpAttack => '攻撃力';

  @override
  String get myHomeWeaponLevelUpBossDamage => 'ボス追加ダメージ';

  @override
  String get myHomeWeaponLevelUpTodoBonus => 'ToDo完了ボーナス';

  @override
  String myHomeWeaponLevelUpRequiredCost(int cost, String currency) {
    return '必要コスト $cost $currency';
  }

  @override
  String myHomeWeaponLevelUpOwned(int gold, String currency) {
    return '所持 $gold $currency';
  }

  @override
  String myHomeWeaponLevelUpAction(int cost) {
    return 'レベルアップ | $cost';
  }

  @override
  String get myHomeWeaponLevelUpMaxLevel => '最大レベル';

  @override
  String get myHomeWeaponLevelUpMax => 'MAX';

  @override
  String get myHomeWeaponLevelUpEquip => '装備する';

  @override
  String get myHomeWeaponLevelUpCommon => 'ノーマル';

  @override
  String get myHomeWeaponLevelUpRare => 'レア';

  @override
  String myHomeWeaponShopLevel(int level) {
    return 'Lv.$level';
  }

  @override
  String myHomeWeaponShopLocked(int level) {
    return 'Lv.$levelで解放される武器です';
  }

  @override
  String get settingsSectionGeneral => '一般';

  @override
  String get settingsSectionNotifications => '通知とサウンド';

  @override
  String get settingsSectionData => 'データ';

  @override
  String get settingsSectionAbout => 'アプリ情報';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSystem => 'システムのデフォルト';

  @override
  String get settingsLanguageKorean => '한국어';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageJapanese => '日本語';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsIslandName => '島の名前を変更';

  @override
  String get settingsDailyReminder => '毎日のリマインダー';

  @override
  String get settingsReminderTime => 'リマインダーの時刻';

  @override
  String get settingsSoundEffects => '効果音';

  @override
  String get settingsResetAll => 'すべてのデータを初期化';

  @override
  String get settingsResetFirstMessage => 'すべてのデータを初期化しますか？';

  @override
  String get settingsResetContinue => '続ける';

  @override
  String get settingsResetWarningMessage => 'すべてのタスク、島の進行状況、光の力、アイテムが初期化されます';

  @override
  String get settingsResetConfirm => '初期化';

  @override
  String get settingsResetDone => 'すべてのデータを初期化しました';

  @override
  String get settingsAppDisplayName => '컴플힛 (Complehit)';

  @override
  String get settingsVersion => 'v1.0.0';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsPrivacyBody =>
      'Complehitは、タスク、目標、島の進行状況、設定などのデータをこの端末にのみ保存します。個人情報を収集したり、外部サーバーに送信したりすることはありません。すべてのデータを初期化すると、端末に保存されたデータが削除されます。';

  @override
  String get settingsCancel => 'キャンセル';

  @override
  String get settingsSave => '保存';

  @override
  String get settingsClose => '閉じる';

  @override
  String get settingsBack => '戻る';
}
