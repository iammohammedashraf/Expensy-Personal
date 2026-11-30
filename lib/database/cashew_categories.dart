// lib/database/cashew_categories.dart
// note: the user's own category tree (from his Cashew backup): names, sub-
// categories and colours. Icons are picked by label from kCategoryIconOptions.
// Ids are stable ('cw_<main>' and 'cw_<main>_<sub>') so data can be remapped.

class CashewCat {
  final String id;
  final String name;
  final String type;
  final int color;
  final String icon;
  final String? parent;
  const CashewCat(this.id, this.name, this.type, this.color, this.icon, [this.parent]);
}

const List<CashewCat> kCashewCategories = [
  CashewCat('cw_transport', 'Transportation', 'expense', 0xff008b8b, 'Taxi'),
  CashewCat('cw_transport_public', 'Public Transportation', 'expense', 0xff008b8b, 'Bus', 'cw_transport'),
  CashewCat('cw_transport_work', 'Work Transportation', 'expense', 0xff008b8b, 'Taxi', 'cw_transport'),
  CashewCat('cw_shopping', 'Shopping', 'expense', 0xffa0522d, 'Cart'),
  CashewCat('cw_shopping_clothes', 'Clothing & Shoes', 'expense', 0xffa0522d, 'Clothes', 'cw_shopping'),
  CashewCat('cw_shopping_electronics', 'Electronics & Tech', 'expense', 0xffa0522d, 'Electronics', 'cw_shopping'),
  CashewCat('cw_shopping_online', 'Online Shopping', 'expense', 0xffa0522d, 'Gift', 'cw_shopping'),
  CashewCat('cw_food', 'Food & Drinks', 'expense', 0xff1e5e3a, 'Food'),
  CashewCat('cw_food_grocery', 'Grocery & Supermarkets', 'expense', 0xff1e5e3a, 'Grocery', 'cw_food'),
  CashewCat('cw_food_restaurants', 'Restaurants & Food', 'expense', 0xff1e5e3a, 'Food', 'cw_food'),
  CashewCat('cw_food_cafes', 'Cafés & Drinks', 'expense', 0xff1e5e3a, 'Coffee', 'cw_food'),
  CashewCat('cw_food_fastfood', 'Fast Food', 'expense', 0xff1e5e3a, 'Fast Food', 'cw_food'),
  CashewCat('cw_health', 'Healthcare', 'expense', 0xff0d2b45, 'Health'),
  CashewCat('cw_health_fitness', 'Fitness', 'expense', 0xff0d2b45, 'Gym', 'cw_health'),
  CashewCat('cw_health_hospitals', 'Hospitals & Clinics', 'expense', 0xff0d2b45, 'Hospital', 'cw_health'),
  CashewCat('cw_health_pharmacy', 'Pharmacy & Medications', 'expense', 0xff0d2b45, 'Medical', 'cw_health'),
  CashewCat('cw_health_tests', 'Medical Tests', 'expense', 0xff0d2b45, 'Medical', 'cw_health'),
  CashewCat('cw_health_supplements', 'Supplements & Nutrition', 'expense', 0xff0d2b45, 'Spa', 'cw_health'),
  CashewCat('cw_lifestyle', 'Personal Lifestyle', 'expense', 0xff4b0082, 'Star'),
  CashewCat('cw_lifestyle_selfcare', 'Self-Care', 'expense', 0xff4b0082, 'Spa', 'cw_lifestyle'),
  CashewCat('cw_lifestyle_dating', 'Dating & Outings', 'expense', 0xff4b0082, 'Movie', 'cw_lifestyle'),
  CashewCat('cw_general', 'General Expenses', 'expense', 0xff0b3c26, 'Money'),
  CashewCat('cw_general_gov', 'Government Services', 'expense', 0xff0b3c26, 'Receipt', 'cw_general'),
  CashewCat('cw_general_taxes', 'Taxes, Fees & Fines', 'expense', 0xff0b3c26, 'Dollar', 'cw_general'),
  CashewCat('cw_general_zakat', 'Zakat & charity', 'expense', 0xff0b3c26, 'Handshake', 'cw_general'),
  CashewCat('cw_general_misc', 'Misc Expenses', 'expense', 0xff0b3c26, 'Label', 'cw_general'),
  CashewCat('cw_bills', 'Bills & Utilities', 'expense', 0xff4a154b, 'Bill'),
  CashewCat('cw_bills_utilities', 'Utilities', 'expense', 0xff4a154b, 'Electricity', 'cw_bills'),
  CashewCat('cw_bills_telecom', 'Internet, Landline & Telecom', 'expense', 0xff4a154b, 'Internet', 'cw_bills'),
  CashewCat('cw_bills_mobile', 'Mobile & Phone Recharge', 'expense', 0xff4a154b, 'Phone', 'cw_bills'),
  CashewCat('cw_bills_subs', 'Subscriptions', 'expense', 0xff4a154b, 'Subscription', 'cw_bills'),
  CashewCat('cw_fin', 'Financial Obligations', 'expense', 0xffb8860b, 'Bill'),
  CashewCat('cw_fin_loans', 'Loans, Debts & Repayments', 'expense', 0xffb8860b, 'Bank', 'cw_fin'),
  CashewCat('cw_fin_gam3ya', 'Gam3ya', 'expense', 0xffb8860b, 'People', 'cw_fin'),
  CashewCat('cw_fin_taqseet', 'Taqseet', 'expense', 0xffb8860b, 'Card', 'cw_fin'),
  CashewCat('cw_vehicle', 'Vehicle: Benelli TNT 150', 'expense', 0xff9b0100, 'Bike'),
  CashewCat('cw_vehicle_fuel', 'Vehicle Fuel', 'expense', 0xff9b0100, 'Gas', 'cw_vehicle'),
  CashewCat('cw_vehicle_maint', 'Vehicle Maintenance', 'expense', 0xff9b0100, 'Car', 'cw_vehicle'),
  CashewCat('cw_vehicle_license', 'Licensing & Fees', 'expense', 0xff9b0100, 'Receipt', 'cw_vehicle'),
  CashewCat('cw_home', 'Family Home', 'expense', 0xff0f3b5f, 'Home'),
  CashewCat('cw_home_hgrocery', 'Household Groceries', 'expense', 0xff0f3b5f, 'Grocery', 'cw_home'),
  CashewCat('cw_home_supplies', 'Household Supplies', 'expense', 0xff0f3b5f, 'House', 'cw_home'),
  CashewCat('cw_home_repairs', 'Maintenance & Repairs', 'expense', 0xff0f3b5f, 'Work', 'cw_home'),
  CashewCat('cw_home_support', 'Family Support', 'expense', 0xff0f3b5f, 'Child', 'cw_home'),
  CashewCat('cw_gifts', 'Gifts', 'expense', 0xff4b0082, 'Gift'),
  CashewCat('cw_balance', 'Balance Correction', 'expense', 0xff2b2b2b, 'Exchange'),
  CashewCat('cw_inc', 'Income', 'income', 0xff00611a, 'Wallet'),
  CashewCat('cw_inc_salary', 'Salary', 'income', 0xff155724, 'Cash', 'cw_inc'),
  CashewCat('cw_inc_commission', 'Commission', 'income', 0xff155724, 'Dollar', 'cw_inc'),
  CashewCat('cw_inc_bonus', 'Bonus', 'income', 0xff155724, 'Money', 'cw_inc'),
  CashewCat('cw_inc_refunds', 'Refunds', 'income', 0xff00611a, 'Exchange', 'cw_inc'),
  CashewCat('cw_inc_gifts', 'Gifts', 'income', 0xff00611a, 'Gift', 'cw_inc'),
  CashewCat('cw_inc_received', 'Received Money', 'income', 0xff00611a, 'Receipt', 'cw_inc'),
  CashewCat('cw_inc_sale', 'Sale of Items', 'income', 0xff155724, 'Shopping', 'cw_inc'),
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
