import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:souqna_anaqa/utils/app_colors.dart';

class Helpers {
  static void showSnackBar({required String message, bool error = false}) {
    final context = Get.context;
    if (context == null) return;
    final color = error ? AppColors.danger : AppColors.success;
    final wide = MediaQuery.sizeOf(context).width > 600;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // على الشاشات الواسعة عرض ثابت بدل شريط بعرض الشاشة كلها
          // (SnackBar لا يقبل width و margin معًا).
          width: wide ? 560 : null,
          margin: wide ? null : const EdgeInsets.fromLTRB(20, 0, 20, 20),
          content: Row(
            children: [
              Icon(
                error ? Icons.error_rounded : Icons.check_circle_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}

/// تنسيق الأسعار والتواريخ والألوان.
class Fmt {
  Fmt._();

  static String symbol = '₪';

  /// Discount amount: "-₪42". Isolated as LTR so the minus stays before the
  /// amount in Arabic (RTL), instead of showing "₪42 -".
  static String minus(num value) =>
      '${String.fromCharCode(0x2066)}-${money(value)}${String.fromCharCode(0x2069)}';

  /// Server text (product names, descriptions) may be English while the UI is
  /// Arabic. Lay it out in its own direction so punctuation and "…" land on
  /// the correct side, but keep it aligned to the UI's start edge.
  static TextDirection dirOf(String s) =>
      Bidi.detectRtlDirectionality(s) ? TextDirection.rtl : TextDirection.ltr;

  static TextAlign alignOf(String s) {
    final uiRtl = _locale == 'ar';
    final textRtl = Bidi.detectRtlDirectionality(s);
    return uiRtl == textRtl ? TextAlign.start : TextAlign.end;
  }

  /// "1 product", "2 products" / Arabic: "منتج واحد"، "منتجان"، "3 منتجات"، "11 منتج".
  /// [base] is a key family in the translations: `base_one`, `_two`, `_few`, `_other`.
  static String plural(String base, int n) {
    final ar = _locale == 'ar';
    final form = n == 1
        ? 'one'
        : ar && n == 2
            ? 'two'
            : ar && n % 100 >= 3 && n % 100 <= 10
                ? 'few'
                : 'other';
    return '${base}_$form'.trParams({'count': '$n'});
  }

  static String money(num value) {
    final formatted = NumberFormat(
      value % 1 == 0 ? '#,##0' : '#,##0.00',
      'en',
    ).format(value);
    return symbol.length == 1 ? '$symbol$formatted' : '$symbol $formatted';
  }

  /// لغة تنسيق التواريخ = لغة التطبيق الحالية.
  static String get _locale => Get.locale?.languageCode ?? 'en';

  static String date(String? iso) {
    if (iso == null) return '';
    final d = DateTime.parse(iso).toLocal();
    return _fmt('d MMMM y').format(d);
  }

  static String dateTime(String? iso) {
    if (iso == null) return '';
    final d = DateTime.parse(iso).toLocal();
    final comma = _locale == 'ar' ? '،' : ',';
    return _fmt('d MMM$comma h:mm a').format(d);
  }

  /// Date format in the app language, always with Western digits (like prices).
  static DateFormat _fmt(String pattern) =>
      DateFormat(pattern, _locale)..useNativeDigits = false;

  static String ago(String? iso) {
    if (iso == null) return '';
    final diff = DateTime.now().difference(DateTime.parse(iso).toLocal());
    if (diff.inMinutes < 1) return 'just_now'.tr;
    if (diff.inMinutes < 60) {
      return 'minutes_ago'.trParams({'n': '${diff.inMinutes}'});
    }
    if (diff.inHours < 24) {
      return 'hours_ago'.trParams({'n': '${diff.inHours}'});
    }
    if (diff.inDays == 1) return 'yesterday'.tr;
    if (diff.inDays < 30) {
      return 'days_ago'.trParams({'n': '${diff.inDays}'});
    }
    return date(iso);
  }

  /// "#E11D48" → Color
  static Color hex(String? value, [Color fallback = const Color(0xFFF59E0B)]) {
    if (value == null || value.length < 7) return fallback;
    return Color(int.parse('FF${value.substring(1, 7)}', radix: 16));
  }
}