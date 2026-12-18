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
  MapEntry('No spending last month to compare',
      'مفيش مصروف الشهر اللي فات للمقارنة'),
  MapEntry('vs same days last month', 'مقارنة بنفس الأيام الشهر الماضي'),
  MapEntry('Last month so far', 'الشهر الماضي حتى الآن'),
  MapEntry('Last month total', 'إجمالي الشهر الماضي'),
  MapEntry('Nothing due this week', 'لا مستحقات هذا الأسبوع'),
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
  MapEntry('Cash due in 7 days', 'كاش مستحق خلال 7 أيام'),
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
  MapEntry('of ', 'من '),
];

/// Translates [s] when the app language is Arabic; otherwise returns it as is.
String dash(BuildContext context, String s) {
  if (Localizations.localeOf(context).languageCode != 'ar') return s;
  var out = s;
  for (final e in _ar) {
    out = out.replaceAll(e.key, e.value);
  }
  return out;
}
