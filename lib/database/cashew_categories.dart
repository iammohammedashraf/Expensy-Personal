// lib/database/cashew_categories.dart
// note: the user's own category tree (from his Cashew backup): names, sub-
// categories and colours. Icons are picked by label from kCategoryIconOptions.
// Ids are stable ('cw_<main>' and 'cw_<main>_<sub>') so data can be remapped.

class CashewCat {
  final String id;
  final String name;

  /// The name an Arabic screen shows. It lives here, with the seed, and the
  /// row keeps whatever name it was given: a row whose stored name still
  /// equals [name] is the seed untouched and reads [nameAr]; a row whose name
  /// differs was renamed by the user and keeps that name.
  final String nameAr;
  final String type;
  final int color;
  final String icon;
  final String? parent;
  const CashewCat(this.id, this.name, this.nameAr, this.type, this.color,
      this.icon, [this.parent]);
}

const List<CashewCat> kCashewCategories = [
  CashewCat('cw_transport', 'Transportation', 'المواصلات', 'expense', 0xff008b8b, 'Taxi'),
  CashewCat('cw_transport_public', 'Public Transportation', 'المواصلات العامة', 'expense', 0xff008b8b, 'Bus', 'cw_transport'),
  CashewCat('cw_transport_work', 'Work Transportation', 'مواصلات الشغل', 'expense', 0xff008b8b, 'Taxi', 'cw_transport'),
  CashewCat('cw_shopping', 'Shopping', 'التسوق', 'expense', 0xffa0522d, 'Cart'),
  CashewCat('cw_shopping_clothes', 'Clothing & Shoes', 'الملابس والأحذية', 'expense', 0xffa0522d, 'Clothes', 'cw_shopping'),
  CashewCat('cw_shopping_electronics', 'Electronics & Tech', 'الإلكترونيات والتقنية', 'expense', 0xffa0522d, 'Electronics', 'cw_shopping'),
  CashewCat('cw_shopping_online', 'Online Shopping', 'التسوق أونلاين', 'expense', 0xffa0522d, 'Gift', 'cw_shopping'),
  CashewCat('cw_food', 'Food & Drinks', 'الطعام والمطاعم', 'expense', 0xff1e5e3a, 'Food'),
  CashewCat('cw_food_grocery', 'Grocery & Supermarkets', 'البقالة والسوبرماركت', 'expense', 0xff1e5e3a, 'Grocery', 'cw_food'),
  CashewCat('cw_food_restaurants', 'Restaurants & Food', 'المطاعم والأكل', 'expense', 0xff1e5e3a, 'Food', 'cw_food'),
  CashewCat('cw_food_cafes', 'Cafés & Drinks', 'المقاهي والمشروبات', 'expense', 0xff1e5e3a, 'Coffee', 'cw_food'),
  CashewCat('cw_food_fastfood', 'Fast Food', 'الأكل السريع', 'expense', 0xff1e5e3a, 'Fast Food', 'cw_food'),
  CashewCat('cw_health', 'Healthcare', 'الصحة', 'expense', 0xff0d2b45, 'Health'),
  CashewCat('cw_health_fitness', 'Fitness', 'اللياقة والرياضة', 'expense', 0xff0d2b45, 'Gym', 'cw_health'),
  CashewCat('cw_health_hospitals', 'Hospitals & Clinics', 'المستشفيات والعيادات', 'expense', 0xff0d2b45, 'Hospital', 'cw_health'),
  CashewCat('cw_health_pharmacy', 'Pharmacy & Medications', 'الصيدلية والأدوية', 'expense', 0xff0d2b45, 'Medical', 'cw_health'),
  CashewCat('cw_health_tests', 'Medical Tests', 'التحاليل الطبية', 'expense', 0xff0d2b45, 'Medical', 'cw_health'),
  CashewCat('cw_health_supplements', 'Supplements & Nutrition', 'المكملات والتغذية', 'expense', 0xff0d2b45, 'Spa', 'cw_health'),
  CashewCat('cw_lifestyle', 'Personal Lifestyle', 'نمط الحياة الشخصي', 'expense', 0xff4b0082, 'Star'),
  CashewCat('cw_lifestyle_selfcare', 'Self-Care', 'العناية بالذات', 'expense', 0xff4b0082, 'Spa', 'cw_lifestyle'),
  CashewCat('cw_lifestyle_dating', 'Dating & Outings', 'الخروجات والمواعيد', 'expense', 0xff4b0082, 'Movie', 'cw_lifestyle'),
  CashewCat('cw_general', 'General Expenses', 'مصاريف عامة', 'expense', 0xff0b3c26, 'Money'),
  CashewCat('cw_general_gov', 'Government Services', 'الخدمات الحكومية', 'expense', 0xff0b3c26, 'Receipt', 'cw_general'),
  CashewCat('cw_general_taxes', 'Taxes, Fees & Fines', 'الضرائب والرسوم والمخالفات', 'expense', 0xff0b3c26, 'Dollar', 'cw_general'),
  CashewCat('cw_general_zakat', 'Zakat & charity', 'الزكاة والصدقات', 'expense', 0xff0b3c26, 'Handshake', 'cw_general'),
  CashewCat('cw_general_misc', 'Misc Expenses', 'مصاريف متنوعة', 'expense', 0xff0b3c26, 'Label', 'cw_general'),
  CashewCat('cw_bills', 'Bills & Utilities', 'الفواتير والخدمات', 'expense', 0xff4a154b, 'Bill'),
  CashewCat('cw_bills_utilities', 'Utilities', 'الخدمات والمرافق', 'expense', 0xff4a154b, 'Electricity', 'cw_bills'),
  CashewCat('cw_bills_telecom', 'Internet, Landline & Telecom', 'الإنترنت والتليفون الأرضي', 'expense', 0xff4a154b, 'Internet', 'cw_bills'),
  CashewCat('cw_bills_mobile', 'Mobile & Phone Recharge', 'رصيد الموبايل', 'expense', 0xff4a154b, 'Phone', 'cw_bills'),
  CashewCat('cw_bills_subs', 'Subscriptions', 'الاشتراكات', 'expense', 0xff4a154b, 'Subscription', 'cw_bills'),
  CashewCat('cw_fin', 'Financial Obligations', 'التزامات مالية', 'expense', 0xffb8860b, 'Bill'),
  CashewCat('cw_fin_loans', 'Loans, Debts & Repayments', 'القروض والأقساط', 'expense', 0xffb8860b, 'Bank', 'cw_fin'),
  CashewCat('cw_fin_gam3ya', 'Gam3ya', 'جمعية', 'expense', 0xffb8860b, 'People', 'cw_fin'),
  CashewCat('cw_fin_taqseet', 'Taqseet', 'تقسيط', 'expense', 0xffb8860b, 'Card', 'cw_fin'),
  CashewCat('cw_vehicle', 'Vehicle: Benelli TNT 150', 'الموتوسيكل: بنيلي TNT 150', 'expense', 0xff9b0100, 'Bike'),
  CashewCat('cw_vehicle_fuel', 'Vehicle Fuel', 'بنزين', 'expense', 0xff9b0100, 'Gas', 'cw_vehicle'),
  CashewCat('cw_vehicle_maint', 'Vehicle Maintenance', 'صيانة المركبة', 'expense', 0xff9b0100, 'Car', 'cw_vehicle'),
  CashewCat('cw_vehicle_license', 'Licensing & Fees', 'الترخيص والرسوم', 'expense', 0xff9b0100, 'Receipt', 'cw_vehicle'),
  CashewCat('cw_home', 'Family Home', 'البيت', 'expense', 0xff0f3b5f, 'Home'),
  CashewCat('cw_home_hgrocery', 'Household Groceries', 'بقالة البيت', 'expense', 0xff0f3b5f, 'Grocery', 'cw_home'),
  CashewCat('cw_home_supplies', 'Household Supplies', 'مستلزمات البيت', 'expense', 0xff0f3b5f, 'House', 'cw_home'),
  CashewCat('cw_home_repairs', 'Maintenance & Repairs', 'الصيانة والتصليحات', 'expense', 0xff0f3b5f, 'Work', 'cw_home'),
  CashewCat('cw_home_support', 'Family Support', 'مصاريف الأهل', 'expense', 0xff0f3b5f, 'Child', 'cw_home'),
  CashewCat('cw_gifts', 'Gifts', 'هدايا', 'expense', 0xff4b0082, 'Gift'),
  CashewCat('cw_balance', 'Balance Correction', 'تصحيح الرصيد', 'expense', 0xff2b2b2b, 'Exchange'),
  CashewCat('cw_inc', 'Income', 'الدخل', 'income', 0xff00611a, 'Wallet'),
  CashewCat('cw_inc_salary', 'Salary', 'المرتب', 'income', 0xff155724, 'Cash', 'cw_inc'),
  CashewCat('cw_inc_commission', 'Commission', 'عمولة', 'income', 0xff155724, 'Dollar', 'cw_inc'),
  CashewCat('cw_inc_bonus', 'Bonus', 'مكافأة', 'income', 0xff155724, 'Money', 'cw_inc'),
  CashewCat('cw_inc_refunds', 'Refunds', 'استرداد مبالغ', 'income', 0xff00611a, 'Exchange', 'cw_inc'),
  CashewCat('cw_inc_gifts', 'Gifts', 'هدايا', 'income', 0xff00611a, 'Gift', 'cw_inc'),
  CashewCat('cw_inc_received', 'Received Money', 'فلوس مستلمة', 'income', 0xff00611a, 'Receipt', 'cw_inc'),
  CashewCat('cw_inc_sale', 'Sale of Items', 'بيع حاجات', 'income', 0xff155724, 'Shopping', 'cw_inc'),
];

/// The categories the app writes to itself. Same rule as the tree above: the
/// Arabic name lives with the seed and the row keeps the name it was given.
const List<CashewCat> kSystemCategories = [
  // The pile that still needs sorting. A category like any other - it shows in
  // the pickers and in reports as its own line - so the bank reader has
  // somewhere honest to put an accepted charge, and so he can see what he has
  // not sorted yet. Nothing is filed under it as a parent, and anything he
  // later categorises leaves it. Ruled Dec 24, 2026 ("موافق؛ غير مصنف").
  CashewCat('sys_uncategorised', 'Uncategorised', 'غير مصنف', 'expense',
      0xFF607D8B, 'Unknown'),
  CashewCat('sys_deposit', 'Deposit', 'إيداع', 'transfer', 0xFF26A69A, 'Cash'),
  CashewCat('sys_withdraw', 'Withdraw', 'سحب', 'transfer', 0xFFEF6C00, 'Cash'),
  CashewCat('sys_gam3ya_contribution', 'Gam3ya contribution', 'مساهمة جمعية',
      'transfer', 0xFFB8860B, 'People'),
  CashewCat('sys_gam3ya_payout', 'Gam3ya payout', 'قبض جمعية', 'transfer',
      0xFFB8860B, 'People'),
  CashewCat('sys_loan_instalment', 'Loan instalment', 'قسط قرض', 'transfer',
      0xFF6A1B9A, 'Bank'),
  CashewCat('sys_loan_disbursement', 'Loan disbursement', 'صرف قرض', 'transfer',
      0xFF6A1B9A, 'Bank'),
  CashewCat('sys_bill_share', 'Bill share', 'نصيب في فاتورة', 'transfer',
      0xFF8E6E53, 'People'),
  // The transfer category is the app's own, one row, locked: it is applied to
  // every transfer between accounts and can never be picked or swapped by hand.
  CashewCat('sys_transfer', 'Transfers between accounts', 'تحويل بين الحسابات',
      'transfer', 0xFF4CAF50, 'Exchange'),
  CashewCat('sys_investment', 'Investment', 'استثمار', 'investment',
      0xFF2196F3, 'Money'),
  CashewCat('sys_transfer_fee', 'Transfer fee', 'رسوم تحويل', 'expense',
      0xFF8E6E53, 'Receipt'),
];

/// Old upstream default ids -> the Cashew category that replaces them.
const Map<String, String> kLegacyCategoryMap = {
  'food_exp': 'cw_food',
  'transport': 'cw_transport',
  'shopping': 'cw_shopping',
  'bills': 'cw_bills',
  'health': 'cw_health',
  'entertainment': 'cw_lifestyle_dating',
  'education': 'cw_general_misc',
  'personal': 'cw_lifestyle_selfcare',
  'salary': 'cw_inc_salary',
  'freelance': 'cw_inc_commission',
  'investments': 'cw_inc_received',
  'gifts': 'cw_inc_gifts',
  'other_inc': 'cw_inc_received',
  'other_exp': 'cw_general_misc',
};

/// The Arabic name for a category the app knows by its English name, so a row
/// that arrived without one - from an import, or from a backup written before
/// the Arabic column existed - still reads Arabic instead of Latin.
///
/// Keyed by [categoryNameKey], which is the name reduced the way a person
/// would compare two names: lower case, "&" read as "and", punctuation and
/// double spaces gone. Only a row whose own name is still one of these gets a
/// name filled: a category he renamed is his, and it is left alone.
const Map<String, String> kCategoryArabicByEnglishName = {
  'food': 'الطعام والمطاعم',
  'food and dining': 'الطعام والمطاعم',
  'food and drinks': 'الطعام والمطاعم',
  'food and drink': 'الطعام والمطاعم',
  'transport': 'المواصلات',
  'transportation': 'المواصلات',
  'public transportation': 'المواصلات العامة',
  'shopping': 'التسوق',
  'clothing': 'الملابس',
  'clothes': 'الملابس',
  'electronics': 'الإلكترونيات',
  'bills': 'الفواتير والخدمات',
  'bills and utilities': 'الفواتير والخدمات',
  'utilities': 'الخدمات والمرافق',
  'internet': 'الإنترنت',
  'phone': 'الموبايل',
  'mobile': 'الموبايل',
  'subscriptions': 'الاشتراكات',
  'health': 'الصحة',
  'healthcare': 'الصحة',
  'medical': 'الصحة',
  'medicine': 'الصيدلية والأدوية',
  'pharmacy': 'الصيدلية والأدوية',
  'fitness': 'اللياقة والرياضة',
  'gym': 'اللياقة والرياضة',
  'home': 'البيت',
  'family home': 'البيت',
  'rent': 'الإيجار',
  'kids': 'الأطفال',
  'children': 'الأطفال',
  'entertainment': 'الترفيه',
  'education': 'التعليم',
  'personal': 'شخصي',
  'personal care': 'العناية بالذات',
  'travel': 'السفر',
  'gifts': 'هدايا',
  'zakat': 'الزكاة والصدقات',
  'charity': 'الزكاة والصدقات',
  'insurance': 'التأمين',
  'fuel': 'بنزين',
  'groceries': 'البقالة',
  'grocery': 'البقالة',
  'grocery and supermarkets': 'البقالة والسوبرماركت',
  'restaurants': 'المطاعم',
  'coffee': 'المقاهي والمشروبات',
  'salary': 'المرتب',
  'income': 'الدخل',
  'other': 'مصاريف متنوعة',
  'other expense': 'مصاريف متنوعة',
  'misc': 'مصاريف متنوعة',
  'miscellaneous': 'مصاريف متنوعة',
  'general': 'مصاريف عامة',
};

/// Two category names are the same name when this returns the same string for
/// both: what a merge by name has to compare.
String categoryNameKey(String raw) {
  var s = raw.toLowerCase().trim();
  s = s.replaceAll('&', ' and ');
  s = s.replaceAll(RegExp(r"[^\p{L}\p{N}]+", unicode: true), ' ');
  return s.trim().replaceAll(RegExp(r'\s+'), ' ');
}
