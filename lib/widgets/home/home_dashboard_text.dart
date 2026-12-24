// lib/widgets/home/home_dashboard_text.dart
// note: Arabic wording for the Home dashboard labels. Phrases are replaced in
// order (longest first) so interpolated subtitles translate too. Other
// languages keep the English text.
import 'package:flutter/material.dart';

const List<MapEntry<String, String>> _ar = [
  MapEntry('Drag to reorder. Pick a size, or remove a widget.',
      'اسحب لإعادة الترتيب. اختر الحجم أو احذف الودجت.'),
  MapEntry('Reset to default layout', 'إعادة التخطيط الافتراضي'),
  MapEntry('Small, medium or large', 'صغير أو متوسط أو كبير'),
  MapEntry('No spending yet this month', 'لا مصروفات الشهر ده لسه'),
  MapEntry('No spending last month', 'لا إنفاق الشهر الماضي'),
  MapEntry('vs same days last month', 'مقارنة بنفس الأيام الشهر الماضي'),
  MapEntry('Last month so far', 'الشهر الماضي حتى الآن'),
  MapEntry('Last month total', 'إجمالي الشهر الماضي'),
  MapEntry('Nothing due in 7 days', 'لا مستحقات في ٧ أيام'),
  MapEntry('Cards (available credit)', 'البطاقات (الرصيد المتاح)'),
  MapEntry('Net worth history', 'تاريخ صافي الثروة'),
  MapEntry('Tap to set a budget', 'اضغط لتحديد ميزانية'),
  MapEntry('Charts and trends', 'رسوم واتجاهات'),
  MapEntry('Trend over time', 'التغير عبر الزمن'),
  MapEntry('Spent this month', 'المصروف هذا الشهر'),
  MapEntry('Upcoming payments', 'الدفعات القادمة'),
  MapEntry('Cards available', 'المتاح في البطاقات'),
  MapEntry('over budget', 'تجاوزت الميزانية'),
  MapEntry('Daily average', 'المتوسط اليومي'),
  MapEntry('Savings goals', 'أهداف الادخار'),
  MapEntry('No goals yet', 'لا أهداف بعد'),
  MapEntry('Daily budget', 'ميزانية اليوم'),
  MapEntry('Cash due in 7 days', 'كاش مستحق خلال ٧ أيام'),
  MapEntry('Add a widget', 'إضافة ودجت'),
  MapEntry('Add widget', 'إضافة ودجت'),
  MapEntry('Instalment plans', 'خطط التقسيط'),
  MapEntry('Debts & Loans', 'الديون والقروض'),
  MapEntry('Net worth', 'صافي الثروة'),
  MapEntry('Quick log', 'تسجيل سريع'),
  MapEntry('Full width', 'عرض كامل'),
  MapEntry('Highest', 'الأعلى'),
  MapEntry('Available', 'المتاح'),
  MapEntry('Accounts', 'الحسابات'),
  MapEntry('Recurring', 'المتكررة'),
  MapEntry('Insights', 'التحليلات'),
  MapEntry('Budgets', 'الميزانيات'),
  MapEntry('Medium', 'متوسط'),
  MapEntry('Remove', 'إزالة'),
  MapEntry('Small', 'صغير'),
  MapEntry('Large', 'كبير'),
  MapEntry('Open', 'فتح'),
  MapEntry('None', 'لا شيء'),
  MapEntry('cards', 'بطاقات'),
  MapEntry('payments', 'دفعات'),
  MapEntry('payment', 'دفعة'),
  MapEntry('goals', 'أهداف'),
  MapEntry('goal', 'هدف'),
  MapEntry('next ', 'التالي '),
];

/// Translates [s] when the app language is Arabic; otherwise returns it as is.
///
/// A phrase is replaced only where it stands as a word. Plain `replaceAll`
/// matched inside longer words and inside the user's own names, so a goal
/// called "Opened in March" came back with a broken first word and an account
/// called "Bank of America" had its "of" translated. A phrase that is only
/// part of a longer word is not that phrase.
String dash(BuildContext context, String s) {
  if (Localizations.localeOf(context).languageCode != 'ar') return s;
  var out = s;
  for (final e in _ar) {
    out = out.replaceAllMapped(_asWord(e.key), (_) => e.value);
  }
  return out;
}

final Map<String, RegExp> _wordCache = {};

/// [phrase] as a whole word: no Latin letter on either side of it.
RegExp _asWord(String phrase) => _wordCache.putIfAbsent(
    phrase,
    () => RegExp(
        '(?<![A-Za-z])${RegExp.escape(phrase.trim())}(?![A-Za-z])'));
