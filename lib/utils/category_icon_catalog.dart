// lib/utils/category_icon_catalog.dart
// note: Extra category icons (appended after the original list so stored
// 1-based indexes never change), group names, search keywords and the offline
// "Auto" icon scorer. Only compile-time Material icons, no new dependency.
import 'package:flutter/material.dart';
import '../widgets/shared_widgets.dart' show CategoryIconOption, kCategoryIconOptions;

const kGroupFinance = 'Finance & Bills';
const kGroupFood = 'Food & Drink';
const kGroupTransport = 'Transport & Vehicle';
const kGroupHome = 'Home & Family';
const kGroupShopping = 'Shopping & Lifestyle';
const kGroupHealth = 'Health';
const kGroupWork = 'Work & Education';
const kGroupLeisure = 'Leisure & Travel';
const kGroupMisc = 'Misc';

const kIconGroupOrder = [
  kGroupFinance,
  kGroupFood,
  kGroupTransport,
  kGroupHome,
  kGroupShopping,
  kGroupHealth,
  kGroupWork,
  kGroupLeisure,
  kGroupMisc,
];

/// Group and keywords for the original icons, by label.
const Map<String, (String, String)> _original = {
  'Bank': (kGroupFinance, 'bank loan atm'),
  'Cash': (kGroupFinance, 'cash salary income pay wage'),
  'Card': (kGroupFinance, 'card credit debit visa'),
  'Savings': (kGroupFinance, 'savings saving piggy jam3eya gam3ya'),
  'Investment': (kGroupFinance, 'investment invest stock shares trading profit returns'),
  'Exchange': (kGroupFinance, 'exchange currency forex conversion transfer'),
  'Wallet': (kGroupFinance, 'wallet purse'),
  'Money': (kGroupFinance, 'money coin allowance'),
  'Receipt': (kGroupFinance, 'receipt invoice'),
  'Bill': (kGroupFinance, 'bill bills utilities emi installment instalment fee'),
  'Dollar': (kGroupFinance, 'dollar usd price'),
  'Gift': (kGroupFinance, 'gift present donation eidiya'),
  'Food': (kGroupFood, 'food dining restaurant meal eat lunch dinner'),
  'Coffee': (kGroupFood, 'coffee tea cafe drink'),
  'Fast Food': (kGroupFood, 'fast food snack burger delivery takeaway'),
  'Grocery': (kGroupFood, 'grocery groceries supermarket market vegetables fruit'),
  'Home': (kGroupHome, 'home housing rent apartment'),
  'House': (kGroupHome, 'house mortgage property'),
  'Electricity': (kGroupHome, 'electricity electric power light'),
  'Water': (kGroupHome, 'water bottle'),
  'Internet': (kGroupHome, 'internet wifi broadband router data'),
  'Gas': (kGroupTransport, 'gas fuel petrol benzine gasoline diesel octane oil'),
  'Car': (kGroupTransport, 'car vehicle auto'),
  'Bus': (kGroupTransport, 'bus public transport metro microbus'),
  'Flight': (kGroupLeisure, 'flight plane airline ticket'),
  'Taxi': (kGroupTransport, 'taxi uber careem ride cab'),
  'Bike': (kGroupTransport, 'bike bicycle cycling'),
  'Train': (kGroupTransport, 'train rail'),
  'Shopping': (kGroupShopping, 'shopping shop store'),
  'Cart': (kGroupShopping, 'cart basket purchase'),
  'Clothes': (kGroupShopping, 'clothes clothing fashion shirt shoes wear'),
  'Electronics': (kGroupShopping, 'electronics tech gadget device'),
  'Health': (kGroupHealth, 'health wellness'),
  'Medical': (kGroupHealth, 'medical doctor clinic checkup'),
  'Hospital': (kGroupHealth, 'hospital emergency surgery'),
  'Gym': (kGroupHealth, 'gym fitness workout training'),
  'Spa': (kGroupHealth, 'spa massage relax salon'),
  'Movie': (kGroupLeisure, 'movie cinema film netflix'),
  'Gaming': (kGroupLeisure, 'gaming game games playstation steam'),
  'Music': (kGroupLeisure, 'music spotify song concert'),
  'Book': (kGroupWork, 'book books reading library'),
  'School': (kGroupWork, 'school education tuition course university fees study'),
  'Sports': (kGroupLeisure, 'sports sport football soccer match'),
  'Travel': (kGroupLeisure, 'travel trip vacation tourism'),
  'Work': (kGroupWork, 'work job office'),
  'Business': (kGroupWork, 'business company'),
  'Laptop': (kGroupWork, 'laptop computer pc'),
  'People': (kGroupMisc, 'people friends family social'),
  'Handshake': (kGroupMisc, 'handshake deal partner debt lend borrow'),
  'Label': (kGroupMisc, 'label tag general misc other'),
  'Star': (kGroupMisc, 'star favorite'),
  'Trophy': (kGroupMisc, 'trophy award prize bonus'),
  'Category': (kGroupMisc, 'category'),
  'Pets': (kGroupHome, 'pet pets dog cat vet'),
  'Child': (kGroupHome, 'child kids baby children nursery'),
  'Phone': (kGroupHome, 'phone mobile call telecom topup recharge vodafone orange etisalat'),
  'Subscription': (kGroupFinance, 'subscription membership monthly streaming'),
};


/// Appended after the original list. Never reorder or remove entries.
const List<CategoryIconOption> kExtraCategoryIcons = [
  // Finance & Bills
  CategoryIconOption(Icons.account_balance_wallet_outlined, 'Balance wallet', kGroupFinance, 'balance account'),
  CategoryIconOption(Icons.request_quote_outlined, 'Quote', kGroupFinance, 'quote estimate loan statement'),
  CategoryIconOption(Icons.paid_outlined, 'Paid', kGroupFinance, 'paid payment settled'),
  CategoryIconOption(Icons.price_check_outlined, 'Price check', kGroupFinance, 'price check budget'),
  CategoryIconOption(Icons.point_of_sale_outlined, 'Point of sale', kGroupFinance, 'pos sale checkout'),
  CategoryIconOption(Icons.calculate_outlined, 'Calculate', kGroupFinance, 'calculate tax zakat accounting'),
  CategoryIconOption(Icons.percent_outlined, 'Percent', kGroupFinance, 'percent interest rate discount tax'),
  CategoryIconOption(Icons.show_chart_outlined, 'Chart', kGroupFinance, 'chart stocks gold market'),
  CategoryIconOption(Icons.bar_chart_outlined, 'Bar chart', kGroupFinance, 'report stats analytics'),
  CategoryIconOption(Icons.pie_chart_outline, 'Pie chart', kGroupFinance, 'pie budget share'),
  CategoryIconOption(Icons.diamond_outlined, 'Diamond', kGroupFinance, 'diamond gold jewelry jewellery luxury'),
  CategoryIconOption(Icons.currency_bitcoin_outlined, 'Bitcoin', kGroupFinance, 'bitcoin crypto'),
  CategoryIconOption(Icons.gavel_outlined, 'Legal', kGroupFinance, 'legal fine court lawyer penalty'),
  CategoryIconOption(Icons.security_outlined, 'Insurance', kGroupFinance, 'insurance security protection'),
  CategoryIconOption(Icons.shield_outlined, 'Shield', kGroupFinance, 'shield policy warranty'),
  CategoryIconOption(Icons.sync_alt_outlined, 'Transfer', kGroupFinance, 'transfer move between swap'),
  CategoryIconOption(Icons.event_repeat_outlined, 'Recurring', kGroupFinance, 'recurring repeat monthly renewal'),
  CategoryIconOption(Icons.cell_tower_outlined, 'Cell tower', kGroupFinance, 'mobile line network telecom'),
  CategoryIconOption(Icons.sim_card_outlined, 'SIM', kGroupFinance, 'sim line mobile package'),
  CategoryIconOption(Icons.cloud_outlined, 'Cloud', kGroupFinance, 'cloud hosting storage icloud google'),
  // Food & Drink
  CategoryIconOption(Icons.lunch_dining_outlined, 'Burger', kGroupFood, 'burger lunch sandwich'),
  CategoryIconOption(Icons.dinner_dining_outlined, 'Dinner', kGroupFood, 'dinner supper meal'),
  CategoryIconOption(Icons.breakfast_dining_outlined, 'Breakfast', kGroupFood, 'breakfast morning ful tamiya falafel'),
  CategoryIconOption(Icons.local_pizza_outlined, 'Pizza', kGroupFood, 'pizza'),
  CategoryIconOption(Icons.ramen_dining_outlined, 'Noodles', kGroupFood, 'noodles ramen pasta asian'),
  CategoryIconOption(Icons.set_meal_outlined, 'Seafood', kGroupFood, 'seafood fish meat chicken protein'),
  CategoryIconOption(Icons.egg_outlined, 'Egg', kGroupFood, 'egg eggs dairy'),
  CategoryIconOption(Icons.bakery_dining_outlined, 'Bakery', kGroupFood, 'bakery bread baked pastry'),
  CategoryIconOption(Icons.cake_outlined, 'Cake', kGroupFood, 'cake dessert sweets birthday'),
  CategoryIconOption(Icons.icecream_outlined, 'Ice cream', kGroupFood, 'ice cream icecream dessert'),
  CategoryIconOption(Icons.local_bar_outlined, 'Bar', kGroupFood, 'bar cocktail drinks'),
  CategoryIconOption(Icons.local_drink_outlined, 'Drink', kGroupFood, 'drink juice soda beverage'),
  CategoryIconOption(Icons.coffee_outlined, 'Coffee cup', kGroupFood, 'coffee cup espresso latte'),
  CategoryIconOption(Icons.emoji_food_beverage_outlined, 'Tea', kGroupFood, 'tea mug hot beverage'),
  CategoryIconOption(Icons.takeout_dining_outlined, 'Takeaway', kGroupFood, 'takeaway takeout pickup'),
  CategoryIconOption(Icons.delivery_dining_outlined, 'Delivery', kGroupFood, 'delivery talabat elmenus order courier'),
  CategoryIconOption(Icons.restaurant_menu_outlined, 'Menu', kGroupFood, 'menu restaurants dining out'),
  CategoryIconOption(Icons.kitchen_outlined, 'Kitchen', kGroupFood, 'kitchen cooking ingredients fridge'),
  CategoryIconOption(Icons.nightlife_outlined, 'Nightlife', kGroupFood, 'nightlife party club'),
  // Transport & Vehicle
  CategoryIconOption(Icons.two_wheeler_outlined, 'Motorbike', kGroupTransport, 'motorbike motorcycle scooter helmet moto'),
  CategoryIconOption(Icons.moped_outlined, 'Moped', kGroupTransport, 'moped scooter vespa'),
  CategoryIconOption(Icons.sports_motorsports_outlined, 'Helmet', kGroupTransport, 'helmet riding gear mirror motor'),
  CategoryIconOption(Icons.electric_car_outlined, 'Electric car', kGroupTransport, 'electric car ev'),
  CategoryIconOption(Icons.ev_station_outlined, 'Charging', kGroupTransport, 'charging ev station'),
  CategoryIconOption(Icons.oil_barrel_outlined, 'Oil', kGroupTransport, 'oil engine lubricant barrel'),
  CategoryIconOption(Icons.car_repair_outlined, 'Car repair', kGroupTransport, 'repair mechanic garage service maintenance mirror spare parts'),
  CategoryIconOption(Icons.tire_repair_outlined, 'Tire', kGroupTransport, 'tire tyre wheel puncture'),
  CategoryIconOption(Icons.local_car_wash_outlined, 'Car wash', kGroupTransport, 'car wash cleaning detailing'),
  CategoryIconOption(Icons.local_parking_outlined, 'Parking', kGroupTransport, 'parking garage'),
  CategoryIconOption(Icons.traffic_outlined, 'Traffic', kGroupTransport, 'traffic fine ticket violation toll road'),
  CategoryIconOption(Icons.minor_crash_outlined, 'Accident', kGroupTransport, 'accident crash damage'),
  CategoryIconOption(Icons.car_rental_outlined, 'Car rental', kGroupTransport, 'rental rent car license registration'),
  CategoryIconOption(Icons.local_shipping_outlined, 'Shipping', kGroupTransport, 'shipping truck cargo freight courier'),
  CategoryIconOption(Icons.directions_subway_outlined, 'Metro', kGroupTransport, 'metro subway underground'),
  CategoryIconOption(Icons.directions_boat_outlined, 'Boat', kGroupTransport, 'boat ferry ship'),
  CategoryIconOption(Icons.directions_walk_outlined, 'Walk', kGroupTransport, 'walk walking'),
  CategoryIconOption(Icons.commute_outlined, 'Commute', kGroupTransport, 'commute transport daily'),
  CategoryIconOption(Icons.route_outlined, 'Route', kGroupTransport, 'route trip distance'),
  CategoryIconOption(Icons.speed_outlined, 'Speed', kGroupTransport, 'speed performance'),
  CategoryIconOption(Icons.build_outlined, 'Tools', kGroupTransport, 'tools repair fix build'),
  // Home & Family
  CategoryIconOption(Icons.chair_outlined, 'Chair', kGroupHome, 'chair furniture seat'),
  CategoryIconOption(Icons.weekend_outlined, 'Sofa', kGroupHome, 'sofa couch furniture living room'),
  CategoryIconOption(Icons.bed_outlined, 'Bed', kGroupHome, 'bed mattress bedroom'),
  CategoryIconOption(Icons.bathtub_outlined, 'Bath', kGroupHome, 'bath bathroom'),
  CategoryIconOption(Icons.lightbulb_outline, 'Light bulb', kGroupHome, 'light bulb lamp lighting idea'),
  CategoryIconOption(Icons.bolt_outlined, 'Power', kGroupHome, 'power electricity bolt energy'),
  CategoryIconOption(Icons.ac_unit_outlined, 'AC', kGroupHome, 'ac air conditioner cooling'),
  CategoryIconOption(Icons.local_fire_department_outlined, 'Heating', kGroupHome, 'heating heater fire cooker'),
  CategoryIconOption(Icons.cleaning_services_outlined, 'Cleaning', kGroupHome, 'cleaning cleaner housekeeping maid supplies'),
  CategoryIconOption(Icons.local_laundry_service_outlined, 'Laundry', kGroupHome, 'laundry washing'),
  CategoryIconOption(Icons.plumbing_outlined, 'Plumbing', kGroupHome, 'plumbing plumber pipes leak'),
  CategoryIconOption(Icons.handyman_outlined, 'Handyman', kGroupHome, 'handyman maintenance carpenter fixing'),
  CategoryIconOption(Icons.roofing_outlined, 'Roof', kGroupHome, 'roof building construction'),
  CategoryIconOption(Icons.apartment_outlined, 'Apartment', kGroupHome, 'apartment flat building compound'),
  CategoryIconOption(Icons.door_front_door_outlined, 'Door', kGroupHome, 'door doorman entrance'),
  CategoryIconOption(Icons.key_outlined, 'Key', kGroupHome, 'key deposit lock keys'),
  CategoryIconOption(Icons.yard_outlined, 'Garden', kGroupHome, 'garden yard plants'),
  CategoryIconOption(Icons.tv_outlined, 'TV', kGroupHome, 'tv television cable satellite'),
  CategoryIconOption(Icons.router_outlined, 'Router', kGroupHome, 'router wifi modem internet'),
  CategoryIconOption(Icons.family_restroom_outlined, 'Family', kGroupHome, 'family parents household'),
  CategoryIconOption(Icons.toys_outlined, 'Toys', kGroupHome, 'toys play kids'),
  CategoryIconOption(Icons.child_friendly_outlined, 'Baby', kGroupHome, 'baby stroller diapers formula'),
  CategoryIconOption(Icons.elderly_outlined, 'Elderly', kGroupHome, 'elderly care grandparents'),
  CategoryIconOption(Icons.volunteer_activism_outlined, 'Charity', kGroupHome, 'charity sadaqa zakat donation help give'),
  // Shopping & Lifestyle
  CategoryIconOption(Icons.store_outlined, 'Store', kGroupShopping, 'store shop retail'),
  CategoryIconOption(Icons.storefront_outlined, 'Storefront', kGroupShopping, 'storefront mall boutique'),
  CategoryIconOption(Icons.local_mall_outlined, 'Mall', kGroupShopping, 'mall bag'),
  CategoryIconOption(Icons.shopping_basket_outlined, 'Basket', kGroupShopping, 'basket groceries'),
  CategoryIconOption(Icons.sell_outlined, 'Sale', kGroupShopping, 'sale tag offer discount'),
  CategoryIconOption(Icons.redeem_outlined, 'Present', kGroupShopping, 'present gift wrap'),
  CategoryIconOption(Icons.watch_outlined, 'Watch', kGroupShopping, 'watch accessories'),
  CategoryIconOption(Icons.content_cut_outlined, 'Haircut', kGroupShopping, 'haircut barber hair salon'),
  CategoryIconOption(Icons.face_retouching_natural_outlined, 'Beauty', kGroupShopping, 'beauty makeup cosmetics skincare face'),
  CategoryIconOption(Icons.dry_cleaning_outlined, 'Dry cleaning', kGroupShopping, 'dry cleaning suit tailor'),
  CategoryIconOption(Icons.smartphone_outlined, 'Smartphone', kGroupShopping, 'smartphone phone device'),
  CategoryIconOption(Icons.headphones_outlined, 'Headphones', kGroupShopping, 'headphones earbuds audio'),
  CategoryIconOption(Icons.camera_alt_outlined, 'Camera', kGroupShopping, 'camera photo'),
  CategoryIconOption(Icons.print_outlined, 'Print', kGroupShopping, 'print printing stationery'),
  CategoryIconOption(Icons.inventory_2_outlined, 'Package', kGroupShopping, 'package box parcel order amazon noon'),
  // Health
  CategoryIconOption(Icons.medication_outlined, 'Medication', kGroupHealth, 'medication medicine pills drugs'),
  CategoryIconOption(Icons.local_pharmacy_outlined, 'Pharmacy', kGroupHealth, 'pharmacy chemist'),
  CategoryIconOption(Icons.vaccines_outlined, 'Vaccine', kGroupHealth, 'vaccine injection shot'),
  CategoryIconOption(Icons.monitor_heart_outlined, 'Heart', kGroupHealth, 'heart cardio checkup monitor'),
  CategoryIconOption(Icons.psychology_outlined, 'Therapy', kGroupHealth, 'therapy psychology mental counselling'),
  CategoryIconOption(Icons.bloodtype_outlined, 'Lab', kGroupHealth, 'lab blood test analysis'),
  CategoryIconOption(Icons.health_and_safety_outlined, 'Health cover', kGroupHealth, 'health insurance cover safety'),
  CategoryIconOption(Icons.self_improvement_outlined, 'Wellness', kGroupHealth, 'wellness yoga meditation'),
  CategoryIconOption(Icons.directions_run_outlined, 'Running', kGroupHealth, 'running run jogging'),
  CategoryIconOption(Icons.sports_gymnastics_outlined, 'Gymnastics', kGroupHealth, 'gymnastics exercise pilates'),
  // Work & Education
  CategoryIconOption(Icons.business_center_outlined, 'Briefcase', kGroupWork, 'briefcase job career'),
  CategoryIconOption(Icons.badge_outlined, 'Badge', kGroupWork, 'badge id employee'),
  CategoryIconOption(Icons.computer_outlined, 'Computer', kGroupWork, 'computer desktop pc'),
  CategoryIconOption(Icons.code_outlined, 'Code', kGroupWork, 'code programming developer software'),
  CategoryIconOption(Icons.design_services_outlined, 'Design', kGroupWork, 'design freelance services'),
  CategoryIconOption(Icons.edit_note_outlined, 'Notes', kGroupWork, 'notes writing paperwork'),
  CategoryIconOption(Icons.description_outlined, 'Document', kGroupWork, 'document papers contract'),
  CategoryIconOption(Icons.mail_outline, 'Mail', kGroupWork, 'mail email post'),
  CategoryIconOption(Icons.local_post_office_outlined, 'Post office', kGroupWork, 'post office postage shipping'),
  CategoryIconOption(Icons.support_agent_outlined, 'Support', kGroupWork, 'support agent service'),
  CategoryIconOption(Icons.campaign_outlined, 'Marketing', kGroupWork, 'marketing ads campaign'),
  CategoryIconOption(Icons.groups_outlined, 'Team', kGroupWork, 'team group meeting'),
  CategoryIconOption(Icons.menu_book_outlined, 'Study', kGroupWork, 'study textbook notebook course'),
  CategoryIconOption(Icons.auto_stories_outlined, 'Stories', kGroupWork, 'stories novel reading'),
  CategoryIconOption(Icons.translate_outlined, 'Language', kGroupWork, 'language translation lessons'),
  // Leisure & Travel
  CategoryIconOption(Icons.theaters_outlined, 'Theater', kGroupLeisure, 'theater theatre show'),
  CategoryIconOption(Icons.live_tv_outlined, 'Streaming', kGroupLeisure, 'streaming shahid tv series'),
  CategoryIconOption(Icons.podcasts_outlined, 'Podcast', kGroupLeisure, 'podcast audio'),
  CategoryIconOption(Icons.library_music_outlined, 'Music library', kGroupLeisure, 'music library anghami'),
  CategoryIconOption(Icons.casino_outlined, 'Casino', kGroupLeisure, 'casino dice bet'),
  CategoryIconOption(Icons.celebration_outlined, 'Celebration', kGroupLeisure, 'celebration party wedding event'),
  CategoryIconOption(Icons.festival_outlined, 'Festival', kGroupLeisure, 'festival fair show'),
  CategoryIconOption(Icons.park_outlined, 'Park', kGroupLeisure, 'park outing picnic'),
  CategoryIconOption(Icons.beach_access_outlined, 'Beach', kGroupLeisure, 'beach summer sahel vacation'),
  CategoryIconOption(Icons.hotel_outlined, 'Hotel', kGroupLeisure, 'hotel stay booking resort'),
  CategoryIconOption(Icons.luggage_outlined, 'Luggage', kGroupLeisure, 'luggage bags trip'),
  CategoryIconOption(Icons.hiking_outlined, 'Hiking', kGroupLeisure, 'hiking camping trek'),
  CategoryIconOption(Icons.pool_outlined, 'Pool', kGroupLeisure, 'pool swimming'),
  CategoryIconOption(Icons.golf_course_outlined, 'Golf', kGroupLeisure, 'golf'),
  CategoryIconOption(Icons.sports_basketball_outlined, 'Basketball', kGroupLeisure, 'basketball'),
  CategoryIconOption(Icons.sports_tennis_outlined, 'Tennis', kGroupLeisure, 'tennis padel racket'),
  CategoryIconOption(Icons.palette_outlined, 'Art', kGroupLeisure, 'art painting hobby craft'),
  CategoryIconOption(Icons.photo_camera_outlined, 'Photography', kGroupLeisure, 'photography photos'),
  CategoryIconOption(Icons.videogame_asset_outlined, 'Console', kGroupLeisure, 'console controller playstation xbox'),
  // Misc
  CategoryIconOption(Icons.mosque_outlined, 'Mosque', kGroupMisc, 'mosque masjid prayer islamic zakat hajj umrah'),
  CategoryIconOption(Icons.church_outlined, 'Church', kGroupMisc, 'church'),
  CategoryIconOption(Icons.favorite_border, 'Heart outline', kGroupMisc, 'love heart favorite'),
  CategoryIconOption(Icons.flag_outlined, 'Flag', kGroupMisc, 'flag goal target'),
  CategoryIconOption(Icons.bookmark_border, 'Bookmark', kGroupMisc, 'bookmark save'),
  CategoryIconOption(Icons.tag_outlined, 'Tag', kGroupMisc, 'tag hashtag'),
  CategoryIconOption(Icons.extension_outlined, 'Extension', kGroupMisc, 'extension addon plugin'),
  CategoryIconOption(Icons.eco_outlined, 'Eco', kGroupMisc, 'eco green plants nature'),
  CategoryIconOption(Icons.forest_outlined, 'Forest', kGroupMisc, 'forest trees'),
  CategoryIconOption(Icons.wb_sunny_outlined, 'Sun', kGroupMisc, 'sun solar weather'),
  CategoryIconOption(Icons.nights_stay_outlined, 'Night', kGroupMisc, 'night moon ramadan'),
  CategoryIconOption(Icons.language_outlined, 'Globe', kGroupMisc, 'globe world website domain'),
  CategoryIconOption(Icons.notifications_none_outlined, 'Reminder', kGroupMisc, 'reminder alert'),
  CategoryIconOption(Icons.help_outline, 'Unknown', kGroupMisc, 'unknown other uncategorized'),
  CategoryIconOption(Icons.more_horiz, 'More', kGroupMisc, 'more other misc'),
  CategoryIconOption(Icons.undo_outlined, 'Refund', kGroupMisc, 'refund return reversal cashback'),
  CategoryIconOption(Icons.tune_outlined, 'Adjustment', kGroupMisc, 'adjustment balance correction fix'),
];

/// Group for the icon at 0-based [i] of the full catalogue.
String iconGroupAt(int i) {
  final o = kCategoryIconOptions[i];
  if (o.group.isNotEmpty) return o.group;
  return _original[o.label]?.$1 ?? kGroupMisc;
}

String _keywordsAt(int i) {
  final o = kCategoryIconOptions[i];
  if (o.keywords.isNotEmpty) return '${o.label} ${o.keywords}';
  return '${o.label} ${_original[o.label]?.$2 ?? ''}';
}

/// Arabic hints so Arabic category names still resolve offline.
const Map<String, String> _arabic = {
  'بنزين': 'Gas',
  'وقود': 'Gas',
  'زيت': 'Oil',
  'سيارة': 'Car',
  'عربية': 'Car',
  'مواصلات': 'Bus',
  'اكل': 'Food',
  'أكل': 'Food',
  'طعام': 'Food',
  'مطعم': 'Food',
  'قهوة': 'Coffee',
  'بقالة': 'Grocery',
  'سوبر': 'Grocery',
  'ايجار': 'Home',
  'إيجار': 'Home',
  'كهرباء': 'Electricity',
  'مياه': 'Water',
  'نت': 'Internet',
  'انترنت': 'Internet',
  'موبايل': 'Phone',
  'دواء': 'Medication',
  'دكتور': 'Medical',
  'مستشفى': 'Hospital',
  'جمعية': 'Savings',
  'مدرسة': 'School',
  'تعليم': 'School',
  'ملابس': 'Clothes',
  'هدية': 'Gift',
  'راتب': 'Cash',
  'سفر': 'Travel',
  'جيم': 'Gym',
};

List<String> _tokens(String s) => s
    .toLowerCase()
    .split(RegExp(r'[^a-z0-9\u0600-\u06FF]+'))
    .where((t) => t.isNotEmpty)
    .toList();

double _scoreText(List<String> toks, List<String> kws, String label) {
  var score = 0.0;
  final labelL = label.toLowerCase();
  for (final t in toks) {
    for (final k in kws) {
      if (t == k) {
        score += 3;
      } else if (t.length >= 4 && k.length >= 4 && (k.startsWith(t) || t.startsWith(k))) {
        score += 2;
      }
    }
    if (labelL == t) score += 2;
  }
  return score;
}

/// Offline "Auto" icon. Keyword and synonym scoring on the name first, then
/// the parent category's name as context, then the type as the last resort.
/// Returns a 1-based catalogue index, or 0 when nothing matches.
int suggestCategoryIconIndex(String name,
    {String? parentName, String type = 'expense'}) {
  final nameToks = _tokens(name);
  final parentToks = _tokens(parentName ?? '');
  // Arabic words add their English target as extra tokens.
  for (final t in [...nameToks]) {
    final a = _arabic[t];
    if (a != null) nameToks.addAll(_tokens(a));
  }
  for (final t in [...parentToks]) {
    final a = _arabic[t];
    if (a != null) parentToks.addAll(_tokens(a));
  }
  var best = 0;
  var bestScore = 0.0;
  for (var i = 0; i < kCategoryIconOptions.length; i++) {
    final kws = _tokens(_keywordsAt(i));
    final label = kCategoryIconOptions[i].label;
    final s = _scoreText(nameToks, kws, label) * 3 +
        _scoreText(parentToks, kws, label);
    // Prefer the more specific (later, extra) icon on a tie.
    if (s > bestScore || (s == bestScore && s > 0)) {
      bestScore = s;
      best = i + 1;
    }
  }
  if (bestScore > 0) return best;
  final byType = switch (type) {
    'income' => 'Cash',
    'transfer' => 'Transfer',
    _ => '',
  };
  if (byType.isNotEmpty) {
    final i = kCategoryIconOptions.indexWhere((o) => o.label == byType);
    if (i >= 0) return i + 1;
  }
  return 0;
}
