import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Text style tokens. Prefer [AppColors] via [TextStyle.copyWith] for color.
///
/// Body styles use Noto Sans KR (Google Fonts). Header stats use bundled
/// Pretendard SemiBold.
abstract final class AppTextStyles {
  static const String pretendardFamily = 'Pretendard';

  /// Bottom navigation bar label size.
  static const double navBarLabelFontSize = 12;

  static TextStyle get title => GoogleFonts.notoSansKr(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get body => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.4,
      );

  static TextStyle get caption => GoogleFonts.notoSansKr(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.3,
      );

  static TextStyle get label => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
      );

  /// Incomplete / completed task card title.
  static TextStyle get cardTitle => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      );

  /// Task card time line.
  static TextStyle get cardTime => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  /// Task card memo line.
  static TextStyle get cardMemo => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );

  /// Reward pill `+N` text.
  static TextStyle get reward => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w700,
      );

  /// Home header adventure-day / gold numbers (Pretendard SemiBold 10).
  /// Line height 22px for adventure day; gold may [copyWith] height 15.43/10.
  static TextStyle get headerStat => const TextStyle(
        fontFamily: pretendardFamily,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 22 / 10,
      );

  /// Chapter pill title (e.g. chapter name).
  static TextStyle get chapterTitle => GoogleFonts.notoSansKr(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      );

  /// Chapter pill subtitle (e.g. episode progress).
  static TextStyle get chapterSub => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );

  /// Character name tag.
  static TextStyle get nameTag => GoogleFonts.notoSansKr(
        fontSize: 10,
        fontWeight: FontWeight.w700,
      );

  /// Speech bubble text (bundled Pretendard — no runtime font download).
  static TextStyle get speech => const TextStyle(
        fontFamily: pretendardFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      );

  /// Memory card title.
  static TextStyle get memoryTitle => GoogleFonts.notoSansKr(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      );

  /// Memory card secondary line.
  static TextStyle get memorySub => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );

  /// Expanded sheet "today n/m completed".
  static TextStyle get todayProgress => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      );

  /// Expanded sheet gold pill (`30/200`).
  static TextStyle get goldPill => GoogleFonts.notoSansKr(
        fontSize: 9,
        fontWeight: FontWeight.w700,
      );

  /// Expanded sheet section label (`완료 · N`).
  static TextStyle get sectionLabel => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w700,
      );

  /// Create-form screen title (Figma 22 Bold).
  static TextStyle get formTitle => GoogleFonts.notoSansKr(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      );

  /// Create-form section label above a card (Figma 14 Bold).
  static TextStyle get formLabel => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      );

  /// Create-form input / row text (Figma 14 Medium).
  static TextStyle get formInput => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  /// Tag dropdown floating label (Figma 11 Bold).
  static TextStyle get formFloatLabel => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w700,
      );

  /// Create-form primary button and plus-menu row labels (Figma 16 Bold).
  static TextStyle get formButton => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      );

  /// Calendar header month title (Figma 18 Bold).
  static TextStyle get calendarMonth => GoogleFonts.notoSansKr(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      );

  /// Calendar hint under the header (Figma 12 Medium).
  static TextStyle get calendarHint => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );

  /// Calendar weekday labels (Figma 11 Medium).
  static TextStyle get calendarWeekday => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );

  /// Calendar date numbers (Figma 14 Medium; bold when highlighted).
  static TextStyle get calendarDay => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  /// Calendar header pill label (Figma 13 Bold).
  static TextStyle get calendarPill => GoogleFonts.notoSansKr(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      );

  /// Shop title pill label (Figma 15 Bold).
  static TextStyle get shopTitle => GoogleFonts.notoSansKr(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      );

  /// Shop currency value (Figma 16 Bold).
  static TextStyle get shopCurrencyValue => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      );

  /// Shop currency unit (Figma 14 Medium).
  static TextStyle get shopCurrencyUnit => GoogleFonts.notoSansKr(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );

  /// Shop category tab selected (Figma 16 Bold; height 1 for 37px row).
  static TextStyle get shopTabSelected => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1,
      );

  /// Shop category tab unselected (Figma 16 Medium; height 1 for 37px row).
  static TextStyle get shopTabUnselected => GoogleFonts.notoSansKr(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1,
      );

  /// Temporary shop item card name.
  static TextStyle get shopItemCardName => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
      );

  /// Temporary shop item card price / status.
  static TextStyle get shopItemCardPrice => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  /// Detail popup header title (Figma 15 Bold).
  static TextStyle get detailPopupTitle => GoogleFonts.notoSansKr(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup number badge (Figma 9 Bold).
  static TextStyle get detailPopupNumber => GoogleFonts.notoSansKr(
        fontSize: 9,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup status badge (Figma 10 Bold).
  static TextStyle get detailPopupStatus => GoogleFonts.notoSansKr(
        fontSize: 10,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup item / pet name (Figma 26 Bold).
  static TextStyle get detailPopupName => GoogleFonts.notoSansKr(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup first chip (Figma 11 Bold).
  static TextStyle get detailPopupChipPrimary => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup secondary chips (Figma 11 Medium).
  static TextStyle get detailPopupChip => GoogleFonts.notoSansKr(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );

  /// Detail popup description (Figma 12 Medium, line height 20).
  static TextStyle get detailPopupDescription => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 20 / 12,
      );

  /// Detail popup info row label (Figma 12 Medium).
  static TextStyle get detailPopupInfoLabel => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      );

  /// Detail popup info row value (Figma 13 Bold).
  static TextStyle get detailPopupInfoValue => GoogleFonts.notoSansKr(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup primary / secondary action (Figma 15 Bold).
  static TextStyle get detailPopupAction => GoogleFonts.notoSansKr(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      );

  /// Detail popup message above the action (Figma 12 Bold).
  static TextStyle get detailPopupMessage => GoogleFonts.notoSansKr(
        fontSize: 12,
        fontWeight: FontWeight.w700,
      );
}
