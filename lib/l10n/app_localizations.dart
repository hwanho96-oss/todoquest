import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'Todoquest'**
  String get appName;

  /// Bottom navigation label for Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom navigation label for Character
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get tabCharacter;

  /// Bottom navigation label for Stats
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// Bottom navigation label for Settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Header label for days since first launch
  ///
  /// In en, this message translates to:
  /// **'Adventure day {day}'**
  String adventureDay(int day);

  /// Home task panel page title for all today's tasks
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pageAll;

  /// Home task panel page title for incomplete tasks
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get pageTasks;

  /// Home task panel page title for analysis
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get pageAnalysis;

  /// Today's completion summary
  ///
  /// In en, this message translates to:
  /// **'Today {completed}/{total} done'**
  String todayProgress(int completed, int total);

  /// Current gold versus goal
  ///
  /// In en, this message translates to:
  /// **'{current}/{goal}'**
  String goldProgress(int current, int goal);

  /// Expanded sheet divider label with completed count
  ///
  /// In en, this message translates to:
  /// **'Completed · {count}'**
  String completedSectionCount(int count);

  /// Semantics label for the floating create button
  ///
  /// In en, this message translates to:
  /// **'Create quest'**
  String get createQuest;

  /// Default island name shown in the home header before onboarding
  ///
  /// In en, this message translates to:
  /// **'Todoquest'**
  String get defaultIslandName;

  /// Starter daily task title seeded on first launch
  ///
  /// In en, this message translates to:
  /// **'Wake up at 7 AM'**
  String get sampleTaskWakeUp;

  /// Chapter pill title on the home island scene
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapterTitle(int number);

  /// Chapter pill episode progress subtitle
  ///
  /// In en, this message translates to:
  /// **'{current}/{total} episodes'**
  String chapterEpisodeSub(int current, int total);

  /// Display-only name tag for Hwano on the home scene
  ///
  /// In en, this message translates to:
  /// **'Hwano Lv.1000'**
  String get characterTagHwano;

  /// Display-only name tag for Seonghi on the home scene
  ///
  /// In en, this message translates to:
  /// **'Seonghi Lv.100'**
  String get characterTagSeonghi;

  /// Display-only name tag for Beobaek on the home scene
  ///
  /// In en, this message translates to:
  /// **'Beobaek Lv.1'**
  String get characterTagBeobaek;

  /// Hwano line in the combined speech bubble on task complete
  ///
  /// In en, this message translates to:
  /// **'Nice, one more!'**
  String get speechHwanoEncourage;

  /// Seonghi line in the combined speech bubble on task complete
  ///
  /// In en, this message translates to:
  /// **'Nice work!'**
  String get speechSeonghiEncourage;

  /// Seonghi welcome line when the app first opens
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get speechWelcomeSeonghi;

  /// Hwano welcome line when the app first opens
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get speechWelcomeHwano;

  /// Beobaek speech bubble on the home scene
  ///
  /// In en, this message translates to:
  /// **'Nya!'**
  String get speechBeobaekMeow;

  /// Home memory card title (visual only)
  ///
  /// In en, this message translates to:
  /// **'You found 1 memory shard!'**
  String get memoryCardTitle;

  /// Home memory card subtitle (visual only, no navigation yet)
  ///
  /// In en, this message translates to:
  /// **'Added to the memory codex · View ›'**
  String get memoryCardSubtitle;

  /// Confirm button for home island selection mode
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get islandSelectDone;

  /// Collapsed tasks page notice when no incomplete tasks remain
  ///
  /// In en, this message translates to:
  /// **'All done!'**
  String get allTasksDone;

  /// Plus menu sheet row that opens the create-task form
  ///
  /// In en, this message translates to:
  /// **'Create a task'**
  String get createMenuTask;

  /// Plus menu sheet row that opens the goal bundle form
  ///
  /// In en, this message translates to:
  /// **'Create a goal bundle'**
  String get createMenuBundle;

  /// Create-task form screen title
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get createTaskTitle;

  /// Goal bundle form screen title
  ///
  /// In en, this message translates to:
  /// **'New goal bundle'**
  String get createBundleTitle;

  /// Create form section label for the task title
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get formTitleLabel;

  /// Create form section label for checklist items
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get formChecklistLabel;

  /// Create form section label for date and time
  ///
  /// In en, this message translates to:
  /// **'Date · Time'**
  String get formDateTimeLabel;

  /// Create form date row label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get formDateLabel;

  /// Create form time row label
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get formTimeLabel;

  /// Create form section label for repeat
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get formRepeatLabel;

  /// Create form section label for tag
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get formTagLabel;

  /// Placeholder for the task title input
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning workout'**
  String get formTitleHint;

  /// Placeholder for the checklist item input
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get formChecklistHint;

  /// Small label above the tag dropdown value
  ///
  /// In en, this message translates to:
  /// **'Select tag'**
  String get formTagFloatLabel;

  /// Tag dropdown placeholder when no tag is selected
  ///
  /// In en, this message translates to:
  /// **'Choose a tag'**
  String get formTagHint;

  /// Time row value when no time is selected
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get formTimeNone;

  /// Repeat row text while the switch is off
  ///
  /// In en, this message translates to:
  /// **'No repeat'**
  String get formRepeatOff;

  /// Repeat option: every day
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get formRepeatDaily;

  /// Repeat option: every week on the start date's weekday
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get formRepeatWeekly;

  /// Repeat option: every month on the start date's day
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get formRepeatMonthly;

  /// Repeat option: every year on the start date's month and day
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get formRepeatYearly;

  /// Hint under the repeat row for weekly repeat
  ///
  /// In en, this message translates to:
  /// **'Every {weekday}'**
  String repeatWeeklyOn(String weekday);

  /// Hint under the repeat row for monthly repeat
  ///
  /// In en, this message translates to:
  /// **'Monthly on day {day}'**
  String repeatMonthlyOn(int day);

  /// Hint under the repeat row for yearly repeat
  ///
  /// In en, this message translates to:
  /// **'Every year on {month}/{day}'**
  String repeatYearlyOn(int month, int day);

  /// Home notice when there are no tasks for today at all
  ///
  /// In en, this message translates to:
  /// **'No tasks today. Tap + to create one'**
  String get noTasksToday;

  /// Task tag: exercise
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get tagExercise;

  /// Task tag: study
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get tagStudy;

  /// Task tag: health
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get tagHealth;

  /// Task tag: daily life
  ///
  /// In en, this message translates to:
  /// **'Daily life'**
  String get tagDaily;

  /// Task tag: other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get tagEtc;

  /// Create form primary submit button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get formSubmit;

  /// Semantics label for close buttons
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get a11yClose;

  /// Semantics label for the checklist add button
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get a11yAddItem;

  /// Semantics label for removing a checklist item or value
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get a11yRemoveItem;

  /// Date picker overlay pill that confirms the selected date
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get calendarSave;

  /// Hint under the date picker overlay header
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get calendarPickDateHint;

  /// Semantics label for the calendar previous-month button
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get a11yPrevMonth;

  /// Semantics label for the calendar next-month button
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get a11yNextMonth;

  /// Goal bundle form: bundle name section label
  ///
  /// In en, this message translates to:
  /// **'Bundle name'**
  String get bundleNameLabel;

  /// Goal bundle form: bundle name placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. Study'**
  String get bundleNameHint;

  /// Goal bundle form: amount / time type section label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get bundleKindLabel;

  /// Goal bundle type option: counted amount
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bundleKindAmount;

  /// Goal bundle type option: minutes of time
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bundleKindTime;

  /// Goal bundle form: goal item card label
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String bundleItemLabel(int number);

  /// Goal item: name field label
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get bundleItemNameLabel;

  /// Goal item: name placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. Drink water'**
  String get bundleItemNameHint;

  /// Goal item: week / month period label
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get bundlePeriodLabel;

  /// Goal item period option: weekly
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get bundlePeriodWeek;

  /// Goal item period option: monthly
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get bundlePeriodMonth;

  /// Goal item: target amount label for a weekly period
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get bundleWeekTargetLabel;

  /// Goal item: target amount label for a monthly period
  ///
  /// In en, this message translates to:
  /// **'Monthly goal'**
  String get bundleMonthTargetLabel;

  /// Goal item: target amount placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. 700'**
  String get bundleTargetHint;

  /// Goal item: unit field label
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get bundleUnitLabel;

  /// Goal item: unit placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. ml'**
  String get bundleUnitHint;

  /// Goal item: amount added or removed per tap
  ///
  /// In en, this message translates to:
  /// **'Step per tap'**
  String get bundleStepLabel;

  /// Goal item: step placeholder
  ///
  /// In en, this message translates to:
  /// **'e.g. 100'**
  String get bundleStepHint;

  /// Goal bundle form: button that adds another goal item
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get bundleAddItem;

  /// Goal bundle form: primary submit button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get bundleSubmit;

  /// Unit suffix for time-type goal values (minutes)
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get bundleMinutes;

  /// Stats tab: calendar header pill that opens the goal bundle picker
  ///
  /// In en, this message translates to:
  /// **'Choose bundle'**
  String get statsSelectBundle;

  /// Stats tab: calendar hint when no bundle is selected
  ///
  /// In en, this message translates to:
  /// **'Pick a goal bundle'**
  String get statsPickBundleHint;

  /// Stats tab: results area message when no bundle is selected
  ///
  /// In en, this message translates to:
  /// **'Choose one from \'Choose bundle\' above'**
  String get statsPickBundleBody;

  /// Stats tab: results section title
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get statsResultsTitle;

  /// Stats tab: empty state when no goal bundles exist
  ///
  /// In en, this message translates to:
  /// **'Goal bundles you create with + will show up here'**
  String get statsNoBundles;

  /// Stats tab: empty state when weekly results has no weekly goal items
  ///
  /// In en, this message translates to:
  /// **'There are no weekly goal items.'**
  String get statsNoWeeklyGoalItems;

  /// Stats tab: empty state when monthly results has no monthly goal items
  ///
  /// In en, this message translates to:
  /// **'There are no monthly goal items.'**
  String get statsNoMonthlyGoalItems;

  /// Stats tab: weekly goal period label
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statsThisWeek;

  /// Stats tab: monthly goal period label
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get statsThisMonth;

  /// Stats tab: pill shown when a goal reaches 100%
  ///
  /// In en, this message translates to:
  /// **'Achieved!'**
  String get statsAchieved;

  /// Stats tab bundle picker: number of goal items in a bundle
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String statsItemCount(int count);

  /// Stats tab: button that shows weekly performance of all goal bundles
  ///
  /// In en, this message translates to:
  /// **'Weekly results'**
  String get statsWeeklyPerformance;

  /// Stats tab: button that shows monthly performance of all goal bundles
  ///
  /// In en, this message translates to:
  /// **'Monthly results'**
  String get statsMonthlyPerformance;

  /// Stats tab: calendar hint before a performance period is chosen
  ///
  /// In en, this message translates to:
  /// **'Tap weekly or monthly results'**
  String get statsPickPerformanceHint;

  /// Expanded task sheet: header of the goal bundle section
  ///
  /// In en, this message translates to:
  /// **'Goal bundles'**
  String get homeBundleSection;

  /// Stats tab: start a time goal stopwatch
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get statsTimerStart;

  /// Stats tab: stop a running time goal stopwatch
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get statsTimerStop;

  /// Accessibility: subtract one step from a goal record
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get a11yDecrease;

  /// Accessibility: add one step to a goal record
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get a11yIncrease;

  /// Shop screen title pill on the character tab
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// Shop currency unit label (light power); never say gold
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get shopCurrency;

  /// Shop category tab: tops / upper wear
  ///
  /// In en, this message translates to:
  /// **'Tops'**
  String get shopTabTop;

  /// Shop category tab: bottoms / lower wear
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get shopTabBottom;

  /// Shop category tab: weapons
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get shopTabWeapon;

  /// Shop item name: white tee
  ///
  /// In en, this message translates to:
  /// **'White Tee'**
  String get shopItemTopWhiteTee;

  /// Shop item name: hoodie
  ///
  /// In en, this message translates to:
  /// **'Hoodie'**
  String get shopItemTopHoodie;

  /// Shop item name: armor top
  ///
  /// In en, this message translates to:
  /// **'Armor Top'**
  String get shopItemTopArmor;

  /// Shop item name: jeans
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get shopItemBottomJeans;

  /// Shop item name: skirt
  ///
  /// In en, this message translates to:
  /// **'Skirt'**
  String get shopItemBottomSkirt;

  /// Shop item name: armor bottoms
  ///
  /// In en, this message translates to:
  /// **'Armor Bottoms'**
  String get shopItemBottomArmor;

  /// Shop item name: wooden sword
  ///
  /// In en, this message translates to:
  /// **'Wooden Sword'**
  String get shopItemWeaponWoodSword;

  /// Shop item name: bow
  ///
  /// In en, this message translates to:
  /// **'Bow'**
  String get shopItemWeaponBow;

  /// Shop item name: knight's sword
  ///
  /// In en, this message translates to:
  /// **'Knight\'s Sword'**
  String get shopItemWeaponKnightSword;

  /// Shop item name: staff
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get shopItemWeaponStaff;

  /// No description provided for @battleSkeletonName.
  ///
  /// In en, this message translates to:
  /// **'Skeleton'**
  String get battleSkeletonName;

  /// No description provided for @battleMonkeySidekickName.
  ///
  /// In en, this message translates to:
  /// **'Monkey sidekick'**
  String get battleMonkeySidekickName;

  /// No description provided for @battleMonkeyBossName.
  ///
  /// In en, this message translates to:
  /// **'Monkey boss'**
  String get battleMonkeyBossName;

  /// No description provided for @battleBossBadge.
  ///
  /// In en, this message translates to:
  /// **'BOSS'**
  String get battleBossBadge;

  /// No description provided for @battleBeachBossCleared.
  ///
  /// In en, this message translates to:
  /// **'The beach island\'s monkey boss has calmed down!'**
  String get battleBeachBossCleared;

  /// No description provided for @battleGreenBossCleared.
  ///
  /// In en, this message translates to:
  /// **'The green island\'s crocodile boss has calmed down!'**
  String get battleGreenBossCleared;

  /// No description provided for @battleVolcanoBossCleared.
  ///
  /// In en, this message translates to:
  /// **'The volcano island\'s snake boss has calmed down!'**
  String get battleVolcanoBossCleared;

  /// No description provided for @battleSnowBossCleared.
  ///
  /// In en, this message translates to:
  /// **'The snow island\'s ice king boss has calmed down!'**
  String get battleSnowBossCleared;

  /// No description provided for @monsterNameBat.
  ///
  /// In en, this message translates to:
  /// **'Bat'**
  String get monsterNameBat;

  /// No description provided for @monsterNameGoblin.
  ///
  /// In en, this message translates to:
  /// **'Goblin'**
  String get monsterNameGoblin;

  /// No description provided for @monsterNameSpider.
  ///
  /// In en, this message translates to:
  /// **'Spider'**
  String get monsterNameSpider;

  /// No description provided for @monsterNameSpirit.
  ///
  /// In en, this message translates to:
  /// **'Spirit'**
  String get monsterNameSpirit;

  /// No description provided for @monsterNameSprout.
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get monsterNameSprout;

  /// No description provided for @monsterNameGolem.
  ///
  /// In en, this message translates to:
  /// **'Golem'**
  String get monsterNameGolem;

  /// No description provided for @monsterNameFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get monsterNameFlower;

  /// No description provided for @monsterNameCroc.
  ///
  /// In en, this message translates to:
  /// **'Crocodile boss'**
  String get monsterNameCroc;

  /// No description provided for @monsterNameOgre.
  ///
  /// In en, this message translates to:
  /// **'Ogre'**
  String get monsterNameOgre;

  /// No description provided for @monsterNameFirecat.
  ///
  /// In en, this message translates to:
  /// **'Fire cat'**
  String get monsterNameFirecat;

  /// No description provided for @monsterNamePumpkin.
  ///
  /// In en, this message translates to:
  /// **'Pumpkin'**
  String get monsterNamePumpkin;

  /// No description provided for @monsterNameCrystal.
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get monsterNameCrystal;

  /// No description provided for @monsterNameSnake.
  ///
  /// In en, this message translates to:
  /// **'Snake boss'**
  String get monsterNameSnake;

  /// No description provided for @monsterNameIceImp.
  ///
  /// In en, this message translates to:
  /// **'Ice imp'**
  String get monsterNameIceImp;

  /// No description provided for @monsterNameWisp.
  ///
  /// In en, this message translates to:
  /// **'Wisp'**
  String get monsterNameWisp;

  /// No description provided for @monsterNameIceBear.
  ///
  /// In en, this message translates to:
  /// **'Ice bear'**
  String get monsterNameIceBear;

  /// No description provided for @monsterNameSnowBeast.
  ///
  /// In en, this message translates to:
  /// **'Snow beast'**
  String get monsterNameSnowBeast;

  /// No description provided for @monsterNameIceKing.
  ///
  /// In en, this message translates to:
  /// **'Ice king'**
  String get monsterNameIceKing;

  /// Shop item detail popup title
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get shopDetailTitle;

  /// Shop detail action: buy item
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopBuy;

  /// Shop detail action: equip owned item
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get shopEquip;

  /// Shop detail action: unequip equipped item
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get shopUnequip;

  /// Shop badge / card label when item is owned
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopBadgeOwned;

  /// Shop badge / card label when item is equipped
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get shopBadgeEquipped;

  /// Shop detail info row: category
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get shopInfoCategory;

  /// Shop detail info row: price
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get shopInfoPrice;

  /// Shop detail message when light power is too low to buy
  ///
  /// In en, this message translates to:
  /// **'Not enough Light'**
  String get shopNotEnoughLight;

  /// Accessibility tooltip for detail popup back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shopPopupBack;

  /// Accessibility tooltip for detail popup close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shopPopupClose;

  /// Create-task notice when today's light power limit is reached
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reached today\'s limit. New tasks won\'t earn Light Power.'**
  String get lightCapReachedNotice;

  /// Snack bar when the free plan task limit blocks adding a task
  ///
  /// In en, this message translates to:
  /// **'Free plan: up to 10 tasks. Upgrade to Premium to remove the limit.'**
  String get freeTaskLimitNotice;

  /// Snack bar when the free plan goal bundle limit blocks adding a bundle
  ///
  /// In en, this message translates to:
  /// **'Free plan: up to 3 goal bundles. Upgrade to Premium to remove the limit.'**
  String get freeBundleLimitNotice;

  /// No description provided for @tabSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get tabSocial;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @tabMyHome.
  ///
  /// In en, this message translates to:
  /// **'My Home'**
  String get tabMyHome;

  /// No description provided for @socialComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Social features are coming soon'**
  String get socialComingSoon;

  /// No description provided for @myHomeDecorate.
  ///
  /// In en, this message translates to:
  /// **'Decorate'**
  String get myHomeDecorate;

  /// No description provided for @myHomeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get myHomeSettings;

  /// No description provided for @myHomeDrawerFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get myHomeDrawerFurniture;

  /// No description provided for @myHomeDrawerWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get myHomeDrawerWardrobe;

  /// No description provided for @myHomeDrawerBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get myHomeDrawerBackground;

  /// No description provided for @myHomeDrawerPet.
  ///
  /// In en, this message translates to:
  /// **'Pet'**
  String get myHomeDrawerPet;

  /// No description provided for @myHomeFurnitureChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get myHomeFurnitureChair;

  /// No description provided for @myHomeFurnitureSofa.
  ///
  /// In en, this message translates to:
  /// **'Sofa'**
  String get myHomeFurnitureSofa;

  /// No description provided for @myHomeFurnitureTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get myHomeFurnitureTv;

  /// No description provided for @myHomeFurniturePlant.
  ///
  /// In en, this message translates to:
  /// **'Plant'**
  String get myHomeFurniturePlant;

  /// No description provided for @myHomeFurnitureWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get myHomeFurnitureWardrobe;

  /// No description provided for @myHomeFurnitureLamp.
  ///
  /// In en, this message translates to:
  /// **'Floor Lamp'**
  String get myHomeFurnitureLamp;

  /// No description provided for @myHomeFurnitureWeaponRack.
  ///
  /// In en, this message translates to:
  /// **'Weapon Rack'**
  String get myHomeFurnitureWeaponRack;

  /// No description provided for @myHomeThemeWarmWood.
  ///
  /// In en, this message translates to:
  /// **'Warm Wood'**
  String get myHomeThemeWarmWood;

  /// No description provided for @myHomeThemeOceanBreeze.
  ///
  /// In en, this message translates to:
  /// **'Ocean Breeze'**
  String get myHomeThemeOceanBreeze;

  /// No description provided for @myHomeThemeForestCabin.
  ///
  /// In en, this message translates to:
  /// **'Forest Cabin'**
  String get myHomeThemeForestCabin;

  /// No description provided for @myHomePetComingSoon.
  ///
  /// In en, this message translates to:
  /// **'A cute pet will visit soon'**
  String get myHomePetComingSoon;

  /// No description provided for @myHomePlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get myHomePlaced;

  /// No description provided for @myHomeStored.
  ///
  /// In en, this message translates to:
  /// **'Stored'**
  String get myHomeStored;

  /// No description provided for @myHomeCloseDrawer.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get myHomeCloseDrawer;

  /// No description provided for @myHomeWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get myHomeWardrobe;

  /// No description provided for @myHomeBubbleChair.
  ///
  /// In en, this message translates to:
  /// **'Let\'s take a break~ 🪑'**
  String get myHomeBubbleChair;

  /// No description provided for @myHomeBubbleSofa.
  ///
  /// In en, this message translates to:
  /// **'So comfy~ 💤'**
  String get myHomeBubbleSofa;

  /// No description provided for @myHomeBubbleTv.
  ///
  /// In en, this message translates to:
  /// **'This is fun! 📺'**
  String get myHomeBubbleTv;

  /// No description provided for @myHomeBubblePlant.
  ///
  /// In en, this message translates to:
  /// **'Grow nice and tall 🌱'**
  String get myHomeBubblePlant;

  /// No description provided for @myHomeAutoBadge.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get myHomeAutoBadge;

  /// No description provided for @myHomeZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get myHomeZoomIn;

  /// No description provided for @myHomeZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get myHomeZoomOut;

  /// No description provided for @myHomeZoomWhole.
  ///
  /// In en, this message translates to:
  /// **'Show whole room'**
  String get myHomeZoomWhole;

  /// No description provided for @myHomeTapLine1.
  ///
  /// In en, this message translates to:
  /// **'Let\'s keep going together today!'**
  String get myHomeTapLine1;

  /// No description provided for @myHomeTapLine2.
  ///
  /// In en, this message translates to:
  /// **'This room is getting cozier~'**
  String get myHomeTapLine2;

  /// No description provided for @myHomeTapLine3.
  ///
  /// In en, this message translates to:
  /// **'It\'s okay to take a little break!'**
  String get myHomeTapLine3;

  /// No description provided for @myHomeTapLine4.
  ///
  /// In en, this message translates to:
  /// **'Shall we try one more task?'**
  String get myHomeTapLine4;

  /// No description provided for @myHomeTapLine5.
  ///
  /// In en, this message translates to:
  /// **'Did you call me?'**
  String get myHomeTapLine5;

  /// No description provided for @myHomeTapLine6.
  ///
  /// In en, this message translates to:
  /// **'What a lovely day ✨'**
  String get myHomeTapLine6;

  /// No description provided for @myHomeCarryLine.
  ///
  /// In en, this message translates to:
  /// **'Whoa, this is high!'**
  String get myHomeCarryLine;

  /// No description provided for @myHomeWardrobeMyClothes.
  ///
  /// In en, this message translates to:
  /// **'My Clothes'**
  String get myHomeWardrobeMyClothes;

  /// No description provided for @myHomeWardrobeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get myHomeWardrobeFilterAll;

  /// No description provided for @myHomeWardrobeFilterOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get myHomeWardrobeFilterOwned;

  /// No description provided for @myHomeWardrobeFilterUnowned.
  ///
  /// In en, this message translates to:
  /// **'Not Owned'**
  String get myHomeWardrobeFilterUnowned;

  /// No description provided for @myHomeWardrobeEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get myHomeWardrobeEquipped;

  /// No description provided for @myHomeWardrobeItemCount.
  ///
  /// In en, this message translates to:
  /// **'{tab} {count}'**
  String myHomeWardrobeItemCount(String tab, int count);

  /// No description provided for @myHomeWardrobeClose.
  ///
  /// In en, this message translates to:
  /// **'Close wardrobe'**
  String get myHomeWardrobeClose;

  /// No description provided for @myHomeWeaponShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Weapon Shop'**
  String get myHomeWeaponShopTitle;

  /// No description provided for @myHomeWeaponShopModeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get myHomeWeaponShopModeShop;

  /// No description provided for @myHomeWeaponShopOwnedWeapons.
  ///
  /// In en, this message translates to:
  /// **'Owned Weapons'**
  String get myHomeWeaponShopOwnedWeapons;

  /// No description provided for @myHomeWeaponShopTodayDeals.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Deals'**
  String get myHomeWeaponShopTodayDeals;

  /// No description provided for @myHomeWeaponShopLevelUnlock.
  ///
  /// In en, this message translates to:
  /// **'Level Unlock Weapons'**
  String get myHomeWeaponShopLevelUnlock;

  /// No description provided for @myHomeWeaponShopSword.
  ///
  /// In en, this message translates to:
  /// **'Sword'**
  String get myHomeWeaponShopSword;

  /// No description provided for @myHomeWeaponShopBow.
  ///
  /// In en, this message translates to:
  /// **'Bow'**
  String get myHomeWeaponShopBow;

  /// No description provided for @myHomeWeaponShopStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get myHomeWeaponShopStaff;

  /// No description provided for @myHomeWeaponShopSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get myHomeWeaponShopSale;

  /// No description provided for @myHomeWeaponShopSteelSword.
  ///
  /// In en, this message translates to:
  /// **'Steel Sword'**
  String get myHomeWeaponShopSteelSword;

  /// No description provided for @myHomeWeaponShopMagicStaff.
  ///
  /// In en, this message translates to:
  /// **'Magic Staff'**
  String get myHomeWeaponShopMagicStaff;

  /// No description provided for @myHomeWeaponShopHunterBow.
  ///
  /// In en, this message translates to:
  /// **'Hunter\'s Bow'**
  String get myHomeWeaponShopHunterBow;

  /// No description provided for @myHomeWeaponShopClose.
  ///
  /// In en, this message translates to:
  /// **'Close weapon shop'**
  String get myHomeWeaponShopClose;

  /// No description provided for @myHomeWeaponShopOwnedEquipped.
  ///
  /// In en, this message translates to:
  /// **'Lv.{level} · Equipped / Upgrade ↑'**
  String myHomeWeaponShopOwnedEquipped(int level);

  /// No description provided for @myHomeWeaponShopOwnedUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Lv.{level} · Upgrade ↑'**
  String myHomeWeaponShopOwnedUpgrade(int level);

  /// No description provided for @myHomeWeaponLevelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Weapon Level Up'**
  String get myHomeWeaponLevelUpTitle;

  /// No description provided for @myHomeWeaponLevelUpBack.
  ///
  /// In en, this message translates to:
  /// **'< To Shop'**
  String get myHomeWeaponLevelUpBack;

  /// No description provided for @myHomeWeaponLevelUpAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get myHomeWeaponLevelUpAttack;

  /// No description provided for @myHomeWeaponLevelUpBossDamage.
  ///
  /// In en, this message translates to:
  /// **'Bonus Boss Damage'**
  String get myHomeWeaponLevelUpBossDamage;

  /// No description provided for @myHomeWeaponLevelUpTodoBonus.
  ///
  /// In en, this message translates to:
  /// **'Todo Completion Bonus'**
  String get myHomeWeaponLevelUpTodoBonus;

  /// No description provided for @myHomeWeaponLevelUpRequiredCost.
  ///
  /// In en, this message translates to:
  /// **'Cost {cost} {currency}'**
  String myHomeWeaponLevelUpRequiredCost(int cost, String currency);

  /// No description provided for @myHomeWeaponLevelUpOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned {gold} {currency}'**
  String myHomeWeaponLevelUpOwned(int gold, String currency);

  /// No description provided for @myHomeWeaponLevelUpAction.
  ///
  /// In en, this message translates to:
  /// **'Level Up | {cost}'**
  String myHomeWeaponLevelUpAction(int cost);

  /// No description provided for @myHomeWeaponLevelUpMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Max Level'**
  String get myHomeWeaponLevelUpMaxLevel;

  /// No description provided for @myHomeWeaponLevelUpMax.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get myHomeWeaponLevelUpMax;

  /// No description provided for @myHomeWeaponLevelUpEquip.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get myHomeWeaponLevelUpEquip;

  /// No description provided for @myHomeWeaponLevelUpCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get myHomeWeaponLevelUpCommon;

  /// No description provided for @myHomeWeaponLevelUpRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get myHomeWeaponLevelUpRare;

  /// No description provided for @myHomeWeaponShopLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv.{level}'**
  String myHomeWeaponShopLevel(int level);

  /// No description provided for @myHomeWeaponShopLocked.
  ///
  /// In en, this message translates to:
  /// **'This weapon unlocks at Lv.{level}'**
  String myHomeWeaponShopLocked(int level);

  /// No description provided for @settingsSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Sound'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get settingsLanguageKorean;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get settingsLanguageJapanese;

  /// No description provided for @settingsLanguageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get settingsLanguageChinese;

  /// No description provided for @settingsIslandName.
  ///
  /// In en, this message translates to:
  /// **'Change island name'**
  String get settingsIslandName;

  /// No description provided for @settingsDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsDailyReminder;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get settingsResetAll;

  /// No description provided for @settingsResetFirstMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to reset all data?'**
  String get settingsResetFirstMessage;

  /// No description provided for @settingsResetContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsResetContinue;

  /// No description provided for @settingsResetWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'All tasks, island progress, light power, and items will be reset'**
  String get settingsResetWarningMessage;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'All data has been reset'**
  String get settingsResetDone;

  /// No description provided for @settingsAppDisplayName.
  ///
  /// In en, this message translates to:
  /// **'컴플힛 (Complehit)'**
  String get settingsAppDisplayName;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'v1.0.0'**
  String get settingsVersion;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Complehit stores data such as tasks, goals, island progress, and settings only on this device. It does not collect personal information or send it to an external server. Resetting all data deletes the data stored on this device.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @settingsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settingsClose;

  /// No description provided for @settingsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get settingsBack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
