// note: "What's new" popup shown once after an update, and from Settings > About.
// It shows only the entry for the version the app is running; every past
// version lives in Settings > Changelog (changelog_screen.dart). No network,
// no extra packages. Content is the list below.
import 'package:flutter/material.dart';
import '../changelog/launch_record.dart';
import '../utils/app_version.dart';
import '../utils/numerals.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import 'debts_loans_screen.dart';
import 'transactions_screen.dart';
import 'accounts_screen.dart';

/// What kind of change an entry is, so the card can group them: something
/// added, something that behaves differently, or something that was wrong.
enum ChangeKind { feature, change, fix, improved }

class ChangeItem {
  final IconData icon;
  final String title;
  final String detail;
  final ChangeKind kind;
  final String? titleAr;
  final String? detailAr;
  const ChangeItem(this.icon, this.title, this.detail,
      {this.kind = ChangeKind.change, this.titleAr, this.detailAr});
}

class ReleaseNotes {
  final String version;
  final String headline;
  final String? headlineAr;
  final Color color;
  final List<ChangeItem> items;

  const ReleaseNotes(this.version, this.headline, this.color, this.items,
      {this.headlineAr});
}

const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.22.2.1.135', 'One Ledger', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.upload_file_rounded,
        'Your ledger comes in from Cashew',
        'Pick Cashew\'s data file or its CSV. The accounts you already have are matched by name, the new ones are listed as new, and every line waits on one review screen with its account, category, date and amount. Nothing is written until you press Import.',
        kind: ChangeKind.feature,
        titleAr: 'دفترك بيدخل من كاشيو',
        detailAr:
            'اختار ملف بيانات كاشيو أو الـ CSV بتاعه. الحسابات اللي عندك بتتطابق بالاسم، والجديدة بتتكتب جديدة، وكل سطر بيستنى على شاشة مراجعة واحدة بحسابه وتصنيفه وتاريخه ومبلغه. ومفيش حاجة بتتكتب قبل ما تدوس استيراد.',
    ),
    ChangeItem(
        Icons.checklist_rounded,
        'The lines you are unsure about are yours',
        'The screen separates what it matched, what needs your call and what it left out. A category you pick once applies to the whole selection, and a balance line from Cashew arrives as a correction, so it is in the account history and deleting it is the undo.',
        kind: ChangeKind.feature,
        titleAr: 'السطور اللي مش متأكد منها بتبقى لك',
        detailAr:
            'الشاشة بتفصل المطابق، واللي محتاج قرارك، واللي اتستبعد. وتصنيف بتختاره مرة بيتطبق على التحديد كله، وسطر الرصيد من كاشيو بييجي تصحيح، فبيظهر في سجل الحساب ومسحه هو التراجع.',
    ),
    ChangeItem(
        Icons.edit_note_rounded,
        'Change a whole selection at once',
        'Category, account, direction, date and time, amount, description, note and currency, applied to everything you selected: the same surface a single row gets.',
        kind: ChangeKind.feature,
        titleAr: 'غيّر التحديد كله مرة واحدة',
        detailAr:
            'التصنيف، والحساب، والنوع، والتاريخ والوقت، والمبلغ، والوصف، والملاحظة، والعملة، بيتطبقوا على كل اللي حددته: نفس السطح اللي السطر الواحد بياخده.',
    ),
    ChangeItem(
        Icons.fingerprint_rounded,
        'It cannot come in twice',
        'Every import is a batch and every row carries its stamp and a fingerprint. Running the same file again offers to replace what it already wrote or to cancel, and the rows from your first import are adopted in place rather than added again.',
        kind: ChangeKind.feature,
        titleAr: 'ما ينفعش يدخل مرتين',
        detailAr:
            'كل استيراد بقى دفعة وكل سطر شايل ختمها وبصمتها. تشغّل نفس الملف تاني بيقولك تستبدل اللي اتكتب أو تلغي، وسطور أول استيراد بتتبنّى في مكانها بدل ما تتضاف تاني.',
    ),
    ChangeItem(
        Icons.sync_rounded,
        'The Past band follows an edit',
        'It reloaded on how many rows the ledger held, so an amount edited in place, a split changed or rates arriving after the first paint left it on the old figure while the Trends sheet was already right. It reloads on the rows themselves now.',
        kind: ChangeKind.fix,
        titleAr: 'شريط اللي فات بقى يتابع التعديل',
        detailAr:
            'كان بيعيد التحميل على عدد السطور، فتعديل مبلغ في مكانه أو تقسيمة اتغيرت أو أسعار بتوصل بعد أول رسم كانت بتسيبه على الرقم القديم وشيت الاتجاهات أصلاً صح. بقى بيعيد التحميل على السطور نفسها.',
    ),
    ChangeItem(
        Icons.view_agenda_rounded,
        'More is one short row per tool',
        'The hub\'s nine tools are short rows now: an icon, the name and the one number that matters, two to a row at half the height they were. Circles count circles, plans count open plans, and Analysis says the period it opens on.',
        kind: ChangeKind.change,
        titleAr: 'المزيد بقى سطر قصير لكل أداة',
        detailAr:
            'أدوات المزيد التسعة بقت سطور قصيرة: أيقونة والاسم والرقم الوحيد اللي يهم، اتنين في السطر بنص الطول اللي كانوا عليه. الجمعيات بتعد الجمعيات، والخطط بتعد الخطط المفتوحة، والتحليل بيقول الفترة اللي بيفتح عليها.',
    ),
    ChangeItem(
        Icons.event_repeat_rounded,
        'Instalments say what is left and when they end',
        'The month\'s figure carries the whole picture beside it, what is still to be paid across every plan, and each card says what is left of what its plans started at and the month of the last payment. A card with nothing open shows no line, and the title now sits on the same axis as the month and the figure.',
        kind: ChangeKind.feature,
        titleAr: 'التقسيط بقى بيقول فاضل إيه وبيخلص إمتى',
        detailAr:
            'رقم الشهر بقى جنبه الصورة الكاملة، اللي لسه متبقي على كل الخطط، وكل بطاقة بتقول فاضل إيه من اللي خططها بدأت بيه وشهر آخر قسط. والبطاقة اللي مفيش عليها حاجة مفتوحة مابتعرضش سطر، والعنوان بقى على نفس محور الشهر والرقم.',
    ),
    ChangeItem(
        Icons.account_balance_wallet_rounded,
        'The card page has one available figure',
        'The top figure was the statement\'s own available, which left out what the running plans will still take, while a row underneath showed the true one, so the same card offered two answers. The top figure is what he can still spend now, and the still-to-be-billed amount explains it in the sentence under it instead of competing with it.',
        kind: ChangeKind.fix,
        titleAr: 'صفحة البطاقة بقى لها رقم متاح واحد',
        detailAr:
            'الرقم اللي فوق كان المتاح بتاع الكشف، اللي مابيحسبش اللي الخطط الجارية لسه هتاخده، والسطر اللي تحته كان بيوري الرقم الصح، فالبطاقة الواحدة كانت بتدي إجابتين. الرقم اللي فوق بقى الفلوس اللي يقدر يصرفها دلوقتي، والمبلغ اللي لسه هيتفوتر بيشرحه في الجملة اللي تحته بدل ما ينافسه.',
    ),
  ], headlineAr: 'دفتر واحد'),
  ReleaseNotes('1.22.2.0.134', 'One Door', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.explore_rounded,
        'Position, in three bands',
        'A fourth tab between Transactions and More. Now: safe to spend with the two lines that explain it, the shortfall when the plan goes under, net worth as a row and the reserve. Next: what is due in thirty days with its parts, the next five dues and the next three months. Past: the period\'s spending and income, the change against the window before it, the biggest expense and the top six categories.',
        kind: ChangeKind.feature,
        titleAr: 'المركز، على تلات شرايط',
        detailAr:
            'تاب رابع بين المعاملات والمزيد. دلوقتي: الآمن للصرف بالسطرين اللي بيشرحوه، والعجز لما الخطة تنزل تحت، وصافي الثروة كسطر، والاحتياطي. الجاي: اللي مستحق في تلاتين يوم بمكوّناته، وخمس استحقاقات جاية، وتلات شهور جاية. اللي فات: صرف الفترة ودخلها، والتغيّر مقابل الفترة اللي قبلها، وأكبر مصروف، وأكبر ست فئات.',
    ),
    ChangeItem(
        Icons.pie_chart_outline_rounded,
        'The thirty-day total says its parts',
        'Bills, instalments, loans and what he owes people: four parts that sum to the headline. Every line it counted before is in one of the four, and savings goals stay outside it, so the figure does not move.',
        kind: ChangeKind.feature,
        titleAr: 'إجمالي التلاتين يوم بقى بيقول مكوّناته',
        detailAr:
            'فواتير، وأقساط، وقروض، واللي هو مدين بيه لناس: أربع حتت مجموعهم هو العنوان. وكل سطر كان داخل فيه موجود في واحدة من الأربعة، ومدخرات الأهداف فضلت برّه، فالرقم ما اتحركش.',
    ),
    ChangeItem(
        Icons.touch_app_rounded,
        'Every figure opens its rows',
        'Spent opens the transactions list on the period\'s expenses and income on its income, with the period as a chip under the header and a clear. The filter sheet gains a period row: both ends picked together, an any-period state, and a place in the active strip and in reset-all.',
        kind: ChangeKind.feature,
        titleAr: 'كل رقم بيفتح سطوره',
        detailAr:
            'المصروف بيفتح قايمة المعاملات على مصاريف الفترة، والدخل على دخلها، والفترة كشريحة تحت الهيدر بزرار مسح. وشيت الفلتر بقى فيه سطر فترة: الطرفين بيتختاروا مع بعض، وحالة «أي فترة»، ومكان في شريط الفلاتر الشغّالة وفي مسح الكل.',
    ),
    ChangeItem(
        Icons.grid_view_rounded,
        'Five sheets and a month grid',
        'Safe to spend\'s arithmetic, worth\'s composition with a door on every row, the forward list, a month\'s projection and a day\'s lines. The Next band gets a month grid: one cell per day, a dot where something is due, today outlined, and a cell opens that day.',
        kind: ChangeKind.feature,
        titleAr: 'خمس شيتات وشبكة شهر',
        detailAr:
            'حساب الآمن للصرف، وتكوين الثروة وعلى كل سطر باب، وقايمة الالتزامات الجاية، وتوقّع شهر، وسطور يوم. وشريط الجاي خد شبكة شهر: خانة لكل يوم، ونقطة على كل يوم عليه حاجة، والنهاردة متحوّط، والخانة بتفتح اليوم.',
    ),
    ChangeItem(
        Icons.swap_horiz_rounded,
        'Trends is a sheet in Position',
        'Analysis goes from four tabs to three: this month, year by year, Wrapped. The Trends body is the same widget on the same engine, hosted by the Past band, so nothing is recomputed. The tile on Home that opened Trends opens the Past band.',
        kind: ChangeKind.change,
        titleAr: 'الاتجاهات بقت شيت في المركز',
        detailAr:
            'التحليل بقى تلات تابات بدل أربعة: الشهر ده، سنة بسنة، والتغليف. وجسم الاتجاهات هو نفس الويدجت على نفس المحرك، مضيفه شريط اللي فات، فمفيش حاجة بتتحسب تاني. والبلاطة في الرئيسية اللي كانت بتفتح الاتجاهات بقت بتفتح شريط اللي فات.',
    ),
    ChangeItem(
        Icons.settings_rounded,
        'More is one door',
        'The gear, the subtitle, the net-worth hero and the Settings card are gone; the four sections are one grid under Tools. The settings body is four sections with the theme, language and currency chips on top, drawn by More and nowhere else.',
        kind: ChangeKind.change,
        titleAr: 'المزيد بقى باب واحد',
        detailAr:
            'الجير، والسطر اللي تحته، وهيرو صافي الثروة، وكارت الإعدادات اتشالوا؛ الأقسام الأربعة بقوا شبكة واحدة تحت الأدوات. وجسم الإعدادات أربع أقسام والتلات شرائح فوق، بيترسم في المزيد وبس.',
    ),
  ], headlineAr: 'باب واحد'),
  ReleaseNotes('1.22.1.3.133', 'Counted Once', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.filter_alt_off_rounded,
        'The duplicate warning means it',
        'It fired on any two payments that cost the same, whatever they were for. It compares the account, the card the money left on, the amount in its own currency, the direction, two calendar days and the words now. Two coffees on consecutive days are not one payment any more, and a payment made on a debit card is caught when it is entered twice instead of never being caught at all.',
        kind: ChangeKind.fix,
        titleAr: 'تحذير التكرار بقى بيفرّق',
        detailAr:
            'كان بيطلع على أي معاملتين بنفس المبلغ، مهما كانوا. بقى بيقارن الحساب، والكارت اللي الفلوس خرجت منه، والمبلغ بعملته، والاتجاه، ويومين ميلاديين، والكلام. قهوتين في يومين ورا بعض مش معاملة واحدة خلاص، والمعاملة على كارت الدفع بقت بتتكشف لو اتسجلت مرتين بدل ما كانت تفوت خالص.',
    ),
    ChangeItem(
        Icons.receipt_long_rounded,
        'The dialog shows which payment it is',
        'Three rows that read 20.00 EGP on 22 Dec told you nothing, so the only honest answer was Save anyway. Each row carries the words, the category, the account when it is not the one you are saving on, and the time.',
        kind: ChangeKind.fix,
        titleAr: 'النافذة بتوريك المعاملة',
        detailAr:
            'تلات سطور مكتوب فيهم ٢٠٫٠٠ ج.م في ٢٢ ديسمبر مش بيقولوا حاجة، فالحل الوحيد كان «احفظ برضه». كل سطر بقى شايل الكلام، والفئة، والحساب لو مش اللي بتسجل عليه، والوقت.',
    ),
    ChangeItem(
        Icons.swap_horiz_rounded,
        'Money in and out finds the transfers',
        'A transfer carries its own category, so the chip matched nothing while the line above it counted the transfers. The four chips cover everything exactly once, and each day header carries what that day did to the account, signed.',
        kind: ChangeKind.fix,
        titleAr: 'داخل وخارج بيلاقي التحويلات',
        detailAr:
            'التحويل ليه فئة خاصة، فالشريط ما كانش بيلاقي حاجة والسطر اللي فوقه بيعد التحويلات. الأربع شرائح بقوا بيغطوا كل حاجة مرة واحدة، وكل عنوان يوم بقى شايل اللي اليوم عمله في الحساب، بإشارته.',
    ),
    ChangeItem(
        Icons.call_split_rounded,
        'A transfer counts once',
        '3,831.50 was the same money counted twice: a transfer onto a card that belongs to that account puts both legs on that account. One figure per transfer now, signed, summed by its group.',
        kind: ChangeKind.fix,
        titleAr: 'التحويل بيتحسب مرة واحدة',
        detailAr:
            '٣٬٨٣١٫٥٠ كانت نفس الفلوس محسوبة مرتين: التحويل على كارت الحساب نفسه بيخلي الرجلين على نفس الحساب. بقى رقم واحد لكل تحويل، بإشارته، مجموع بالمجموعة.',
    ),
    ChangeItem(
        Icons.edit_note_rounded,
        'A hand edit is in the history, and names its entry',
        'A manual balance edit and a reconcile both write one row and name the transaction they wrote, so the row opens it and deleting the correction is the undo. Gold repricing writes none. The period line stops calling a balance change income: money in and out come from transactions, and loans landing, savings contributions and corrections are their own figure, Balance changes.',
        kind: ChangeKind.fix,
        titleAr: 'تعديل الإيد في السجل وباسم معاملته',
        detailAr:
            'تعديل الرصيد بإيدك والمطابقة بقوا بيكتبوا سطر واحد وبيسموا المعاملة اللي كتبوها، فالسطر بيفتحها ومسح التصحيح هو التراجع. وإعادة تسعير الدهب ما بتكتبش حاجة. وسطر الفترة بقى ما بيسمّيش تغيير الرصيد دخل: الداخل والخارج من المعاملات بس، والقروض اللي بتنزل والمدخرات والتصحيحات بقوا رقم لوحدهم، تغييرات الرصيد.',
    ),
    ChangeItem(
        Icons.credit_card_rounded,
        'The card page has a name for each figure',
        'What the issuer still allows is Credit available, and Available is what is left after the instalments, on the card page, the cards header and the account pickers. A card that owes nothing says when the next statement is instead of counting down to a payment that does not exist, and the instalments tile names the month it shows.',
        kind: ChangeKind.fix,
        titleAr: 'صفحة الكارت بقى لكل رقم اسم',
        detailAr:
            'المتاح من الحد هو متاح المُصدر، و«المتاح» هو اللي فاضل بعد الأقساط، في صفحة الكارت وهيدر الكروت واختيار الحساب. والكارت اللي مش عليه حاجة بيقول الكشف الجاي إمتى بدل ما يعدّ لدفعة مش موجودة، وبلاطة الأقساط بقت بتسمّي الشهر اللي بتوريه.',
    ),
  ], headlineAr: 'مرة واحدة'),
  ReleaseNotes('1.22.1.2.132', 'Glass', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.blur_on_rounded,
        'Every sheet comes up on glass',
        'The page behind a pop-up blurs and dims instead of being replaced, and the sheet is a dark pane over it: black enough to read on, with the page still faintly under it where a bright card sits behind. Twenty-one sheets that each painted their own block now share that one surface. Three keep their own, because each is wrapped in a theme that paints an opaque box over the backdrop.',
        kind: ChangeKind.change,
        titleAr: 'كل شيت بيطلع على زجاج',
        detailAr:
            'الصفحة اللي ورا أي نافذة بتبقى مموّهة وغمقانة بدل ما تتشال، والشيت بيطلع عليها لوح غامق: أسود يكفي للقراية، والصفحة لسه باينة تحته خفيف لو فيه كارت فاتح وراه. واحد وعشرين شيت كان كل واحد بيرسم بلوكه بقوا على السطح الواحد ده. وتلاتة فضلوا لوحدهم، لأن كل واحد منهم ملفوف بثيم بيرسم صندوق معتم فوق الخلفية.',
    ),
    ChangeItem(
        Icons.touch_app_rounded,
        'The button takes the app accent',
        'Every sheet that saves, applies or confirms drew the theme\'s lavender primary. It draws the app\'s own accent now, in both languages, so a sheet belongs to the page behind it.',
        kind: ChangeKind.change,
        titleAr: 'الزرار بلون التطبيق',
        detailAr:
            'كل شيت بيحفظ أو بيطبّق أو بيأكد كان بيرسم اللون البنفسجي الافتراضي. بقى يرسم لون التطبيق نفسه، في اللغتين، فالشيت بقى تابع للصفحة اللي وراه.',
    ),
    ChangeItem(
        Icons.vertical_align_bottom_rounded,
        'The button you could not see',
        'Create Preset and Save Changes sat at the end of forms longer than a phone, below the fold. Both are pinned under the scroll now, so the button that finishes a form is on the first screen.',
        kind: ChangeKind.fix,
        titleAr: 'الزرار اللي مكانش بيتشاف',
        detailAr:
            'إنشاء نموذج وحفظ التغييرات كانوا في آخر فورم أطول من الموبايل، تحت الشاشة. الاتنين بقوا مثبّتين تحت الاسكرول، فالزرار اللي بيخلص الفورم بقى في أول شاشة.',
    ),
    ChangeItem(
        Icons.translate_rounded,
        'The account groups speak Arabic',
        'CASH & BANK and CARDS & PAYLATER were the English words themselves, used as lookup keys, so an Arabic sheet carried them in Latin. They read نقد وبنك, محافظ إلكترونية, مدخرات and بطاقات ودفع آجل, and the letter-spacing that suits Latin capitals is off for Arabic, where it pulls the joins apart.',
        kind: ChangeKind.fix,
        titleAr: 'مجموعات الحسابات بقت بالعربي',
        detailAr:
            'CASH & BANK و CARDS & PAYLATER كانوا الكلمات الإنجليزي نفسها ومستخدمين كمفاتيح، فالشيت العربي كان شايلهم بحروف لاتيني. بقوا نقد وبنك، محافظ إلكترونية، مدخرات، وبطاقات ودفع آجل، والمسافة بين الحروف اللي بتناسب اللاتيني اتشالت من العربي لأنها بتفك الوصل.',
    ),
    ChangeItem(
        Icons.backup_rounded,
        'Backups carry the app name',
        'A backup was still called expensy_backup_..., the automatic ones expensy_auto_..., and the snapshot before a restore and the selective export carried the same old name, as did the Excel export and the PDF report. They are qirsh_... now. Files already on the phone keep their names and still restore, and the automatic backup keeps counting both names so none is stranded.',
        kind: ChangeKind.fix,
        titleAr: 'الباك اب بقى باسم التطبيق',
        detailAr:
            'الباك اب كان لسه اسمه expensy_backup_...، والاوتوماتيك expensy_auto_...، والنسخة اللي بتتعمل قبل الاسترجاع والتصدير الانتقائي كانوا شايلين نفس الاسم القديم، وكذلك تصدير الإكسل وتقرير الـ PDF. بقوا qirsh_... الملفات اللي على الموبايل فضلت باسمها ولسه بتترجع، والباك اب الاوتوماتيك لسه بيعدّ الاسمين فمفيش ملف بيتوه.',
    ),
  ]),
  ReleaseNotes('1.22.1.2.131', 'One Figure', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.account_balance_wallet_rounded,
        'The row says what is in the account',
        'It carried the month and no balance, so the list could not tell him what was in CIB. The balance is the figure again, with the month under it as a small coloured line, and a month that moved nothing says nothing at all.',
        kind: ChangeKind.fix,
        titleAr: 'السطر بيقول اللي في الحساب',
        detailAr:
            'السطر كان شايل حركة الشهر من غير رصيد، فالقائمة ماكانتش تقدر تقول اللي في CIB. الرصيد رجع هو الرقم، والحركة تحته سطر صغير بلون، والشهر اللي مافيهوش حركة مابيقولش حاجة خالص.',
    ),
    ChangeItem(
        Icons.compare_arrows_rounded,
        'The account page answers the period',
        'One net figure for the period, the period before it beside it with its own dates, and income and spending on one line under them. The count moved to the list header where it counts the list, the four filters sit on one row, and the period control sits on the figure it changes.',
        kind: ChangeKind.change,
        titleAr: 'صفحة الحساب بترد على الفترة',
        detailAr:
            'رقم واحد صافي للفترة، والفترة اللي قبلها جنبه بتاريخها، والدخل والمصروف في سطر واحد تحتهم. العدّ نزل على عنوان القائمة بيعدّ اللي فيها، والفلاتر الأربعة بقوا على سطر واحد، وتحكم الفترة بقى على الرقم اللي بيغيّره.',
    ),
    ChangeItem(
        Icons.credit_card_rounded,
        'The card page answers what is owed',
        'The statement balance with its due date and how close it is beside it, available credit next to it, and the statement date, the unbilled amount and the limit on one line. The card art keeps its bar and lost the sentence the panel now says.',
        kind: ChangeKind.change,
        titleAr: 'صفحة البطاقة بترد على المطلوب',
        detailAr:
            'رصيد الكشف ومعاه تاريخ الاستحقاق وقربها منه، والمتاح جنبه، وتاريخ الكشف وغير المفوتر والحد على سطر واحد. كارت البطاقة فضل فيه الشريط، وشال السطر اللي البانل بقى يقوله.',
    ),
    ChangeItem(
        Icons.category_outlined,
        'The add sheet asks the kind first',
        'The kind is the decision that decides every field after it, so it comes before the name. The set-aside switch appears where it means something: a savings account, or an account that already has it on.',
        kind: ChangeKind.change,
        titleAr: 'شيت الإضافة بيسأل النوع الأول',
        detailAr:
            'النوع هو القرار اللي بيحدد كل خانة بعده، فبقى قبل الاسم. ومفتاح التخصيص بقى يظهر في مكانه: حساب توفير، أو حساب شغال عليه بالفعل.',
    ),
    ChangeItem(
        Icons.translate_rounded,
        'The card page speaks the app language',
        'Its "see all" drew two solid blocks in both languages because the button style dropped the font family, and its reconcile row and dialog were hardcoded English whose sentence ran English words into Arabic figures. Both read in the app language now, and the filter row fits without a chip cut at the edge.',
        kind: ChangeKind.fix,
        titleAr: 'صفحة البطاقة بتتكلم لغة التطبيق',
        detailAr:
            'زرار «عرض الكل» كان بيرسم مستطيلين مكان الكلمتين في اللغتين لأن ستايل الزرار كان بيشيل نوع الخط، وسطر مطابقة الرصيد وحواره كانوا إنجليزي ثابت وكلامهم بيخلط كلمات إنجليزي بأرقام عربي. الاتنين بقوا بلغة التطبيق، وسطر الفلاتر بقى يوسع من غير ما يتقطع.',
    ),
  ]),
  ReleaseNotes('1.22.1.2.130', 'Own Language', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.system_update_alt_rounded,
        'The updater installs again',
        'The downloaded file landed in a folder the app could not hand to Android\'s installer, so every update failed at the last step and the phone stayed on an older build. It lands where the installer can reach it now, and a test holds that folder to the app\'s own sharing rules.',
        kind: ChangeKind.fix,
        titleAr: 'التحديث بقى بيتثبّت تاني',
        detailAr:
            'الملف اللي كان بيتنزّل كان بيروح في مجلد التطبيق مش قادر يسلّمه لمثبّت أندرويد، فكل تحديث كان بيفشل في آخر خطوة والموبايل يفضل على نسخة قديمة. دلوقتي بينزل في المكان اللي المثبّت بيوصله، وفيه اختبار بيمسك المجلد ده على قواعد المشاركة بتاعة التطبيق.',
    ),
    ChangeItem(
        Icons.notes_rounded,
        'The card speaks the screen\'s language',
        'The notes printed their Markdown as plain text, and on an Arabic screen an English body was mangled by the direction. The card draws headings, bold and bullets properly, scrolls a long body inside itself, and shows no body at all when it has nothing in the screen\'s language to say.',
        kind: ChangeKind.fix,
        titleAr: 'الكارت بيتكلم لغة الشاشة',
        detailAr:
            'الملاحظات كانت بتطبع علامات الماركداون كنص، وعلى شاشة عربي النص الإنجليزي كان بيتلخبط بسبب اتجاه الكتابة. دلوقتي الكارت بيعرض العناوين والتغميق والنقط صح، والملاحظات الطويلة بتتحرك جوّه، ولو مفيش حاجة بلغة الشاشة مايعرضش نص خالص.',
    ),
    ChangeItem(
        Icons.trending_up_rounded,
        'The month ahead counts every plan',
        'A subscription with no end date was contributing zero to the calendar\'s forward total. Every plan counts now, the card takes the full width, and its lines say which way the money goes - money he owes reads "You owe people".',
        kind: ChangeKind.fix,
        titleAr: 'الشهر الجاي بيحسب كل حاجة',
        detailAr:
            'الاشتراك اللي مش ليه تاريخ نهاية كان بيتحسب صفر في كارت التقويم. دلوقتي كل خطة بتتحسب، والكارت بقى واخد العرض كله، وسطوره بتقول الفلوس رايحة فين: «إنت عليك لناس» بدل «مستحقات متوقع استردادها».',
    ),
    ChangeItem(
        Icons.fact_check_outlined,
        'A skipped instalment is not a paid one',
        'The loan page counted every instalment in the schedule as paid, so a plan with a skip read as further along than it was. The count follows money now, and the Log Payment button sits inside the empty state when nothing is logged.',
        kind: ChangeKind.fix,
        titleAr: 'القسط اللي عدّى مش قسط مدفوع',
        detailAr:
            'صفحة القرض كانت بتحسب كل قسط في الجدول مدفوع، فالخطة اللي فيها قسط عدّى كانت بتبان أقدم من حقيقتها. العدّ بقى على الفلوس اللي اتدفعت فعلًا، وزر تسجيل الدفعة بقى جوّه الحالة الفاضية لو مفيش دفعات.',
    ),
    ChangeItem(
        Icons.receipt_long_outlined,
        'The sheets say the same thing',
        'The pay and skip sheets each built their own summary line and already disagreed: one said "Varies" in English, another 0.00, for the same plan. The line is built in one place, the amount leads the sheet, and its account row and help read in the app\'s language.',
        kind: ChangeKind.change,
        titleAr: 'الشيتات بتقول نفس الكلام',
        detailAr:
            'شيتات الدفع والتخطي كان كل واحد بيبني سطر الملخص بنفسه وكانوا مختلفين: واحد بيقول Varies بالإنجليزي والتاني ٠.٠٠ لنفس الخطة. السطر بقى في مكان واحد، والمبلغ بقى هو العنوان، وسطر الحساب والمساعدة بقوا بلغة التطبيق.',
    ),
    ChangeItem(
        Icons.calendar_month_outlined,
        'One month, one control, one total',
        'The plans screen states the month once, at the top, above the total it belongs to; the cards below are a breakdown of that month. The colour behind every page in debts and instalments follows one rule now, and the debt page\'s colour sits behind its amount.',
        kind: ChangeKind.change,
        titleAr: 'شهر واحد، تحكم واحد، رقم واحد',
        detailAr:
            'شاشة التقسيط بقت تقول الشهر مرة واحدة فوق قبل الرقم اللي بيخصه، والكروت اللي تحتها تفصيلة الشهر ده. واللون ورا كل صفحة في الديون والتقسيط بقى على قاعدة واحدة، واللون في صفحة الدين بقى ورا المبلغ.',
    ),
  ]),
  ReleaseNotes('1.22.1.1.129', 'Reachable', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.system_update_alt_rounded,
        'The updater installs again',
        'The downloaded file landed in a folder the app could not hand to Android\'s installer, so every update failed at the last step and the phone stayed on an older build. It lands where the installer can reach it now, and a test holds that folder to the app\'s own sharing rules.',
        kind: ChangeKind.fix,
        titleAr: 'التحديث بقى بيتثبّت تاني',
        detailAr:
            'الملف اللي كان بيتنزّل كان بيروح في مجلد التطبيق مش قادر يسلّمه لمثبّت أندرويد، فكل تحديث كان بيفشل في آخر خطوة والموبايل يفضل على نسخة قديمة. دلوقتي بينزل في المكان اللي المثبّت بيوصله، وفيه اختبار بيمسك المجلد ده على قواعد المشاركة بتاعة التطبيق.',
    ),
    ChangeItem(
        Icons.notes_rounded,
        'The release notes read as notes',
        'The card printed the markers of the notes instead of the notes. It draws headings, bold, code and bullets properly now, and a body longer than the card scrolls inside it instead of running under the buttons.',
        kind: ChangeKind.fix,
        titleAr: 'ملاحظات الإصدار بقت تتقري',
        detailAr:
            'الكارت كان بيطبع علامات الملاحظات بدل الملاحظات نفسها. دلوقتي بيعرض العناوين والتغميق والكود والنقط صح، والملاحظات الطويلة بتتحرك جوّه الكارت بدل ما تخرج من تحت الزراير.',
    ),
    ChangeItem(
        Icons.trending_up_rounded,
        'The month ahead counts every plan',
        'A subscription with no end date was contributing zero to the calendar\'s forward total. Every plan counts now, and the three lines under the total say which way the money goes - money he owes reads "You owe people".',
        kind: ChangeKind.fix,
        titleAr: 'الشهر الجاي بيحسب كل حاجة',
        detailAr:
            'الاشتراك اللي مش ليه تاريخ نهاية كان بيتحسب صفر في كارت التقويم. دلوقتي كل خطة بتتحسب، والتلات سطور تحت الرقم بقوا يقولوا الفلوس رايحة فين: «إنت عليك لناس» بدل «مستحقات متوقع استردادها».',
    ),
    ChangeItem(
        Icons.fact_check_outlined,
        'A skipped instalment is not a paid one',
        'The loan page counted every instalment in the schedule as paid, so a plan with a skip read as further along than it was. The count follows money now.',
        kind: ChangeKind.fix,
        titleAr: 'القسط اللي عدّى مش قسط مدفوع',
        detailAr:
            'صفحة القرض كانت بتحسب كل قسط في الجدول مدفوع، فالخطة اللي فيها قسط عدّى كانت بتبان أقدم من حقيقتها. العدّ بقى على الفلوس اللي اتدفعت فعلًا.',
    ),
    ChangeItem(
        Icons.calendar_month_outlined,
        'One month, one control, one total',
        'The plans screen states the month once, at the top, above the total it belongs to; the cards below are a breakdown of that month instead of repeating it once each.',
        kind: ChangeKind.change,
        titleAr: 'شهر واحد، تحكم واحد، رقم واحد',
        detailAr:
            'شاشة التقسيط بقت تقول الشهر مرة واحدة فوق، قبل الرقم اللي بيخصه، والكروت اللي تحتها بقت تفصيلة الشهر ده بدل ما كل كارت يكرر الشهر.',
    ),
    ChangeItem(
        Icons.color_lens_outlined,
        'One rule for the colour',
        'Every page in debts and instalments shares one reach for the colour behind it: strongest behind the hero, gone before the first screen ends. The debt page\'s colour sits behind its amount instead of filling the block.',
        kind: ChangeKind.change,
        titleAr: 'قاعدة واحدة للون',
        detailAr:
            'كل صفحة في الديون والتقسيط بقى ليها نفس المدى للون اللي وراها: أقوى حاجة ورا الرقم الكبير، وبيخلص قبل آخر الشاشة الأولى. وفي صفحة الدين اللون بقى ورا المبلغ بدل ما يملأ المستطيل.',
    ),
  ]),
  ReleaseNotes('1.22.1.0.128', 'One Rule', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.fact_check_outlined,
        'A skipped instalment is not a paid one',
        'The loan page counted every instalment in the schedule as paid, so a plan with a skip read as further along than it was. The count follows money now, and a test keeps a skip sitting between two real payments.',
        kind: ChangeKind.fix,
        titleAr: 'القسط اللي عدّى مش قسط مدفوع',
        detailAr:
            'صفحة القرض كانت بتحسب كل قسط في الجدول مدفوع، فالخطة اللي فيها قسط عدّى كانت بتبان أقدم من حقيقتها. العدّ بقى على الفلوس اللي اتدفعت فعلًا، وفيه اختبار بيمسك الحالة دي.',
    ),
    ChangeItem(
        Icons.trending_up_rounded,
        'The month ahead counts every plan',
        'A subscription with no end date was contributing zero to the calendar\'s forward total, because the walk over its dates gave up at the missing end. Every subscription now counts, and the three lines under the total say which way the money goes - money he owes reads "You owe people".',
        kind: ChangeKind.fix,
        titleAr: 'الشهر الجاي بيحسب كل حاجة',
        detailAr:
            'الاشتراك اللي مش ليه تاريخ نهاية كان بيتحسب صفر في كارت التقويم، فكل اشتراكاتك كانت غايبة عن الرقم اللي الكارت معمول عشانه. دلوقتي بيتحسب، والتلات سطور تحته بقوا يقولوا الفلوس رايحة فين: «إنت عليك لناس» بدل «مستحقات متوقع استردادها».',
    ),
    ChangeItem(
        Icons.color_lens_outlined,
        'One rule for the colour',
        'Every page in debts and instalments now shares one reach for the haze behind it: strongest behind the hero, gone before the first screen ends, so a child page looks like the parent that opened it. The debt page\'s colour sits behind its amount instead of filling the block.',
        kind: ChangeKind.change,
        titleAr: 'قاعدة واحدة للون',
        detailAr:
            'كل صفحة في الديون والتقسيط بقى ليها نفس المدى للون اللي وراها: أقوى حاجة ورا الرقم الكبير، وبيخلص قبل آخر الشاشة الأولى، فالصفحة اللي جوه بتبقى شبه اللي فتحتها. وفي صفحة الدين اللون بقى ورا المبلغ بدل ما يملأ المستطيل.',
    ),
    ChangeItem(
        Icons.receipt_long_outlined,
        'The sheets agree with each other',
        'The pay and skip sheets built their own summary line, and they already disagreed: one printed a hardcoded "Varies", another 0.00, for the same plan. The line is built in one place now, and the amount is the figure the sheet opens with.',
        kind: ChangeKind.change,
        titleAr: 'الشيتات بتقول نفس الكلام',
        detailAr:
            'شيتات الدفع والتخطي كان كل واحد بيبني سطر الملخص بنفسه، وكانوا أصلًا مختلفين: واحد بيكتب Varies بالإنجليزي والتاني بيكتب ٠.٠٠ لنفس الخطة. السطر بقى بيتكتب في مكان واحد، والمبلغ بقى هو العنوان اللي الشيت بيفتح بيه.',
    ),
  ]),
  ReleaseNotes('1.22.0.3.127', 'Nothing by Hand', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.credit_card_outlined,
        'A card says what it is',
        'A debit or prepaid card printed its stored token as its kind, so an Arabic card read DEBIT in Latin letters while the app already had the word for it. Both kinds are named now, and a test draws a debit card in Arabic to keep it that way.',
        kind: ChangeKind.fix,
        titleAr: 'الكارت بقى يقول هو إيه',
        detailAr:
            'كارت الخصم المباشر والمسبق الدفع كانوا بيطبعوا الكود المخزّن بتاعهم بدل اسمهم، فكارت عربي كان مكتوب عليه DEBIT بحروف إنجليزي والكلمة العربي موجودة أصلًا في التطبيق. الاتنين بقوا باسمهم، وفيه اختبار بيرسم كارت خصم بالعربي عشان يفضل كده.',
    ),
    ChangeItem(
        Icons.event_outlined,
        'Dates load where the app starts',
        'The app relied on the screen it was drawing to supply its date symbols. Anything that formats a date away from a screen - the background worker, a notification, an export - had none, and Arabic failed there. The symbols are loaded once at startup, and again inside the background worker.',
        kind: ChangeKind.change,
        titleAr: 'التواريخ بتتحمّل من أول ما التطبيق يفتح',
        detailAr:
            'التطبيق كان معتمد على الشاشة اللي بيرسمها عشان تجيبله أسماء الشهور. أي حاجة بتكتب تاريخ برّه الشاشة - الشغل في الخلفية، الإشعار، التصدير - مكانش عندها حاجة، والعربي كان بيقع هناك. دلوقتي البيانات بتتحمّل مرة واحدة أول ما التطبيق يفتح، وكمان جوّه الشغل اللي في الخلفية.',
    ),
    ChangeItem(
        Icons.payments_outlined,
        'A sheet cannot print money its own way',
        'Both picker sheets now require the app\'s money formatter. Before, a caller that forgot to pass one silently got a plain two-decimal number - the one way a figure could still reach an Arabic screen in Western digits.',
        kind: ChangeKind.change,
        titleAr: 'الشيت مش هيقدر يكتب المبلغ بطريقته',
        detailAr:
            'شيتات الاختيار بقوا لازم ياخدوا نفس تنسيق المبالغ بتاع التطبيق. قبل كده أي حد بينادي الشيت وينسى يمرّره كان بياخد رقم عادي بعلامتين عشري، وده كان آخر طريق يخلّي مبلغ يظهر بأرقام إنجليزي في شاشة عربي.',
    ),
  ]),
  ReleaseNotes('1.22.0.2.126', 'One Set', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.numbers_rounded,
        'A count in the same numerals as the money',
        'Nineteen places wrote a number straight into a sentence, so on an Arabic screen a count sat in Western digits beside Arabic-Indic figures: the ledger\'s selected count, a card\'s due-in-days line, the backup count, lended, wrapped, the instalments header, a loan\'s paid payments, the export and changelog counts, the import review, the bill\'s people count and the recurring labels. They all go through the app\'s numeral handling now.',
        kind: ChangeKind.fix,
        titleAr: 'العدد بقى بنفس أرقام الفلوس',
        detailAr:
            'تسعتاشر مكان كانوا بيكتبوا الرقم على طول جوه الجملة، ففي شاشة عربي كان العدد بأرقام إنجليزي جنب مبالغ بأرقام عربي: عدد المحدد في السجل، وسطر الاستحقاق على الكارت، وعدد النسخ الاحتياطي، واللي سلفت، وملخص السنة، وهيدر التقسيط، ودفعات القرض، وعدد التصدير والسجل، وشاشة الاستيراد، وعدد الأشخاص في الفاتورة، ولافتات المتكررة. كلهم بقوا بيمروا على نفس معالجة الأرقام.',
    ),
    ChangeItem(
        Icons.credit_card_outlined,
        'The Cards tab uses the height it has',
        'The tab reserved the floating button\'s lane outside its list instead of inside it, which shortened the list by the button\'s height and left a dead band at the foot of the tab that nothing could paint into. The lane is reserved inside the list now, as the Accounts tab already did.',
        kind: ChangeKind.fix,
        titleAr: 'تاب البطاقات بقى بياخد الارتفاع اللي عنده',
        detailAr:
            'التاب كان بيحجز طريق الزر العايم برّه القائمة مش جوّاها، فالقائمة كانت بتقصر بقدر ارتفاع الزر، ويفضل شريط ميّت في آخر التاب مفيش حاجة بترسم فيه. دلوقتي الحجز جوه القائمة، زي ما تاب الحسابات بيعمل من الأول.',
    ),
  ]),
  ReleaseNotes('1.22.0.1.125', 'One Figure', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.calculate_outlined,
        'Every figure, drawn one way',
        'The whole amount at its own size, the fraction beside it smaller and dimmer, the currency with it - on every screen. Eighty figures that still drew a plain string now draw like the rest: the ledger, budgets, loans, lended, goals, the wishlist, certificates, net worth, insights, the cards, the sheets that ask for money and the total on More.',
        kind: ChangeKind.fix,
        titleAr: 'كل رقم بقى مرسوم بنفس الطريقة',
        detailAr:
            'الرقم كله بحجمه، والكسر جنبه أصغر وأبّهت، والعملة معاهم - في كل شاشة. تمانين رقم كانوا لسه بيتكتبوا نص عادي بقوا زي الباقي: السجل، الميزانيات، السلف، اللي سلفت، الأهداف، الليستة، الشهادات، صافي الثروة، التحليلات، الكروت، شيتات المبالغ، والإجمالي في «المزيد».',
    ),
    ChangeItem(
        Icons.event_available_outlined,
        'Arabic dates are spelled in Arabic',
        'A certificate start or maturity reads 1 مارس 2026, the day in front of the month, instead of a Latin month carried to the end of the line.',
        kind: ChangeKind.fix,
        titleAr: 'التواريخ في العربي بقت بالعربي',
        detailAr:
            'بداية الشهادة أو استحقاقها بقت 1 مارس 2026، اليوم قبل الشهر، بدل شهر لاتيني بيتقفّل على آخر السطر.',
    ),
    ChangeItem(
        Icons.credit_card_outlined,
        'The Cards tab adds up, and says so',
        'Room is the limit less what the card carries, a card over its limit reads zero rather than a negative, a card with no limit says what it carries, and the two figures at the top are the sum of the cards below. A test pins it in both languages.',
        kind: ChangeKind.fix,
        titleAr: 'تاب البطاقات بيجمع صح',
        detailAr:
            'المتاح هو الحد ناقص اللي على الكارت، والكارت اللي عدّى حده بيقرا صفر مش سالب، والكارت اللي ملهوش حد بيقول اللي عليه، والرقمين اللي فوق هما مجموع الكروت اللي تحت. وفيه تست بيمسك ده في اللغتين.',
    ),
  ]),
  ReleaseNotes('1.22.0.0.124', 'Whole Ledger', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.file_upload_outlined,
        'The books you already keep come across',
        'Backup gains an import for a Cashew export: pick the CSV, and the app reads it into a draft - accounts, categories, amounts, dates and notes - without writing anything yet.',
        kind: ChangeKind.feature,
        titleAr: 'حساباتك القديمة تيجي معاك',
        detailAr:
            'النسخ الاحتياطي بقى فيه استيراد من تصدير كاشيو: تختار ملف الـCSV، والتطبيق يقراه في مسودة - حسابات وتصنيفات ومبالغ وتواريخ وملاحظات - من غير ما يكتب حاجة لسه.',
    ),
    ChangeItem(
        Icons.fact_check_outlined,
        'Nothing is saved until every line has a category',
        'The review screen puts every line in front of you: what matched, what needs your call, and what is left out. The Import button stays closed while a single line has no category, so a guess never becomes a row in your ledger.',
        kind: ChangeKind.feature,
        titleAr: 'مفيش حاجة بتتحفظ قبل ما كل سطر ياخد تصنيف',
        detailAr:
            'شاشة المراجعة بتحط كل سطر قدامك: اللي اتطابق، واللي محتاج قرارك، واللي استبعدته. وزر الاستيراد بيفضل مقفول طول ما فيه سطر واحد من غير تصنيف، فتخمين مابيتحولش لصف في حساباتك.',
    ),
    ChangeItem(
        Icons.school_outlined,
        'What you filed before teaches it',
        'A line whose words you have used before goes to the category you filed it under last time, so the matcher gets more of them right the longer you have been using the app.',
        kind: ChangeKind.feature,
        titleAr: 'اللي صنّفته قبل كده بيعلّمها',
        detailAr:
            'السطر اللي كلماته استخدمتها قبل كده بيروح للتصنيف اللي حطيته فيه آخر مرة، فكل ما تستخدم التطبيق أكتر المطابقة تبقى أدق.',
    ),
    ChangeItem(
        Icons.circle,
        'A dot beside the version says where it stands',
        'On Home and beside the version in Settings: green when this build is the newest, amber one build behind, red two or more, compared by build number. Tap it and it asks the release feed at once.',
        kind: ChangeKind.feature,
        titleAr: 'نقطة جنب النسخة بتقول هي فين',
        detailAr:
            'في الرئيسية وجنب رقم النسخة في الإعدادات: أخضر لما تكون أحدث نسخة، وعَنبري لما تكون ناقصة بناء واحد، وأحمر لما تكون ناقصة اتنين أو أكتر، والمقارنة برقم البناء. ودوس عليها تسأل النسخ على طول.',
    ),
    ChangeItem(
        Icons.published_with_changes_rounded,
        'A balance correction is its own kind of row',
        'Change an account balance by hand and the app posts a correction: a withdrawal or a deposit, never income and never an expense. It moves that account and nothing else, stays out of spending, budgets and Analysis, and deleting it puts the balance back.',
        kind: ChangeKind.feature,
        titleAr: 'تصحيح الرصيد بقى نوع لوحده',
        detailAr:
            'لو غيّرت رصيد حساب بإيدك، التطبيق بيسجّل تصحيح: سحب أو إيداع، مش دخل ومش مصروف. بيحرّك الحساب ده وبس، وبيفضل بره المصروفات والميزانيات والتحليل، ولو مسحته بيرجّع الرصيد.',
    ),
    ChangeItem(
        Icons.account_balance_wallet_outlined,
        'An account it has never seen is offered as a new one',
        'Accounts in the file that this app does not have are listed as new, ones it already has are marked as here, and lines in another currency are counted for you with a note that they convert at today\'s rate.',
        kind: ChangeKind.change,
        titleAr: 'الحساب اللي مش موجود بيتعرض كحساب جديد',
        detailAr:
            'الحسابات اللي في الملف ومش عندك بتتعرض كحسابات جديدة، والموجودة بتتعلم إنها موجودة، والسطور بعملة تانية بتتعدّ لك مع ملاحظة إنها بتتحول بسعر النهاردة.',
    ),
  ]),
  ReleaseNotes('1.21.3.0.122', 'The Dot Tells', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.circle,
        'A dot beside the version',
        'It sits on Home under the date, and beside the version number in Settings. A dot and one word: where this build stands against the newest one the app has seen, without opening anything.',
        kind: ChangeKind.feature,
        titleAr: 'نقطة جنب النسخة',
        detailAr:
            'قاعدة في الرئيسية تحت التاريخ، وجنب رقم النسخة في الإعدادات. نقطة وكلمة واحدة: النسخة اللي انت عليها واقفة فين بالنسبة لأحدث نسخة شافها التطبيق، من غير ما تفتح حاجة.',
    ),
    ChangeItem(
        Icons.palette_outlined,
        'Green, amber, red',
        'Green and "Latest version" when this is the newest build, amber and "Update available" one build behind, red and "Outdated" two or more behind. The two versions are compared by their last number, the build number, so the answer does not depend on a list that never holds the build that is running.',
        kind: ChangeKind.change,
        titleAr: 'أخضر، عَنبري، أحمر',
        detailAr:
            'أخضر و«آخر نسخة» لو دي أحدث نسخة، وعَنبري و«فيه تحديث» لو ناقصة بناء واحد، وأحمر و«قديمة» لو ناقصة اتنين أو أكتر. المقارنة بين النسختين بآخر رقم فيهم، رقم البناء، فالإجابة مش معتمدة على قائمة عمرها ما هتحتوي النسخة اللي شغالة.',
    ),
    ChangeItem(
        Icons.refresh_rounded,
        'Tap it to check now',
        'A tap on the dot asks the release feed at once, past the six-hour window, and opens the update card when there is something newer. Before this, the only check was the automatic one, and there was no way to ask.',
        kind: ChangeKind.feature,
        titleAr: 'دوس عليها تشيّك حالاً',
        detailAr:
            'دوسة على النقطة بتسأل النسخ على طول، من غير ما تستنى الست ساعات، وبتفتح كارت التحديث لو فيه أحدث. قبل كده كان فيه الشيك التلقائي بس، ومكانش فيه طريقة تسأل بيها.',
    ),
    ChangeItem(
        Icons.timer_off_outlined,
        'A failed check buys no silence',
        'The six hours used to start when the app asked, so a check that failed still bought six hours of quiet. Now the window starts only when the feed answered: a failed check leaves the next one free to run at once.',
        kind: ChangeKind.fix,
        titleAr: 'الشيك اللي بيفشل مابقاش يسكّت التطبيق',
        detailAr:
            'الست ساعات كانت بتبدأ وقت ما التطبيق يسأل، فالشيك اللي يفشل كان برضه بيشتري ست ساعات سكوت. دلوقتي النافذة بتبدأ لما الرد ييجي: الشيك اللي فشل بيسيب اللي بعده يجري على طول.',
    ),
  ]),
  ReleaseNotes('1.21.2.0.121', 'Half Past', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.receipt_rounded,
        'The fee sits under the amount, in the row too',
        'A transaction row carries its fee chip directly beneath the amount now, aligned with it, instead of under the description. It is the same quiet tab in the fee colour, and because it lives in the shared row it reads the same on every screen that shows a transaction.',
        kind: ChangeKind.change,
        titleAr: 'العمولة بقت تحت المبلغ، في الصف كمان',
        detailAr:
            'صف الحركة بقى شايل شريط العمولة تحت المبلغ على طول، متحاذي معاه، بدل ما يكون تحت الوصف. وهو نفس الشريط الهادي بلون العمولة، وبما إنه في الصف المشترك فبيتقرأ بنفس الشكل في كل شاشة بتعرض حركة.',
    ),
    ChangeItem(
        Icons.palette_outlined,
        'The dial is one colour',
        'The hand ends in a plain line with only the small pivot dot at the centre, the active number no longer carries a dark square inside its accent block, and the number, the ring and the hand are one accent rather than three shades of it.',
        kind: ChangeKind.fix,
        titleAr: 'الساعة بقت لون واحد',
        detailAr:
            'العقرب بقى خط عادي، ومفيش غير نقطة المركز الصغيرة. والرقم النشط مابقاش جواه مربع غامق في البلوك الملوّن، والرقم والحلقة والعقرب بقوا لون واحد بدل تلات درجات منه.',
    ),
    ChangeItem(
        Icons.schedule_rounded,
        'The time has a period',
        'An AM/PM control sits beside the time: AM and PM in English, صباحاً and مساءً in Arabic. The sheet shows twelve hours and stores the twenty-four hour value, so three in the afternoon is stored as fifteen and the ring and the hand follow the period he picks.',
        kind: ChangeKind.feature,
        titleAr: 'الوقت بقى ليه فترة',
        detailAr:
            'بقى فيه زر صباحاً/مساءً جنب الوقت. الورقة بتعرض ١٢ ساعة وبتخزن قيمة الـ٢٤، فالساعة ٣ بعد الضهر بتتخزن ١٥، والحلقة والعقرب بيمشوا مع الفترة اللي يختارها.',
    ),
    ChangeItem(
        Icons.swap_horiz_rounded,
        'The transfer form is four things',
        'The description row and the "Transfer fee (optional)" row are gone. The fee has its place on the amount card, and the form is the amount with its fee and date, then From, then To - with the swap control where it was.',
        kind: ChangeKind.change,
        titleAr: 'فورم التحويل بقى أربع حاجات',
        detailAr:
            'سطر الوصف وسطر عمولة التحويل اتشالوا. العمولة ليها مكانها على كارت المبلغ، والفورم بقى المبلغ مع عمولته وتاريخه، وبعده من، وبعده إلى - وزر التبديل زي ما هو.',
    ),
  ]),
  ReleaseNotes('1.21.1.0.120', 'Every Line Holds', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.receipt_long_rounded,
        'A bill with someone else on it can be deleted',
        'A bill that had another person\'s share on it refused to delete, every time. The share lines go with the bill now, and the undo bar and the Trash screen bring them back with it, receivable and all.',
        kind: ChangeKind.fix,
        titleAr: 'الفاتورة اللي عليها نصيب حد تاني بقت تتمسح',
        detailAr:
            'الفاتورة اللي كان عليها نصيب شخص تاني كانت بترفض تتمسح، كل مرة. دلوقتي سطور الأنصبة بتمشي مع الفاتورة، وشريط التراجع وسلة المهملات بيرجعوها معاها، ومعاها المستحق.',
    ),
    ChangeItem(
        Icons.drive_file_move_rounded,
        'A category with entries is moved, not deleted',
        'Deleting a subcategory now asks where its entries should go, exactly as a parent category does. Before, it deleted the subcategory and left its entries naming something that was gone: the colour left the row, the spending fell out of the budget above it, and the Analysis screen quietly moved it to Other.',
        kind: ChangeKind.fix,
        titleAr: 'الفئة اللي فيها قيود بتتنقل مش بتتمسح',
        detailAr:
            'لما تمسح فئة فرعية، التطبيق بقى يسأل القيود تروح فين، زي ما بيعمل مع الفئة الأب. قبل كده كان بيمسحها ويسيب القيود بتشاور على حاجة مش موجودة: اللون يختفي من السطر، والصرف يقع من الميزانية اللي فوقه، وشاشة التحليل تنقله على Other بهدوء.',
    ),
    ChangeItem(
        Icons.person_off_rounded,
        'Deleting a person leaves the bill standing',
        'A bill that named someone keeps its line and the name, and drops the link to a person who is no longer there, instead of pointing at nothing.',
        kind: ChangeKind.fix,
        titleAr: 'مسح الشخص بيسيب الفاتورة مكانها',
        detailAr:
            'الفاتورة اللي كانت باسم حد بيفضل سطرها والاسم زي ما هو، وبيتشال بس الرابط لشخص مش موجود، بدل ما تفضل معلقة على ولا حاجة.',
    ),
    ChangeItem(
        Icons.account_tree_rounded,
        'Deletes go children first',
        'A circle, a recurring plan and a lend record now remove what belongs to them before they go, and deleting an account takes the share lines of its bills with it. Nothing is left pointing at something that is gone.',
        kind: ChangeKind.fix,
        titleAr: 'المسح بيمشي من الأصغر للأكبر',
        detailAr:
            'الجمعية والخطة المتكررة وسجل القرص بقوا يشيلوا اللي بيتعلق بيهم قبل ما يمشوا، ومسح حساب بياخد معاه سطور أنصبة فواتيره. مفيش حاجة بتفضل بتشاور على حاجة مش موجودة.',
    ),
    ChangeItem(
        Icons.fact_check_rounded,
        'The Data integrity tile counts every link',
        'Four links it used to skip are counted now, so the number it shows is the whole number. The count is read once when the app starts, so the tile carries it without being opened, and it stays quiet while it is zero.',
        kind: ChangeKind.change,
        titleAr: 'خانة سلامة البيانات بتحسب كل رابط',
        detailAr:
            'أربع روابط كانت بتتخطى بقت بتتحسب، فالرقم اللي بتعرضه هو الرقم كله. والعدد بيتقرأ مرة واحدة لما التطبيق يفتح، فالخانة شايلاه من غير ما تفتحها، وبتسكت وهو صفر.',
    ),
  ]),
  ReleaseNotes('1.21.0.0.119', 'One Line', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.account_tree_rounded,
        'The account picker is one line per account',
        'The picker on the entry screen lists the accounts themselves, one line each: the name and an icon for what the account is - bank, cash, wallet or card - drawn in that account\'s own colour instead of the dot. Instalments no longer open underneath the selected row, so the list stays the length of the accounts. The transfer screen keeps the cards it had.',
        kind: ChangeKind.change,
        titleAr: 'اختيار الحساب بقى سطر لكل حساب',
        detailAr:
            'ورقة اختيار الحساب في شاشة القيد بقت تعرض الحسابات نفسها، سطر لكل واحد: الاسم وأيقونة بتقول نوع الحساب - بنك أو كاش أو محفظة أو كارت - بلون الحساب نفسه بدل النقطة. والأقساط مابقيتش تفتح تحت السطر المختار، فالقائمة بقت بطول الحسابات. وشاشة التحويل زي ما هي بالكروت.',
    ),
    ChangeItem(
        Icons.receipt_long_rounded,
        'The fee sits on the amount card, and opens its own sheet',
        'The fee chip moved inside the amount card, under the number: it reads the fee when one is set and a quiet add when it is not. Tapping it opens a sheet with the amount, which account pays it, and whether that is the same account or another one, so nothing about the fee is typed on the screen. The Extra fee tile left the tile row, which now carries Bill split alone.',
        kind: ChangeKind.change,
        titleAr: 'العمولة بقت على كارت المبلغ، وبتفتح ورقتها',
        detailAr:
            'شريط العمولة دخل جوه كارت المبلغ، تحت الرقم: بيقرأ العمولة لما تكون متحددة، وبيبقى إضافة هادية لما مفيش. ولما تدوس عليه بتفتح ورقة فيها المبلغ، ومين بيدفعها، وهل نفس الحساب ولا حساب تاني، فمفيش حاجة عن العمولة بتتكتب على الشاشة. وخانة العمولة الإضافية خرجت من صف الخانات، اللي بقى فيه تقسيم الفاتورة بس.',
    ),
    ChangeItem(
        Icons.keyboard_rounded,
        'Every half-sheet lifts with the keyboard',
        'All the half-sheets now rise through one place, showGlassSheet, so a sheet with a field in it clears the keyboard instead of hiding under it. The date sheet\'s own inset is gone with the rest.',
        kind: ChangeKind.change,
        titleAr: 'كل ورقة نصّية بقت تطلع مع الكيبورد',
        detailAr:
            'كل الأوراق النصّية بقت تطلع من مكان واحد، showGlassSheet، فالورقة اللي فيها خانة كتابة بتبعد عن الكيبورد بدل ما تستخبى تحته. والمسافة اللي كانت ورقة التاريخ بتحسبها لوحدها اتشالت مع الباقي.',
    ),
    ChangeItem(
        Icons.space_bar_rounded,
        'A quiet keyboard toggle beside Save',
        'The keyboard can be put away and brought back from a control at the bottom left, in the same row as Save and outside it. It stays where it is while the keypad moves, so the button does not jump out from under his thumb.',
        kind: ChangeKind.change,
        titleAr: 'زر هادي للكيبورد جنب الحفظ',
        detailAr:
            'تقدر تنزّل الكيبورد وترجّعه من زر في الشمال تحت، في نفس صف الحفظ وبرّه. وبيفضل مكانه والكيبورد بيتحرك، فالزر مش بينط من تحت إيده.',
    ),
    ChangeItem(
        Icons.badge_rounded,
        'A card no longer reads as a second copy of its bank',
        'A card that sits under an account is named after the account it draws on, its kind and its last four digits - `CIB Debit Card ***2812` - with three literal asterisks. Any other child account keeps its own label under its parent\'s name. This is what the two rows both reading NBE were: a card carrying its bank\'s name, not a duplicate. The accounts tree and the picker both use the rule.',
        kind: ChangeKind.fix,
        titleAr: 'الكارت مابقاش يتقرأ كنسخة تانية من البنك',
        detailAr:
            'الكارت اللي تحت حساب بقى اسمه من الحساب اللي بيسحب منه، ونوعه، وآخر أربع أرقام - `CIB Debit Card ***2812` - بتلات نجوم حرفية. وأي حساب فرعي مش كارت بيفضل بعلامته هو تحت اسم أبوه. وده اللي كان السطرين اللي مكتوب عليهم NBE: كارت شايل اسم بنكه، مش نسخة مكررة. وشجرة الحسابات وورقة الاختيار بيستخدموا القاعدة دي.',
    ),
  ]),
  ReleaseNotes('1.20.0.0.118', 'What\'s Left', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.savings_rounded,
        'Safe to spend leaves out what is already due',
        'What is safe to spend is what is left after the bills already due, not after all of them, so the figure reads as money he can spend. Reserved cash stays out of the forecast as well.',
        kind: ChangeKind.feature,
        titleAr: 'الآمن للصرف بعد اللي مستحق',
        detailAr:
            'الآمن للصرف بقى اللي فاضل بعد الفواتير المستحقة فعلاً، مش بعد كل حاجة، فالرقم اللي بيقراه هو اللي يقدر يصرفه. والكاش المحجوز برضه بره التوقع.',
    ),
    ChangeItem(
        Icons.account_balance_wallet_rounded,
        'A budget is charged only its own bills',
        'A category budget used to take the hit for bills that belonged to other categories. Each budget is charged its own bills only, so one category\'s commitments no longer eat another category\'s limit.',
        kind: ChangeKind.fix,
        titleAr: 'الميزانية بتتحمّل فواتيرها هي بس',
        detailAr:
            'ميزانية الفئة كانت بتتحمّل فواتير فئات تانية. دلوقتي كل ميزانية بتتحمّل فواتيرها هي بس.',
    ),
    ChangeItem(
        Icons.groups_rounded,
        'The circle sits beside net worth, and a goal with no plan says so',
        'A gam3ya circle is money that comes round again, not money he owns outright, so it shows beside net worth instead of being folded into the total. A goal with no plan behind it says it has no plan instead of drawing an empty figure.',
        kind: ChangeKind.change,
        titleAr: 'الجمعية جنب صافي الثروة، والهدف اللي ملوش خطة بيقولها',
        detailAr:
            'الجمعية فلوس بترجع تاني، مش فلوس ملكه خلاص، فبقت تظهر جنب صافي الثروة بدل ما تتطوى جوه الإجمالي. والهدف اللي ملوش خطة بقى يقول إنه ملوش خطة بدل ما يعرض رقم فاضي.',
    ),
    ChangeItem(
        Icons.event_note_rounded,
        'The date and time sheet is two steps',
        'The sheet opens on the date with Next at its foot, then a time step with the time typed above and the analog dial under it, Done at the foot, and no spinners anywhere. The two are bound, so moving either one moves the other.',
        kind: ChangeKind.change,
        titleAr: 'ورقة التاريخ والوقت بقت خطوتين',
        detailAr:
            'الورقة بتفتح على التاريخ وفي آخرها زر التالي، وبعدها خطوة الوقت: الرقم اللي كتبته فوق والساعة بعقاربين تحته، وفي آخرها تم، ومفيش عجل تدوّره. والاتنين مربوطين ببعض، فأي واحد فيهم بيحرك التاني.',
    ),
    ChangeItem(
        Icons.link_off_rounded,
        'A deleted entry takes its links with it',
        'Deleting an entry clears the links it held. Deleting a category moves its rows instead of leaving them pointing at nothing, and deleting an account clears what pointed at it.',
        kind: ChangeKind.feature,
        titleAr: 'القيد اللي بيتمسح بياخد روابطه معاه',
        detailAr:
            'لما تمسح قيد، روابطه بتتمسح معاه. ولما تمسح فئة، القيود اللي فيها بتتنقل مش بتفضل معلقة. ومسح حساب بينضف كل حاجة كانت بتشاور عليه.',
    ),
    ChangeItem(
        Icons.fact_check_rounded,
        'A data integrity tile on Backup',
        'The Backup screen carries a tile that runs the orphan census and shows the counts: how many links point at something that is gone, and how many rows are attached to nothing.',
        kind: ChangeKind.feature,
        titleAr: 'خانة سلامة البيانات في النسخ الاحتياطي',
        detailAr:
            'شاشة النسخ الاحتياطي بقى فيها خانة بتشغّل جرد الروابط المعلقة وبتوريك الأعداد: كام رابط شايل حاجة مش موجودة، وكام صف مش مربوط بحاجة.',
    ),
    ChangeItem(
        Icons.lock_outline_rounded,
        'A system category refuses to be deleted, and says why',
        'Trying to delete one of the system categories is refused with a one-line reason, instead of the category disappearing and coming back.',
        kind: ChangeKind.fix,
        titleAr: 'فئة النظام بترفض تتمسح وبتقول السبب',
        detailAr:
            'لو حاولت تمسح فئة من فئات النظام، التطبيق بيرفض بسطر واحد بيقول السبب، بدل ما يمسحها وترجع تظهر تاني.',
    ),
    ChangeItem(
        Icons.straighten_rounded,
        'The amount is one size, and the fraction only on headline figures',
        'The budget card, the ledger row, an account\'s balance, the loan figures, goals and lended all draw through the same amount widget. The small dimmed fraction belongs on the headline figure of a screen or a card, not inside transaction rows and small items, so that is where it stays now. A pill that does not fit shrinks instead of ending in an ellipsis.',
        kind: ChangeKind.improved,
        titleAr: 'المبلغ بحجم واحد، والكسر على الأرقام الكبيرة بس',
        detailAr:
            'كارت الميزانية وصف الدفتر ورصيد الحساب وأرقام القرض والأهداف والمُقرَض كلهم بقوا بيرسموا بنفس ودجت المبلغ. والكسر الصغير الخفيف مكانه رقم الشاشة أو الكارت الكبير، مش جوه صفوف الحركات والحاجات الصغيرة، فبقى هناك بس. والشريط اللي مش بيدخل بيصغّر بدل ما يخلص بنقط.',
    ),
    ChangeItem(
        Icons.list_alt_rounded,
        'The account list sits in the ledger card',
        'On an account\'s own screen the list of its entries sits in the same card the ledger uses, so the two screens read as one shape.',
        kind: ChangeKind.change,
        titleAr: 'قائمة الحساب جوه كارت الدفتر',
        detailAr:
            'في شاشة الحساب، قائمة حركاته بقت جوه نفس الكارت اللي الدفتر بيستخدمه، فالشاشتين بقوا شكل واحد.',
    ),
    ChangeItem(
        Icons.credit_card_rounded,
        'The card money reads right',
        'The card shows what is owed as the posted balance with the commitment written beside it, and it stops saying all caught up while instalment plans are still running. The commitment lines run full width, the card count pluralises, and the card kinds are named in Arabic: debit is خصم مباشر and pay later is دفع آجل.',
        kind: ChangeKind.fix,
        titleAr: 'فلوس الكارت بقت تتقرأ صح',
        detailAr:
            'الكارت بقى بيوري المستحق كرصيد مرحّل والالتزام مكتوب جنبه، وبطّل يقول كله متظبط وفيه أقساط لسه ماشية. سطور الالتزام بقت بعرض الكارت، وعدد الكروت بيتجمع صح، وأنواع الكارت اتسمّت بالعربي: خصم مباشر ودفع آجل.',
    ),
    ChangeItem(
        Icons.system_update_rounded,
        'The update check reads the version from the file name',
        'The update check used to compare the release tag as a version, and the tag never carried one. It now reads the version out of the file name Qirsh-v<version>.apk, and stays quiet when there is no file named that way instead of showing an error.',
        kind: ChangeKind.fix,
        titleAr: 'فحص التحديث بيقرأ النسخة من اسم الملف',
        detailAr:
            'فحص التحديث كان بيقارن التاج كنسخة، والتاج عمره ما شال رقم. دلوقتي بقى يقرأ الرقم من اسم الملف Qirsh-v<version>.apk، ويسكت لو مفيش ملف بالشكل ده بدل ما يعرض خطأ.',
    ),
    ChangeItem(
        Icons.space_bar_rounded,
        'Every header screen clears the status bar',
        'Screens with the Ember header leave room for the status bar, so nothing is drawn under the clock and the battery.',
        kind: ChangeKind.fix,
        titleAr: 'كل شاشة بهيدر بقت تسيب شريط الحالة',
        detailAr:
            'الشاشات اللي فيها هيدر Ember بقت تسيب مساحة لشريط الحالة، فمفيش حاجة بتترسم تحت الساعة والبطارية.',
    ),
  ]),
  ReleaseNotes('1.19.16.0.117', 'Own Name', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.badge_rounded,
        'Qirsh is its own app now',
        'The app installs under its own package name, so it arrives as a separate app beside the one you have rather than as an update of it. Export a file from the old one, import it into the new one, and then uninstall the old one - the data moves with the file, nothing is left behind.',
        kind: ChangeKind.change,
        titleAr: 'قيرش بقى تطبيق باسمه',
        detailAr:
            'التطبيق بقى بيتثبت باسم حزمة خاص بيه، فهيوصل كتطبيق منفصل جنب اللي عندك مش تحديث ليه. صدّر ملف من القديم، واستورده في الجديد، وبعد كده اشيل القديم - البيانات بتنتقل مع الملف، ومفيش حاجة بتفضل ورا.',
    ),
    ChangeItem(
        Icons.verified_user_rounded,
        'The update check refuses a build for another app',
        'Before handing a downloaded build to Android, the app now reads its package name and stops when it belongs to a different app, and says so plainly instead of installing a second copy beside this one. That is the case the old build cannot know about, and the new one will not be caught by.',
        kind: ChangeKind.fix,
        titleAr: 'فحص التحديث بيرفض نسخة لتطبيق تاني',
        detailAr:
            'قبل ما التطبيق يسلّم النسخة اللي نزّلها لأندرويد، بقى يقرأ اسمها ويقف لو كانت لتطبيق تاني، ويقولها بصراحة بدل ما يحط نسخة تانية جنب دي. دي الحالة اللي النسخة القديمة مش عارفة عنها حاجة، والجديدة مش هتقع فيها.',
    ),
  ]),
  ReleaseNotes('1.19.15.0.116', 'Small Print', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.percent_rounded,
        'The small fraction, in more places',
        'The Arabic figure keeps its fraction at the full size and only dims it, so two zeros read as two zeros instead of looking like an ellipsis. The ledger rows, an account balance and its movement rows, the loan card\'s figures and the budget card\'s three figures now draw through the same widget, so the fraction is treated the same way on all of them. A tinted pill shrinks its label to fit rather than cutting it, so the Arabic due date reads in full. This is not the whole sweep: the accounts list and the home overview still draw plain figures, and lended, calendar, goals, wishlist, debt detail and analysis totals are untouched.',
        kind: ChangeKind.improved,
        titleAr: 'الكسر الصغير في أماكن أكتر',
        detailAr:
            'الرقم العربي بقى بيسيب الكسر بحجم الرقم وبيخففه بس، فالصفرين بيتقروا صفرين مش شرطتين. صفوف الدفتر، ورصيد الحساب وصفوف حركته، وأرقام كارت القرض، وتلات أرقام كارت الميزانية، كلهم بقوا بيرسموا بنفس الودجت، فالكسر بيتعامل بنفس الطريقة في كلهم. والشريط الملوّن بقى يصغّر كلامه عشان يدخل بدل ما يتقطع، فتاريخ الاستحقاق بالعربي بيتقرأ كامل. ده مش المسح كله: قائمة الحسابات ونظرة الرئيسية لسه بيرسموا أرقام عادية، والمُقرَض والتقويم والأهداف وقائمة الأمنيات وتفاصيل الدين وإجماليات التحليل زي ما هم.',
    ),
  ]),
  ReleaseNotes('1.19.14.1.115', 'One Sheet', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.layers_rounded,
        'The category picker opens inside its own sheet',
        'Tapping a category no longer opens a second sheet over the first. The sheet stays where it is and swaps what it shows: the name of the category you tapped sits in the title, its subcategories take the place of the categories, a back line returns you to the full list, and each row shows what that category already takes up in the entry. Single and Multiple, both languages.',
        kind: ChangeKind.fix,
        titleAr: 'اختيار الفئة بقى جوه نفس الشيت',
        detailAr:
            'لما تدوس على فئة مابقاش يفتح شيت تاني فوق الأول. الشيت بيفضل مكانه وبيبدّل اللي بيعرضه: اسم الفئة اللي دوس عليها بيقعد في العنوان، والفئات الفرعية بتاخد مكان الفئات، وسطر رجوع بيرجعك للقائمة كلها، وكل سطر بيبين نصيبه في القيد. فردي ومتعدد، وفي اللغتين.',
    ),
  ]),
  ReleaseNotes('1.19.14.0.114', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.touch_app_rounded,
        'The date and time sheet drags',
        'The sheet that picks a date and a time is one card, and it drags. At rest the time is digital: the arrows are still there, and you can also tap the hour or the minute and type it. Drag the header up and the time grows into an analog dial with two hands you can drag, while the value above them keeps up. Drag down once and it is back to the digital row; drag down again and the sheet closes. The dial carries its quarters as numbers the way the rest of the app writes them, 12 3 6 9 in English and the Arabic-Indic ones in Arabic, and in Arabic the calendar starts its week on Saturday and every day sits under its own weekday.',
        kind: ChangeKind.feature,
        titleAr: 'ورقة التاريخ والوقت بتتسحب',
        detailAr:
            'الورقة اللي بتختار منها التاريخ والوقت بقت كارت واحد بيتسحب. وهي مرتاحة الوقت رقمي: الأسهم زي ما هي، وتقدر كمان تدوس على الساعة أو الدقيقة وتكتبها. اسحب الهيدر لفوق فالوقت يكبر ويبقى ساعة بعقاربين تقدر تحركهم بإيدك، والقيمة اللي فوقهم بتفضل ماشية معاهم. اسحب لتحت مرة يرجع رقمي، واسحب تاني فالورقة تتقفل. والساعة بتحط أرباعها أرقام بنفس طريقة باقي التطبيق: ١٢ ٣ ٦ ٩، وفي العربي التقويم بيبدأ أسبوعه من السبت وكل يوم تحت اسم يومه.',
    ),
    ChangeItem(
        Icons.repeat_rounded,
        'The repeat mark opens its rule',
        'On an edited entry, the repeat mark opens the rule behind it: how often, when, and when it ends, all readable there. Change any of it and save, and that rule is updated. Stop it and the rule is deleted with the entry link to it.',
        kind: ChangeKind.feature,
        titleAr: 'علامة التكرار بتفتح القاعدة',
        detailAr:
            'في القيد المتعدل، علامة التكرار بتفتح القاعدة اللي وراها: كل قد إيه، وإمتى، وبينتهي إمتى، كله يتقرأ هناك. غيّر أي حاجة منهم واحفظ، والقاعدة بتتحدث. أوقفها والقاعدة بتتمسح مع رابط القيد بيها.',
    ),
    ChangeItem(
        Icons.account_tree_rounded,
        'The account sheet is a tree',
        'The account sheet now reads in three levels: the account, the card that draws on it inside that account own panel, and under a credit or pay later card the instalment plans that bill it, sunk inside the card block with what is left to pay on each. A plan is an allocation, not an account: picking one returns the card and the plan together, and the entry keeps the plan so opening it again puts it back. Picking the card alone stays a complete answer. Nothing disappears when a link is missing: a bank whose debit card stands for it is the branch the card hangs under and is not itself pickable, a card naming no account sits flat under Cards, and a plan whose card is gone still shows, muted, under its own heading. The card form names its four kinds Debit, Credit, Prepaid and Pay later.',
        kind: ChangeKind.change,
        titleAr: 'ورقة الحساب بقت شجرة',
        detailAr:
            'ورقة الحساب بقت تتقرأ على تلات مستويات: الحساب، والكارت اللي بيسحب منه جوه بلوك الحساب نفسه، وتحت كارت الائتمان أو الدفع المؤجل الأقساط اللي بتتحسب عليه، غاطسة جوه بلوك الكارت ومكتوب على كل واحد منها اللي فاضل. والقسط توزيع مش حساب: اختياره بيرجع الكارت والقسط مع بعض، والقيد بيحفظ القسط عشان لما تفتحه تاني يرجع. واختيار الكارت لوحده إجابة كاملة. ومفيش حاجة بتختفي لما يكون فيه رابط ناقص: البنك اللي كارت الخصم بتاعه بيمثله بيبقى الفرع اللي الكارت متعلق تحته ومش اختيار لوحده، والكارت اللي مش بيسمي حساب بيقعد مسطح تحت الكروت، والقسط اللي كوكبه مش موجود بيفضل ظاهر بهدوء تحت عنوانه. وفورم الكارت بيسمي أنواعه الأربعة: خصم، ائتمان، مسبقة الدفع، دفع مؤجل.',
    ),
    ChangeItem(
        Icons.contrast_rounded,
        'The rows sit on a darker ground',
        'The panel under the transaction rows is darker, so the category chips read against it instead of blending into the same wash. The category colours themselves are unchanged.',
        kind: ChangeKind.change,
        titleAr: 'الصفوف على أرضية أغمق',
        detailAr:
            'اللوحة اللي تحت صفوف الحركات بقت أغمق، فشرائح التصنيف بقت تبان عليها بدل ما تدوب في نفس الدرجة. ألوان التصنيفات نفسها زي ما هي.',
    ),
  ]),
  ReleaseNotes('1.19.14.0.113', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.arrow_circle_up_rounded,
        'Qirsh updates itself from inside the app',
        'The app asks its own repo for the newest release when it opens, and at most once every six hours so the ask does not spend the rate limit. When there is something newer, a small mark sits in the home header. Tapping it opens a card with the version, what changed in it, and one Update button. The download runs inside the app with a visible progress bar, and when it finishes Android shows its own install confirmation - the one step an app cannot remove. The first time, Android also asks for permission to install from Qirsh, and the card says which switch to turn on instead of leaving him guessing. A download that fails or is cancelled leaves the card usable and nothing half-installed, and the file is checked against the release before it is handed over. A build made for a store that forbids self-updaters is compiled with the feature out.',
        kind: ChangeKind.feature,
        titleAr: 'قرش بيحدّث نفسه من جوه التطبيق',
        detailAr:
            'التطبيق بيسأل مستودعه عن أحدث إصدار لما يفتح، وبحد أقصى مرة كل ست ساعات عشان ما يستهلكش حد الطلبات. ولما يلاقي حاجة أحدث، بيظهر علامة صغيرة في هيدر الرئيسية. الضغط عليها بيفتح كارت فيه رقم الإصدار، واللي اتغير فيه، وزرار تحديث واحد. التنزيل بيحصل جوه التطبيق بشريط تقدم ظاهر، ولما يخلص أندرويد بيعرض تأكيد التثبيت بتاعه هو - الخطوة الوحيدة اللي التطبيق مش قادر يشيلها. وأول مرة أندرويد بيطلب كمان إذن التثبيت من قرش، والكارت بيقول أنهي مفتاح يتفتح بدل ما يسيبك تخمّن. والتنزيل اللي يفشل أو يتلغي بيسيب الكارت شغال ومفيش حاجة نص-مثبتة، والملف بيتفحص على الإصدار قبل ما يتسلم. وأي بناء لمتجر بيمنع التحديث الذاتي بيتعمل والميزة مش موجودة فيه.',
    ),
  ]),
  ReleaseNotes('1.19.13.0.112', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.credit_card_rounded,
        'The cards page answers two questions',
        'The one figure over the Cards tab is two now: what is owed across the cards that count, and what is still available on them. Under the two figures the page counts the cards it added up, and names the ones it left out instead of only saying that some were left out. Each card answers what its kind can answer: a credit card carries its limit, what is used, what is available and the day the money is due with the amount; a debit or prepaid card carries its balance alone. The front card grew so its last line sits inside it instead of being cut off at the fold.',
        kind: ChangeKind.feature,
        titleAr: 'صفحة الكروت بقت تجاوب على سؤالين',
        detailAr:
            'الرقم الواحد فوق تبويب الكروت بقى اتنين: اللي عليك في الكروت المحسوبة، واللي لسه متاح عليها. وتحت الرقمين الصفحة بتعد الكروت اللي جمعتها، وبتسمي اللي استبعدتها بدل ما تقول إن فيه كروت مستبعدة وبس. وكل كارت بيجاوب على اللي نوعه يقدر عليه: كارت الائتمان بيشيل حده، والمستخدم، والمتاح، ويوم الاستحقاق مع المبلغ؛ وكارت الخصم أو المدفوع مقدماً بيشيل رصيده لوحده. والكارت الأمامي كبر عشان آخر سطر يبقى جواه مش مقطوع عند الطية.',
    ),
  ]),
  ReleaseNotes('1.19.12.0.111', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.menu_book_outlined,
        'The changelog is a card per release',
        'The history is no longer one card per build. Every build that carried the same release name is one card, printed under the newest version in that release, holding everything its builds did. A build in the middle of a release gets no card of its own, because its work already sits inside the next one. A line that a later release wrote again stays under the release where it first landed, so nothing prints twice. The release names, the version numbers and the dates are unchanged.',
        kind: ChangeKind.change,
        titleAr: 'سجل التغييرات بقى كارت لكل إصدار',
        detailAr:
            'السجل مبقاش كارت لكل بناء. كل بناء حمل نفس اسم الإصدار بقى كارت واحد، بيتطبع تحت أعلى رقم في الإصدار ده، وشايل كل اللي بناياه عملوه. والبناء اللي في نص الإصدار مبقاش له كارت لوحده، لأن شغله موجود أصلاً في اللي بعده. وأي سطر كتبه إصدار أحدث تاني بيفضل تحت الإصدار اللي ظهر فيه أول مرة، فمفيش حاجة بتتطبع مرتين. أسماء الإصدارات والأرقام والتواريخ زي ما هي.',
    ),
  ]),
  ReleaseNotes('1.19.11.0.110', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.event_available_outlined,
        'What is coming has a line of its own',
        'A future-dated entry leaves the ledger. Two quiet lines sit under the filters: what is due within two days, and what is coming after that, each with its count. The popup behind them groups the entries by date, every date showing its total and the name of the first entry that day and how many more it holds, and a date opens that day on its own. Nothing in the list carries Pay or Deposit any more: a pending amount is drawn muted, and the action lives in the entry card, which also carries Edit, Duplicate and the trash. The form drops Description, Repeat and Withdraw rows: Repeat is an icon in the amount card opening its own settings, Extra fee and Bill split are two squares, and the gold Summary box reads the entry back before saving. A split of any kind is one chip with its parts\' colours. Every popup is a floating card at its content\'s height, lifted by dragging its header and closed by dragging past the bottom. Arabic frames keep their numbers in one direction, sign, separators and currency included.',
        kind: ChangeKind.change,
        titleAr: 'اللي جاي بقى له سطر لوحده',
        detailAr:
            'الحركة اللي تاريخها في المستقبل خرجت من الدفتر. سطرين هاديين تحت الفلاتر: اللي مستحق خلال يومين، واللي جاي بعد كده، وكل واحد بعدده. النافذة اللي وراهم بتجمع الحركات بالتاريخ، وكل تاريخ بيعرض إجماليه واسم أول حركة فيه وكام واحدة كمان، والتاريخ بيفتح يومه لوحده. مفيش زرار ادفع أو استلم في القايمة خلاص: المبلغ المعلّق بيلون هادي، والفعل بقى في كارت الحركة اللي فيه كمان تعديل ونسخ والسلة. والفورم شال سطور الوصف ومتكرر وسحب: متكرر بقى أيقونة في كارت المبلغ بتفتح إعداداته، ورسم إضافي وتقاسم الفاتورة بقوا مربعين، وصندوق الملخص الدهبي بيقرا الحركة قبل الحفظ. وأي تقسيم بقى شيب واحد بألوان أجزائه. وكل نافذة بقت كارت عايم على ارتفاع محتواها، بيتشال من الهيدر وبيتقفل لما تتسحب تحت. والإطارات العربية بقت بتحافظ على اتجاه أرقامها، بالإشارة والفاصلة والعملة.',
    ),
  ]),
  ReleaseNotes('1.19.10.0.109', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.view_list_outlined,
        'No chips: rows above, one box below',
        'The chips under the form are gone. Bill split, Repeat and Withdraw are rows in the details card, and each one is always there, saying On when it is on. Upcoming has no switch any more: the date decides. The bill opens a sheet of its own with the people, their parts and your share, and the bottom of the form is one box that only reads: account, category or split, amount, date, bill and flags. The category sheet has Multiple and Pick 1 at the top, a grid of parents, a screen of their own for subcategories and a small amount popup for each choice; accounts are grouped by kind.',
        kind: ChangeKind.change,
        titleAr: 'مفيش شيبس: سطور فوق وصندوق واحد تحت',
        detailAr:
            'الشيبس اللي كانت تحت الفورم اختفت. تقاسم الفاتورة، ومتكرر، وسحب بقوا سطور جوه كارت التفاصيل، وكل سطر موجود دايماً وبيقول مفعّل لما يكون شغال. أما قادم فمبقاش له زرار: التاريخ هو اللي بيخليه قادم. والفاتورة بقت بتفتح شيت لوحدها فيه اللي كانوا معاك وأنصبتهم ونصيبك، وتحت الفورم صندوق واحد للقراءة بس: الحساب، والفئة أو التقسيم، والمبلغ، والتاريخ، والفاتورة، والخيارات. وشيت الفئة بقى فيه متعدد وواحد فوق، والفئات في مربعات، والفئة بتفتح فئاتها الفرعية في شاشة لوحدها، وكل اختيار بياخد مبلغه في نافذة صغيرة، والحسابات بقت متجمعة بالنوع.',
    ),
  ]),
  ReleaseNotes('1.19.9.0.108', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.call_split,
        'The split finishes in the sheet',
        'Asking for a split no longer closes the picker and sends you back to the form. The same sheet turns into the split: every category or account takes an amount, the bottom of the sheet says what is left, and one button finishes it. The form then carries one small line - what the split is, what each line took, the total - and nothing to fill in. Marking a second line splits the amount evenly, and a line set back to zero stops counting.',
        kind: ChangeKind.change,
        titleAr: 'التقسيم بيخلص جوه الشيت',
        detailAr:
            'لما تطلب تقسيم، الشيت مش بيقفل ومش بيرجعك للفورم. نفس الشيت بيتحول لتقسيم: كل فئة أو حساب بياخد مبلغ، وتحت الشيت بيقولك الباقي كام، وزرار واحد بيخلص. وبعدها الفورم بيعرض سطر صغير واحد بس: التقسيم إيه، وكل سطر خد كام، والإجمالي، ومفيش حاجة تتكتب هناك. وأول ما تحدد سطر تاني المبلغ بيتقسم بالتساوي، وأي سطر ترجعه صفر بيخرج من الحساب.',
    ),
    ChangeItem(
        Icons.schedule,
        'The day and the time in one sheet',
        'The date row used to open the calendar and then a second dialog for the time. It is one sheet now: the month, the day, the hour, the minute and AM/PM, finished with one button.',
        kind: ChangeKind.fix,
        titleAr: 'اليوم والساعة في شيت واحد',
        detailAr:
            'زرار التاريخ كان بيفتح الكالندر وبعدها نافذة تانية للوقت. بقى شيت واحد فيه الشهر واليوم والساعة والدقيقة و ص/م، وبيخلص بزرار واحد.',
    ),
  ]),
  ReleaseNotes('1.19.8.0.107', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.call_split,
        'A saved bill can take its split',
        'Edit Transaction now shows the same controls a new entry does: Split, Split accounts and Bill split. A bill that is already saved can take a split, including the people who were in it, without being entered again. Upcoming and Repeat stay on new entries, because both describe something that has not happened yet.',
        kind: ChangeKind.fix,
        titleAr: 'فاتورة محفوظة تقدر تتقسم',
        detailAr:
            'شاشة تعديل المعاملة بقى فيها نفس الأزرار اللي في المعاملة الجديدة: تقسيم، تقسيم الحساب، وتقاسم فاتورة. فأي فاتورة محفوظة، زي فاتورة الإنترنت، تقدر تضيف لها تقاسم مع اللي كانوا معاك من غير ما تدخلها تاني. أما "قادم" و"متكرر" فبيفضلوا في المعاملات الجديدة بس، لأنهم بيتكلموا عن حاجة لسه محصلتش.',
    ),
    ChangeItem(
        Icons.account_tree_outlined,
        'The split is inside the picker',
        'The category sheet carries "Split across categories" under its title and the account sheet carries "Split across accounts". Ask for the split where you choose, and the sheet closes with the entry already in split mode.',
        kind: ChangeKind.feature,
        titleAr: 'التقسيم جوه قايمة الاختيار',
        detailAr:
            'لما تفتح الفئة هتلاقي "قسّم على أكتر من فئة" تحت العنوان، ولما تفتح الحساب هتلاقي "قسّم على أكثر من حساب". تطلب التقسيم من نفس المكان اللي بتختار منه، والشيت بيقفل والمعاملة بقت في وضع التقسيم.',
    ),
    ChangeItem(
        Icons.blur_on,
        'Every pop-up is frosted',
        'The pickers, the account sheet, the description and note sheets and the category grid now blur the form behind them, the same glass the rest of the app uses.',
        kind: ChangeKind.fix,
        titleAr: 'كل الـ pop-up بقى وراه بلور',
        detailAr:
            'قوايم اختيار الفئة والحساب، وشيت الحساب، وشيت الوصف والملاحظة، وقايمة الفئات، كلهم بقى وراهم بلور زي باقي التطبيق، بدل ما كانوا بيطلعوا على خلفية واضحة.',
    ),
  ]),
  ReleaseNotes('1.19.7.0.106', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.article_outlined,
        'A tap opens the entry, it does not edit it',
        'Tapping a row now opens a card: what the entry was, the amount, the account, the category, the date, and the note or the fee when there is one. Edit sits at the top of the card and is the only thing that opens the form, so looking at an entry can never change it. A bill reads its people on the card too, with their parts and your share.',
        kind: ChangeKind.feature,
        titleAr: 'الضغط بيفتح المعاملة، مش بيعدّلها',
        detailAr:
            'الضغط على أي سطر بقى بيفتح كارت: المعاملة كانت إيه، والمبلغ، والحساب، والفئة، والتاريخ، والملاحظة أو الرسوم لو موجودة. وزرار تعديل فوق الكارت هو الوحيد اللي بيفتح شاشة التعديل، فمجرد ما تبص على معاملة مش هتتغير. والفاتورة بتقرا اللي كانوا معاك فيها على الكارت، بأنصبتهم ونصيبك.',
    ),
  ]),
  ReleaseNotes('1.19.6.0.105', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.people_alt_outlined,
        'A bill can carry the people who were in it',
        'The entry form takes a line per person: their part already paid lands in the account it came into, and a part still owed becomes a debt against them with an optional date. The bill stays one expense for its full amount, so the account is right and the same money is never counted twice. Your share of the bill sits at the bottom of the lines.',
        kind: ChangeKind.feature,
        titleAr: 'الفاتورة بقت تشيل اللي كانوا معاك فيها',
        detailAr:
            'في شاشة الإدخال بقى فيه سطر لكل واحد: اللي دفعه بيدخل الحساب اللي وصل فيه، واللي لسه عليه بيبقى دين عليه بتاريخ اختياري. الفاتورة بتفضل مصروف واحد بمبلغها الكامل، فالحساب يفضل مظبوط والفلوس مش بتتحسب مرتين. ونصيبك في الفاتورة بيبان تحت السطور.',
    ),
    ChangeItem(
        Icons.call_merge_rounded,
        'One bill, one row',
        'The money that came in from someone and the debt against someone are folded into the row of the bill instead of standing beside it, the same way a transfer carries its fee. The day counts the way he spent it, and the people owed stay in People owe you.',
        kind: ChangeKind.improved,
        titleAr: 'فاتورة واحدة، سطر واحد',
        detailAr:
            'الفلوس اللي دخلت من حد والدين اللي على حد بقوا جوه سطر الفاتورة بدل ما يبقوا سطور جنبها، زي ما التحويل شايل رسومه. اليوم بيتحسب زي ما هو صرفه، والناس اللي عليهم ليك فضلوا في ناس عليهم لك.',
    ),
  ]),
  ReleaseNotes('1.19.5.0.104', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.palette_outlined,
        'Every screen and every panel in your colour',
        'Settings > Theming now holds a colour for the page, for the cards and panels, for the pop-up sheets, and one for each screen: Home, Transactions, More, Settings, Accounts, Add transaction, Certificates and Gam3ya. A screen you leave alone follows the page colour, so the app is never half painted.',
        kind: ChangeKind.feature,
        titleAr: 'كل شاشة وكل لوحة بلونك',
        detailAr:
            'من الإعدادات ← الألوان بقى فيه لون للأرضية وللكروت واللوحات وللنوافذ، ولون لكل شاشة: الرئيسية والمعاملات والمزيد والإعدادات والحسابات وإضافة معاملة والشهادات والجمعية. الشاشة اللي من غير لون بتمشي على لون الأرضية، فالتطبيق مش بيبقى نصفه ملون.',
    ),
    ChangeItem(
        Icons.tune_rounded,
        'Blend and fade, so it stays readable',
        'Two sliders under the list. Blend decides how far the colour mixes into the surface; fade keeps the surface showing through it, so the figures and the labels stay readable. Reset returns the app to its own palette in one tap.',
        kind: ChangeKind.feature,
        titleAr: 'الدمج والتلاشي عشان يفضل مقروء',
        detailAr:
            'تحت القايمة شريطين. الدمج بيحدد قد إيه اللون بيتخلط في السطح، والتلاشي بيسيب السطح يبان من تحت اللون عشان الأرقام والكلام يفضلوا مقروءين. وزرار الرجوع بيرجّع التطبيق لألوانه في لمسة واحدة.',
    ),
  ]),
  ReleaseNotes('1.19.4.0.103', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.palette_outlined,
        'The page takes the colour of the filter',
        'All keeps the warm Ember ground. Income lifts it mint, Expenses lifts it red, Transfers lifts it indigo, and the change blends over a moment instead of snapping. The ground stays dark and the figures keep their own colours.',
        kind: ChangeKind.improved,
        titleAr: 'الصفحة بتاخد لون الفلتر',
        detailAr:
            'الكل بيفضل على أرضية إمبر الدافية. الدخل بيرفعها نعناعي، والمصروفات حمرا، والتحويلات نيلي، والتغيير بيتنقل بهدوء مش بيقفز. الأرضية بتفضل غامقة والأرقام محتفظة بألوانها.',
    ),
  ]),
  ReleaseNotes('1.19.3.0.102', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.gradient_rounded,
        'The ledger sits on the Ember ground',
        'Transactions now stands on the same warm ground as the rest of the app instead of a flat black sheet, so the day cards read as raised on the page rather than floating on it.',
        kind: ChangeKind.fix,
        titleAr: 'السجل بقى على أرضية إمبر',
        detailAr:
            'صفحة المعاملات بقت واقفة على نفس الأرضية الدافية اللي باقي التطبيق واقف عليها بدل أسود مفلطح، فكروت الأيام بقت باينة مرفوعة على الصفحة مش عايمة عليها.',
    ),
  ]),
  ReleaseNotes('1.19.3.0.101', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.blur_on_rounded,
        'Every pop-up sits on frosted glass',
        'The sheet you open over the ledger, the transfer and certificate dialogs and the filters all blur the screen behind them and share one corner radius, so a pop-up reads as one surface laid over the page instead of a flat panel with a grey veil.',
        kind: ChangeKind.feature,
        titleAr: 'كل نافذة بقت على زجاج مطفي',
        detailAr:
            'الشيت اللي بيفتح فوق السجل، ونوافذ التحويل والشهادة، والتصفية، كلهم بيعملوا blur للشاشة اللي وراهم وبقوا بنفس الانحناء، فالنافذة بقت سطح واحد محطوط فوق الصفحة بدل لوح مفلطح وراه ستارة رمادية.',
    ),
    ChangeItem(
        Icons.filter_alt_rounded,
        'The filters are rebuilt',
        'What kind of entry comes first, then where the money moved, the amount range and debts, each in its own group. Whatever is on shows as a chip you can take off, Reset clears it in one tap, and Apply carries how many filters are running.',
        kind: ChangeKind.feature,
        titleAr: 'التصفية اتبنت من جديد',
        detailAr:
            'نوع الحركة الأول، وبعده جاية من فين، ونطاق المبلغ، والديون، كل واحد في مجموعة. وأي حاجة شغالة بتظهر كشيب تقدر تشيلها، و«إعادة ضبط» بتفضي الكل بضغطة، و«تطبيق» بيقولك كام فلتر شغال.',
    ),
    ChangeItem(
        Icons.currency_exchange_rounded,
        'The Syrian pound',
        'SYP is in the currency list, named الليرة السورية in Arabic and Syrian Pound in English, with its symbol ل.س on the right of an Arabic figure.',
        kind: ChangeKind.feature,
        titleAr: 'الليرة السورية',
        detailAr:
            'الليرة السورية اتضافت لقائمة العملات، باسمها العربي وبالرمز ل.س على يمين الرقم في العربي.',
    ),
    ChangeItem(
        Icons.translate_rounded,
        'Two Arabic leaks closed',
        'The fee tag on a transfer row is Arabic on an Arabic screen, and a certificate row no longer starts with the English words "Certificate Principal:".',
        kind: ChangeKind.fix,
        titleAr: 'تسريبين في العربي اتقفلوا',
        detailAr:
            'كلمة الرسوم في سطر التحويل بقت عربي في الشاشة العربي، وسطر الشهادة مبقاش يبدأ بكلمة Certificate Principal: الإنجليزي.',
    ),
  ]),
  ReleaseNotes('1.19.2.0.100', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.receipt_long_rounded,
        'The ledger keeps its rows',
        'Transactions keeps the shape you know: every entry on one line with its account and category chips, the day above it with its own total, and the figure on the right. It sits on the Ember ground now, and the figures, the Arabic and the movement colour are corrected.',
        kind: ChangeKind.feature,
        titleAr: 'السجل محتفظ بسطوره',
        detailAr:
            'المعاملات فضلت بنفس الشكل اللي انت عارفه: كل سطر فيه الحساب والفئة، وفوقه اليوم بإجماليه، والمبلغ على اليمين. بقت على أرضية إمبر، والأرقام والعربي ولون الحركة اتصلحوا.',
    ),
    ChangeItem(
        Icons.call_split_rounded,
        'What the row opens follows',
        'The split breakdown, the transfer and certificate dialogs and the advanced filters are drawn the same way, so a tap from the ledger never lands on a white sheet with old styling.',
        kind: ChangeKind.feature,
        titleAr: 'الشاشات اللي بتفتح من السجل كمان',
        detailAr:
            'تفاصيل التقسيم، ونوافذ التحويل والشهادة، والتصفية المتقدمة، كلهم اترسموا بنفس الطريقة، فمفيش نقرة من السجل بتوصل لشيت أبيض بشكل قديم.',
    ),
    ChangeItem(
        Icons.translate_rounded,
        'Arabic reads as one piece',
        'Day counts use the Arabic plural forms, the long English date is one shape everywhere, and the filter sheet no longer drops English section titles into an Arabic screen.',
        kind: ChangeKind.fix,
        titleAr: 'العربي بقى قطعة واحدة',
        detailAr:
            'عدد السجلات بقى بياخد صيغة الجمع العربي، والتاريخ الإنجليزي الطويل بقى شكل واحد في كل مكان، وشيت التصفية مبقاش يحط عناوين إنجليزي في شاشة عربي.',
    ),
  ]),
  ReleaseNotes('1.19.1.0.99', 'Hearth', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.dark_mode_rounded,
        'Home and accounts in Ember',
        'The Home screen, the accounts list, account detail, the cards tab and the card face are rebuilt on the near-black ground: money out in ember, money in mint, transfers in indigo. Nothing about how the numbers work changed.',
        kind: ChangeKind.feature,
        titleAr: 'الرئيسية والحسابات بإمبر',
        detailAr:
            'شاشة الرئيسية وقائمة الحسابات وتفاصيل الحساب وتبويب الكروت ووش الكارت اتبنوا من جديد على الأرضية السودا: الخارج بلون الجمر، الداخل بالنعناع، التحويلات بالنيلي. مفيش أي رقم اتغير طريقة حسابه.',
    ),
    ChangeItem(
        Icons.event_available_rounded,
        'Certificates and gam3ya follow',
        'Both screens are rebuilt the same way, and the gam3ya card now names what is overdue instead of staying silent: how many instalments have passed unpaid and the oldest of them, matching the next-due line under it.',
        kind: ChangeKind.feature,
        titleAr: 'الشهادات والجمعيات كمان',
        detailAr:
            'الشاشتين اتبنوا بنفس الطريقة، وكارت الجمعية بقى يقول المتأخر بدل ما يسكت: كام قسط عدّى من غير دفع وأقدمهم، ومطابق للسطر اللي تحته.',
    ),
    ChangeItem(
        Icons.straighten_rounded,
        'Sheets hold their place',
        'Add and edit sheets keep their save bar pinned, and the content only fades under it once you have scrolled, so the form never looks cut off at rest.',
        kind: ChangeKind.improved,
        titleAr: 'الشيتات ثابتة',
        detailAr:
            'شيتات الإضافة والتعديل بقى فيها شريط حفظ ثابت، والمحتوى بيخف تحته بس لما تنزل، فالفورم مش بيبان مقطوع وهو ثابت.',
    ),
  ]),
  ReleaseNotes('1.19.0.4.98', 'Ember', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.translate_rounded,
        'The categories speak Arabic',
        'Every category the app seeds itself read its English name on an Arabic screen: Bills & Utilities, Food & Drinks, Deposit, Withdraw, Loan instalment. The Arabic lives with the seed now, and a name you changed yourself stays exactly as you wrote it.',
        kind: ChangeKind.fix,
        titleAr: 'الأقسام بقت بالعربي',
        detailAr:
            'كل قسم التطبيق بيعمله بنفسه كان بيظهر باسمه الإنجليزي على الشاشة العربية: الفواتير والخدمات، الطعام والمشروبات، إيداع، سحب، قسط قرض. العربي بقى مع الأصل، والاسم اللي غيّرته بنفسك بيفضل زي ما كتبته.',
    ),
    ChangeItem(
        Icons.apps_rounded,
        'A new launcher icon',
        'The qaf, in the app coral on the near-black ground: Qirsh, spelled. The same mark serves the square, round and themed icons.',
        kind: ChangeKind.feature,
        titleAr: 'أيقونة جديدة',
        detailAr:
            'حرف القاف بلون التطبيق الكورال على أرضية سودا: قرش، مكتوبة. نفس العلامة للأيقونة المربعة والمدورة والمتغيرة مع الثيم.',
    ),
  ]),
  ReleaseNotes('1.19.0.3.97', 'Ember', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.repeat_rounded,
        'A recurring payment says so with a chip',
        'The app used to write "(recurring)" into the payment name itself. The plan is kept on the record now and the row draws a coral chip, so the name is the name again.',
        kind: ChangeKind.fix,
        titleAr: 'الدفعة المتكررة بقى ليها شيب',
        detailAr:
            'التطبيق كان بيكتب "(recurring)" جوّه اسم الدفعة نفسها. الخطة بقت محفوظة على السجل والسطر بيرسم شيب كورال، فالاسم رجع اسم.',
    ),
    ChangeItem(
        Icons.apps_rounded,
        'A new launcher icon',
        'A stack of coins in the app coral on the near-black ground: Qirsh is the piaster, so the mark is money itself rather than a letter.',
        kind: ChangeKind.feature,
        titleAr: 'أيقونة جديدة',
        detailAr:
            'كوّم عملات بلون التطبيق الكورال على أرضية سودا: قرش هو القرش، فالعلامة فلوس مش حرف.',
    ),
    ChangeItem(
        Icons.straighten_rounded,
        'The last four digits read as one number',
        'The field under the card preview spaced its digits apart while the preview above it drew them together. Both draw one run now.',
        kind: ChangeKind.improved,
        titleAr: 'آخر أربع أرقام بقوا رقم واحد',
        detailAr:
            'الخانة اللي تحت معاينة البطاقة كانت بتفرّق الأرقام، والمعاينة فوقها بترسمهم ورا بعض. الاتنين بقوا زي بعض.',
    ),
  ]),
  ReleaseNotes('1.19.0.2.96', 'Ember', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.translate_rounded,
        'Every language row draws its name',
        'Hindi and Bengali sat between Spanish and Portuguese as empty boxes, because the bundled fonts have no glyphs for those two scripts. All twelve rows are named now, and the check is the picture, not the code.',
        kind: ChangeKind.fix,
        titleAr: 'كل لغة بقت بتترسم باسمها',
        detailAr:
            'الهندي والبنغالي كانوا بين الإسباني والبرتغالي على شكل مربعات فاضية، لأن الخطوط اللي مع التطبيق مافيهاش حروف الكتابتين. الاتناشر سطر بقوا مكتوبين بأسمائهم، والمراجعة بقت بالصورة مش بالكود.',
    ),
    ChangeItem(
        Icons.straighten_rounded,
        'The first account page fits above Continue',
        'Nothing runs under the button any more, in either language: the four account types keep their own icons in one row, the debit card promise sits right under them, and the colour row sits at the bottom of the form.',
        kind: ChangeKind.fix,
        titleAr: 'صفحة أول حساب بقت تظبط فوق متابعة',
        detailAr:
            'مابقاش فيه حاجة بتدخل تحت الزرار في أي لغة: أنواع الحساب الأربعة بقوا في سطر واحد بأيقوناتهم، ووعد بطاقة الخصم بقى تحتهم على طول، وسطر الألوان بقى في آخر الفورم.',
    ),
    ChangeItem(
        Icons.palette_outlined,
        'The colour row is at the end of the form',
        'On the account page and the card page the colours sit after the last field, not in the middle of the fields, so choosing one does not move the form under your finger.',
        kind: ChangeKind.fix,
        titleAr: 'سطر الألوان في آخر الفورم',
        detailAr:
            'في صفحة الحساب وصفحة البطاقة الألوان بقت بعد آخر خانة، مش في نص الخانات، فاختيار لون مابيحركش الفورم تحت إيدك.',
    ),
  ]),
  ReleaseNotes('1.19.0.1.95', 'Ember', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.text_snippet_outlined,
        'No more blocks where words should be',
        'The two quiet actions in the entry flow - Skip for now and Maybe Later - were drawing in a font the app does not ship, so they came out as grey blocks. They are plain text on the Ember ground now and read as words.',
        kind: ChangeKind.fix,
        titleAr: 'مابقاش فيه مربعات مكان الكلام',
        detailAr:
            'الزرارين الهاديين في البداية - تخطي الآن وربما لاحقًا - كانوا بيتكتبوا بخط التطبيق مابيشيلهوش، فكانوا بيطلعوا مربعات رمادية. بقوا نص عادي على أرضية إمبر وبيتقرأوا كلام.',
    ),
    ChangeItem(
        Icons.translate_rounded,
        'Language names that can be drawn',
        'Chinese and Japanese are named in Latin letters rather than printed as empty boxes: the bundled fonts carry Latin, Arabic, Devanagari, Bengali and Cyrillic, and a row of boxes has no place on the first screen of a new install.',
        kind: ChangeKind.fix,
        titleAr: 'أسماء اللغات اللي بتترسم',
        detailAr:
            'الصيني والياباني بقوا مكتوبين بحروف لاتينية بدل مربعات فاضية: الخطوط اللي مع التطبيق فيها اللاتيني والعربي والهندي والبنغالي والسيريلي، وسطر مربعات مالوش مكان في أول شاشة.',
    ),
    ChangeItem(
        Icons.space_dashboard_outlined,
        'The entry pages fit',
        'The account type pills wrap instead of cutting the fourth one off, the colour row sits above the fold instead of being sliced by Continue, the welcome page no longer prints its description twice, and the currency subtitle breaks its line instead of printing the characters backslash-n.',
        kind: ChangeKind.fix,
        titleAr: 'شاشات البداية بقت تظبط',
        detailAr:
            'أزرار نوع الحساب بقت بتلف بدل ما تقطع الرابع، وسطر الألوان بقى فوق مش مقصوص بزرار متابعة، وصفحة الترحيب مابقتش بتطبع الوصف مرتين، وسطر العملة بقى بينزل سطر بدل ما يطبع حروف باك سلاش إن.',
    ),
  ]),
  ReleaseNotes('1.19.0.0.94', 'Ember', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.door_front_door_outlined,
        'The way in speaks Ember',
        'Every screen a new install meets - language, welcome, name, currency, the first account, the debit card, the notification ask - is in the Ember language now: black ground with the warm haze, near-black surfaces, a thin warm edge, and one ember action per screen.',
        kind: ChangeKind.feature,
        titleAr: 'الطريق جوّه بقى بلغة إمبر',
        detailAr:
            'كل شاشة بيعيشها اللي بيثبت التطبيق جديد - اللغة، الترحيب، الاسم، العملة، أول حساب، بطاقة الخصم، طلب الإشعارات - بقت بلغة إمبر: أرضية سودة وهالة دافية، أسطح قريبة من السواد، حد رفيع دافي، وزرار إمبر واحد في كل شاشة.',
    ),
    ChangeItem(
        Icons.splitscreen_outlined,
        'The steps are a bar you can read',
        'The seven steps are one thin bar across the top: what is done is dim, where you are is lit, what is left is a line. Back is a quiet square beside Continue instead of a second button competing with it.',
        kind: ChangeKind.feature,
        titleAr: 'الخطوات بقيت شريط تقدر تقراه',
        detailAr:
            'السبع خطوات بقوا شريط رفيع فوق: اللي خلص باهت، واللي انت فيه منوّر، واللي فاضل خط. وزرار الرجوع بقى مربع هادي جنب متابعة بدل زرار تاني بينافسه.',
    ),
    ChangeItem(
        Icons.credit_card_outlined,
        'The card preview is the app\'s card',
        'The debit card you set up is drawn like every card in the app - near-black with a warm edge and the chosen colour in its haze - instead of a coloured rectangle that belonged to another design.',
        kind: ChangeKind.improved,
        titleAr: 'معاينة الكارت بقت كارت التطبيق',
        detailAr:
            'بطاقة الخصم اللي بتظبطها بقت مرسومة زي كل الكروت في التطبيق - سودة تقريبًا بحد دافي واللون اللي اخترته في هالتها - بدل مستطيل ملوّن من تصميم تاني.',
    ),
    ChangeItem(
        Icons.text_fields_rounded,
        'Fields that belong on the ground',
        'The name, amount and card fields sit on the surface with their label above them and their error underneath, instead of a white box dropped on a black screen.',
        kind: ChangeKind.improved,
        titleAr: 'الخانات بقت من الأرضية',
        detailAr:
            'خانات الاسم والمبلغ والكارت بقت على السطح وعنوانها فوقها والخطأ تحتها، بدل صندوق أبيض مرمي على شاشة سودة.',
    ),
  ]),
  ReleaseNotes('1.18.0.2.93', 'Index', Color(0xFF35D6BE), [
    ChangeItem(
        Icons.swap_horiz_rounded,
        'The app mirrors, all the way down',
        'Padding, margins, borders and the alignment of what sits inside a row were written left and right in stone. They are start and end now, so the Arabic screen mirrors the whole layout instead of only its text. What moved is the 4px the header keeps on one side: in Arabic the title and its buttons now hold that gap on the right.',
        kind: ChangeKind.fix,
        titleAr: 'التطبيق بيتقلب صح، من الآخر',
        detailAr:
            'الحشو والهوامش والحدود ومحاذاة اللي جوه السطر كانت مكتوبة شمال ويمين ثابتين. بقت بداية ونهاية، فالشاشة العربية بتتقلب بالكامل مش النص بس. اللي اتحرك هو ٤ بكسل الفرق اللي الهيدر بيحتفظ بيه في ناحية: في العربي العنوان وأزراره بقوا بياخدوا الفرق ده على اليمين.',
    ),
    ChangeItem(
        Icons.palette_outlined,
        'The accent colour has an Arabic name',
        'The accent row printed Teal, Violet, Navy in Latin inside the Arabic settings screen. The palette now has Arabic names, so it reads أزرق مخضر، بنفسجي، كحلي.',
        kind: ChangeKind.fix,
        titleAr: 'لون التمييز بقى ليه اسم عربي',
        detailAr:
            'سطر لون التمييز كان بيطبع Teal وViolet وNavy بالإنجليزي جوه شاشة الإعدادات العربية. الباليت بقى ليه أسماء عربية، فبيتقرأ أزرق مخضر، بنفسجي، كحلي.',
    ),
  ]),
  ReleaseNotes('1.18.0.1.92', 'Index', Color(0xFF35D6BE), [
    ChangeItem(
        Icons.touch_app_rounded,
        'One Add on the recurring screen',
        'The Add in the top bar is gone, so the floating Add at the bottom is the only one and there is no longer a second way to do the same thing.',
        kind: ChangeKind.improved,
        titleAr: 'زرار إضافة واحد في المتكرر',
        detailAr:
            'زرار الإضافة اللي فوق اتشال، فبقى زرار الإضافة العايم تحت هو الوحيد، ومابقاش في طريقتين لنفس الحاجة.',
    ),
  ]),
  ReleaseNotes('1.18.0.0.91', 'Index', Color(0xFF35D6BE), [
    ChangeItem(
        Icons.splitscreen_rounded,
        'One sheet for both pickers',
        'Choosing an account or a category now opens the same sheet, so the thing you look at every time you add something behaves the same way twice. Every row carries its own colour, the account rows show the balance under the name, and the one already chosen is marked with a check.',
        kind: ChangeKind.feature,
        titleAr: 'شيت واحد للاتنين',
        detailAr:
            'اختيار الحساب أو الفئة بقى بيفتح نفس الشيت، فالحاجة اللي بتشوفها كل مرة بتتضاف بيها بقى ليها نفس الشكل مرتين. كل سطر معاه لونه، وسطور الحسابات بتحت اسمه الرصيد، والمختار معلم عليه صح.',
    ),
    ChangeItem(
        Icons.search_rounded,
        'Search once the list gets long',
        'From eight rows up, a search field appears at the top of the sheet and filters as you type.',
        kind: ChangeKind.feature,
        titleAr: 'بحث لما القايمة تطول',
        detailAr:
            'من تمانية سطور وطالع، بيظهر خانة بحث فوق الشيت وبتفلتر وانت بتكتب.',
    ),
    ChangeItem(
        Icons.account_tree_rounded,
        'Subcategories behind their parent',
        'A category that has subcategories shows them indented underneath it when you open it, in the parent\'s colour, instead of a separate screen or a name that repeats the parent. The search looks inside them too.',
        kind: ChangeKind.feature,
        titleAr: 'الفئات الفرعية تحت أبوها',
        detailAr:
            'الفئة اللي ليها فئات فرعية بتوريها متزحلقة تحتها لما تفتحها، بلون الأب، بدل شاشة تانية أو اسم بيكرر الأب. والبحث بيدور فيها كمان.',
    ),
    ChangeItem(
        Icons.event_repeat_rounded,
        'The recurring form reads straight',
        'Add sits in the top bar instead of the bottom, the amount is written once instead of twice, the subscription name no longer wears a transfer icon, and the card shows the next due date rather than the first one that has already passed.',
        kind: ChangeKind.improved,
        titleAr: 'فورم المتكرر بقى أوضح',
        detailAr:
            'زرار الإضافة بقى فوق مش تحت، والمبلغ مكتوب مرة واحدة مش مرتين، واسم الاشتراك مابقاش عليه أيقونة تحويل، والكارت بيوري الميعاد الجاي بدل أول ميعاد فات.',
    ),
  ]),
  ReleaseNotes('1.17.3.3.90', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(
        Icons.event_repeat_rounded,
        'A bill dated with a time no longer slips a month',
        'A recurring payment stored with a time of day, like 22 Dec 12:19, had its first due date read as if it came after that day, so it vanished from the month it belonged to and reappeared a month late. The schedule now compares days, so a bill that starts next month shows from its first due date and not before.',
        kind: ChangeKind.fix,
        titleAr: 'الفاتورة اللي معاها وقت مابقتش تتأخر شهر',
        detailAr:
            'الدفعة المتكررة اللي متخزنة بوقت، زي ٢٢ ديسمبر ١٢:١٩، كان أول ميعاد ليها بيتقرأ كأنه بعد اليوم ده، فكانت تختفي من شهرها وتظهر متأخرة شهر. الجدول بقى بيقارن أيام، فالفاتورة اللي بتبدأ الشهر الجاي تظهر من أول ميعاد ليها ومش قبله.',
    ),
  ]),
  ReleaseNotes('1.17.3.2.89', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(
        Icons.linear_scale_rounded,
        'The bar is about the money in hand',
        'It used to fill with the whole year\'s commitments, so it said nothing about today. It now shows how much of the cash you hold is already claimed before payday, and its colour follows: nearly empty is calm, nearly full is a warning.',
        kind: ChangeKind.fix,
        titleAr: 'الشريط بقى عن الفلوس اللي في إيدك',
        detailAr:
            'كان بيتملي بالتزامات السنة كلها، فمكنش بيقول حاجة عن النهارده. بقى بيوريك قد إيه من الكاش اللي في إيدك محجوز قبل يوم القبض، ولونه بيمشي على كده: فاضي تقريبًا هادي، وقريب من الآخر تحذير.',
    ),
  ]),
  ReleaseNotes('1.17.3.1.88', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(
        Icons.abc_rounded,
        'The last Latin tokens in Arabic are gone',
        'The accounts card printed a bare EGP above the total, and the kind under an account name read BANK or CASH in Latin. Both are the app\'s own words, so both are Arabic now, and the Outlook subtitle reads آخر ١٢ شهر الجايين instead of jamming the digits into الـ.',
        kind: ChangeKind.fix,
        titleAr: 'آخر كلام لاتيني في العربي راح',
        detailAr:
            'كارت الحسابات كان بيطبع EGP لوحده فوق الإجمالي، ونوع الحساب تحت الاسم كان BANK أو CASH باللاتيني. الاتنين كلام التطبيق، فبقوا عربي، وسطر التوقعات بقى آخر ١٢ شهر الجايين بدل ما الأرقام تلزق في الـ.',
    ),
  ]),
  ReleaseNotes('1.17.3.0.87', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(
        Icons.translate_rounded,
        'Arabic reads as Arabic',
        'Arabic stops borrowing English: the currency is ج.م instead of EGP, the digits are Arabic-Indic everywhere a number sits inside an Arabic sentence, a minus stays in front of its figure, and the strings that still said Expensy say قرش.',
        kind: ChangeKind.improved,
        titleAr: 'العربي بقى عربي',
        detailAr:
            'العربي بطل يستلف من الإنجليزي: العملة بقت ج.م بدل EGP، والأرقام عربية في أي رقم جوّه جملة عربية، والسالب بيفضل قدام رقمه، والكلام اللي كان بيقول Expensy بقى يقول قرش.'),
    ChangeItem(
        Icons.straighten_rounded,
        'The figures sit on the reading edge',
        'In Arabic a figure and the line that belongs to it end at the right margin, matching the label above them, and the clock icon points the way the line reads.',
        kind: ChangeKind.improved,
        titleAr: 'الأرقام على حرف القراية',
        detailAr:
            'في العربي الرقم والسطر اللي تحته بينتهوا عند الهامش اليمين، زي اللابل اللي فوقهم، وأيقونة الساعة بتشاور في اتجاه القراية.'),
  ]),
  ReleaseNotes('1.17.2.0.86', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(
        Icons.badge_outlined,
        'The app is called Qirsh',
        'Qirsh in English, قرش in Arabic: the name on the launcher and the name inside the app. The package stays the same, so this installs over the last build and keeps your data.',
        kind: ChangeKind.feature,
        titleAr: 'التطبيق اسمه قرش',
        detailAr:
            'Qirsh بالإنجليزي وقرش بالعربي: الاسم على الشاشة والاسم جوّه التطبيق. الباكدج زي ما هو، فالتحديث يركب فوق اللي قبله وبياناتك تفضل.'),
    ChangeItem(
        Icons.savings_outlined,
        'A circle with no turn month is left out',
        'The Outlook card no longer counts an unset circle as a payout of zero, which overstated the shortfall by the whole pot. It is left out of the forecast and the card says which ones, in one line.',
        kind: ChangeKind.fix,
        titleAr: 'الجمعية اللي من غير شهر دور مش داخلة',
        detailAr:
            'كارت التوقعات مبقاش يحسب جمعية من غير شهر دور كأن مفيش مبلغ جاي، وده كان بيزوّد العجز بقيمة الجمعية كلها. بقت مش داخلة في الخطة، والكارت بيقول أنهاي في سطر واحد.'),
  ]),
  ReleaseNotes('1.17.1.1.85', 'Mother Tongue', Color(0xFF7B8CF7), [
    ChangeItem(Icons.trending_up_rounded, 'The year is what is really due',
        'The yearly figure walks each plan\'s own dates instead of multiplying a monthly average by twelve. An instalment counts only the payments it has left.',
        kind: ChangeKind.change,
        titleAr: 'السنة هي المستحق فعلًا',
        detailAr:
            'الرقم السنوي يمشي على تواريخ كل خطة بدل ضرب المتوسط الشهري في اثني عشر. القسط يحسب فقط الأقساط المتبقية عليه.'),
    ChangeItem(Icons.calendar_month_rounded, 'The month says what it counts',
        'The monthly figure covers the rest of the month and says so, so a quiet month reads as quiet rather than wrong.',
        kind: ChangeKind.change,
        titleAr: 'الشهر يقول ما يحسبه',
        detailAr:
            'الرقم الشهري يغطي بقية الشهر ويقول ذلك، فالشهر الهادئ يُقرأ هادئًا لا خطأً.'),
    ChangeItem(
        Icons.confirmation_number_outlined,
        'Each tab counts its own list',
        'Every tab carries the number of things inside it, and the header is their sum, so a tab can no longer disagree with what it shows.',
        kind: ChangeKind.change,
        titleAr: 'كل تبويب يعدّ قائمته',
        detailAr:
            'كل تبويب يحمل عدد ما بداخله، والترويسة مجموعه، فلا يختلف تبويب عمّا يعرضه.'),
    ChangeItem(Icons.expand_more_rounded, 'The card opens in four parts',
        'New, Changed, Fixed and Improved, each one closing with a tap and all of them open every time the card appears.',
        kind: ChangeKind.feature,
        titleAr: 'البطاقة تفتح على أربعة أقسام',
        detailAr:
            'جديد، اتغير، اتصلح، اتحسن - كل قسم يُغلق بلمسة، وكلها مفتوحة في كل مرة تظهر البطاقة.'),
    ChangeItem(Icons.receipt_long_rounded, 'A transfer keeps its fee',
        'The fee belongs to the transfer: change the date or the time and the fee moves with it, and it never shows as a row of its own.',
        kind: ChangeKind.fix,
        titleAr: 'التحويل بيفضل معاه مصاريفه',
        detailAr:
            'المصاريف بقت جزء من التحويل: لو غيّرت التاريخ أو الوقت بتتحرك معاه، ومش بتظهر كسطر لوحدها.'),
    ChangeItem(Icons.dialpad_rounded, 'The keypad in Arabic numerals',
        'In Arabic the keys read ٠ to ٩, and what gets typed and stored stays a plain number.',
        kind: ChangeKind.change,
        titleAr: 'الكيبورد بالأرقام العربية',
        detailAr:
            'في العربي الأزرار من ٠ لـ ٩، واللي بيتكتب وبيتخزن بيفضل رقم عادي.'),
    ChangeItem(Icons.visibility_off_rounded, 'The card waits for you',
        'What is new keeps appearing on every open until you choose do not show again, and then it stays away until the next version.',
        kind: ChangeKind.change,
        titleAr: 'الكارت مستنيك',
        detailAr:
            'الجديد بيفضل يظهر في كل فتحة لحد ما تختار متعرضهوش تاني، وبعدها بيفضل بعيد لحد النسخة اللي بعدها.'),
  ]),
  ReleaseNotes('1.17.0.0.83', 'Numerals', Color(0xFF7B8CF7), [
    ChangeItem(Icons.pin_rounded, 'Every figure in Arabic numerals',
        'In Arabic the app now writes ١٢٣٤ and ١٢٣٤٫٥٦ everywhere it writes a number, and keeps Latin digits in every other language.',
        kind: ChangeKind.feature,
        titleAr: 'كل رقم بالأرقام العربية',
        detailAr:
            'في العربي التطبيق بقى بيكتب ١٢٣٤ و١٢٣٤٫٥٦ في كل مكان فيه رقم، وبيسيب الأرقام اللاتينية في أي لغة تانية.'),
    ChangeItem(Icons.tag_rounded, 'Numbers that stay Latin',
        'An account or card number, and anything you type into a field, stays in Latin digits in every language, because those are read back and re-typed rather than counted.',
        titleAr: 'أرقام بتفضل لاتينية',
        detailAr:
            'رقم الحساب أو الكارت، وأي حاجة بتكتبها في خانة، بتفضل أرقام لاتينية في أي لغة، لأنها بتتقرأ وتتكتب تاني مش بتتحسب.'),
    ChangeItem(Icons.event_rounded, 'Dates spelled in Arabic',
        'An Arabic date is one phrase: the month in Arabic, the day marked ص or م, and the year in full, so a mirrored layout cannot reorder it.',
        kind: ChangeKind.change,
        titleAr: 'التواريخ بالعربي',
        detailAr:
            'التاريخ بالعربي جملة واحدة: الشهر بالعربي، واليوم بـ ص أو م، والسنة كاملة، فمفيش قلب للترتيب.'),
  ]),
  ReleaseNotes('1.16.2.0.82', 'Ember', Color(0xFFE9543F), [
    ChangeItem(Icons.layers_rounded, 'One build, one number',
        'Everything from 19 and 20 December in one place. From here the middle number moves when a large batch ships and the last number only for fixes.',
        kind: ChangeKind.feature,
        titleAr: 'بيلد واحدة برقم واحد',
        detailAr:
            'كل اللي اتعمل يوم 19 ويوم 20 في مكان واحد. ومن هنا الرقم الوسطاني بيتغيّر لما ينزل شغل كبير، والرقم الأخير للتصليحات بس.'),
    ChangeItem(Icons.add_circle_outline_rounded, 'The entry flow in Ember',
        'Three pills for Expense, Income and Transfer, one card holding the category, the amount and the day, and the form as rows that open their own picker or sheet.',
        titleAr: 'شاشة الإدخال بإمبر',
        detailAr:
            'ثلاث أزرار: مصروف ودخل وتحويل، وكارت واحد فيه الفئة والمبلغ والتاريخ، والباقي سطور كل واحد بيفتح منتقي أو شيت.'),
    ChangeItem(
        Icons.account_balance_wallet_outlined,
        'Accounts as one owned total',
        'Spendable now and set aside, every account a full-width row, an eye that leaves one out of every figure, and one column of figures with the currency in the same place.',
        titleAr: 'الحسابات كإجمالي واحد',
        detailAr:
            'المتاح دلوقتي والمُدّخر، وكل حساب سطر كامل، وعين بتستبعد الحساب من كل رقم، وعمود أرقام واحد والعملة في نفس المكان.'),
    ChangeItem(Icons.translate_rounded, 'A category with two names',
        'English stays the primary name and the Arabic one is optional, shown by the language the app is in with a fallback so nothing shows blank.',
        titleAr: 'فئة باسمين',
        detailAr:
            'الإنجليزي هو الأساسي والعربي اختياري، والتطبيق بيعرض لغة الواجهة ويرجع للتاني لو الخانة فاضية.'),
  ]),
  ReleaseNotes('1.16.1.0.81', 'Solid ember', Color(0xFFE9543F), [
    ChangeItem(Icons.smart_button_rounded, 'One deep solid Save',
        'The entry flow saves with a flat deep colour of the direction instead of a gradient: ember for money out, mint for money in, indigo for a transfer.',
        kind: ChangeKind.change,
        titleAr: 'زرار حفظ واحد بلون غامق',
        detailAr:
            'زرار الحفظ في شاشة الإدخال بقى لون غامق ثابت بلون الاتجاه بدل التدرّج: إمبر للفلوس الخارجة، نعناع للداخلة، نيلي للتحويل.'),
    ChangeItem(Icons.swap_horiz_rounded, 'A transfer is indigo',
        'The type pill, the dot, the label, the currency, the glow and the button are all indigo, so the colour says which kind of entry it is.',
        titleAr: 'التحويل بقى نيلي',
        detailAr:
            'زرار النوع والنقطة والليبل والعملة والإضاءة وزرار الحفظ كلهم نيلي، فاللون بقى بيقول نوع المعاملة.'),
    ChangeItem(Icons.event_available_rounded, 'The date reads as one phrase',
        'In Arabic the day, the month and the time are written as one sentence instead of three pieces a mirrored layout can flip.',
        titleAr: 'التاريخ بقى جملة واحدة',
        detailAr:
            'في العربي اليوم والشهر والوقت بقوا مكتوبين جملة واحدة بدل تلات أجزاء الترتيب المعكوس كان بيلخبطهم.'),
  ]),
  ReleaseNotes('1.16.0.0.80', 'Ember entry', Color(0xFFFF6F5E), [
    ChangeItem(
        Icons.add_circle_outline_rounded,
        'The entry flow is drawn in Ember',
        'Enter Transaction opens with three pills for Expense, Income and Transfer and one card holding the amount at full size, the currency beside it and the day underneath.',
        kind: ChangeKind.feature,
        titleAr: 'شاشة الإدخال بقت بستايل إمبر',
        detailAr:
            'شاشة إدخال معاملة بقت تبدأ بثلاث أزرار: مصروف، دخل، تحويل، وكارت واحد فيه المبلغ بحجم كبير والعملة جنبه والتاريخ تحته.'),
    ChangeItem(Icons.list_alt_rounded, 'The form became rows',
        'Account, Category, Date, extra fee, Description and Note sit as rows in one card, and each row opens its picker or a small sheet, so the whole entry is one glance instead of a scroll past fields.',
        titleAr: 'الفورم بقت صفوف',
        detailAr:
            'الحساب والفئة والتاريخ والرسوم والوصف والملاحظة بقوا صفوف في كارت واحد، وكل صف بيفتح منتقي أو شيت صغير، فالإدخال كله يبان من نظرة.'),
    ChangeItem(Icons.calculate_outlined, 'Keypad and Save in the same hand',
        'Dark keys with an ember equals key on a frosted tray, and one full-width gradient button that takes the colour of the direction: ember for money out, mint for money in.',
        titleAr: 'الكيبورد وزرار الحفظ بنفس الستايل',
        detailAr:
            'أزرار غامقة وزرار يساوي بلون إمبر على تراي مطفي، وزرار حفظ واحد بعرض الشاشة بلون الاتجاه: إمبر للفلوس الخارجة ونعناع للداخلة.'),
    ChangeItem(
        Icons.receipt_long_rounded,
        'A debt payment reads like a receipt',
        'Receive or Repay opens a sheet with the amount, who it is for, a line that says whether it settles the record or what is left, then Into, Date, Time and Note, and one mint Save.',
        titleAr: 'دفعة الدين بقت زي الإيصال',
        detailAr:
            'استلام أو سداد دين بيفتح شيت فيه المبلغ، واسم الشخص، وسطر بيقول لو الدفعة بتقفل السجل ولا فاضل كام، وبعده الحساب والتاريخ والوقت والملاحظة، وزرار حفظ نعناع.'),
  ]),
  ReleaseNotes('1.15.1.0.79', 'One column', Color(0xFF3F8F7A), [
    ChangeItem(Icons.format_align_right_rounded, 'One column of figures',
        'Every amount in the accounts section ends on the same right edge, with the currency in the same place and the eye in its own slot outside the column.',
        kind: ChangeKind.change,
        titleAr: 'عمود أرقام واحد',
        detailAr:
            'كل مبلغ في قسم الحسابات بقى بينتهي على نفس الخط اليمين، والعملة في نفس المكان، والعين في مكانها برة العمود.'),
    ChangeItem(Icons.layers_clear_outlined, 'No repeated header',
        'The row of text and total above the accounts is gone: the summary block already names both groups and gives both figures, so the list starts straight at the accounts. The set-aside card keeps a quiet label so the two groups read as two.',
        titleAr: 'مفيش هيدر مكرر',
        detailAr:
            'سطر النص والإجمالي اللي كان فوق الحسابات اتشال: بلوك الملخص بيسمّي المجموعتين وبيقول الرقمين، فالقائمة بقت تبدأ بالحسابات على طول. وكارت «مُدّخر» بقى عليه ليبل هادي عشان المجموعتين يبانوا مجموعتين.'),
  ]),
  ReleaseNotes('1.15.0.0.78', 'Two names', Color(0xFF6D8CDE), [
    ChangeItem(Icons.translate_rounded, 'A category can have two names',
        'English is the primary name and the Arabic one is optional. The app shows the name for the language it is in and falls back to the other when that field is empty, so a category never shows blank.',
        kind: ChangeKind.feature,
        titleAr: 'الفئة بقى ليها اسمين',
        detailAr:
            'الاسم الإنجليزي هو الأساسي والعربي اختياري. التطبيق بيعرض اسم اللغة اللي شغال بيها ويرجع للتاني لو الخانة فاضية، فمفيش فئة تظهر فاضية.'),
    ChangeItem(
        Icons.account_balance_wallet_outlined,
        'The accounts section lines up',
        'The rows clear the + button instead of running under it, the tier total sits on the same right edge as every row figure, and a LEFT OUT group states the amount it took out of its tier.',
        titleAr: 'قسم الحسابات اتظبط',
        detailAr:
            'الصفوف بقت متغطيش زرار +، وإجمالي الطبقة بقى على نفس الخط اليمين بتاع أرقام الصفوف، ومجموعة «مستبعد» بتقول المبلغ اللي خرج من طبقتها.'),
  ]),
  ReleaseNotes('1.14.0.0.77', 'Owned', Color(0xFF2E9E7E), [
    ChangeItem(
        Icons.account_balance_wallet_outlined,
        'What you own, in one figure',
        'The Accounts section on Home opens with one owned total, split into what you can spend now and what you set aside, then every account as a full-width row with its own figure.',
        kind: ChangeKind.feature,
        titleAr: 'اللي تملكه في رقم واحد',
        detailAr:
            'قسم الحسابات في الهوم بقى يبدأ بإجمالي واحد للي تملكه، مقسوم للي تقدر تصرفه دلوقتي ولي محتجز، وبعدين كل حساب في صف كامل برقمه.'),
    ChangeItem(Icons.savings_outlined, 'Set aside',
        'Mark an account as set aside and it keeps its place in the total but leaves the figure you can spend. Savings is set aside by default, and the switch sits in the account editor.',
        kind: ChangeKind.feature,
        titleAr: 'مُدّخر',
        detailAr:
            'علّم حساب إنه محتجز يفضل في الإجمالي ويخرج من الرقم اللي تقدر تصرفه. حساب التوفير محتجز افتراضيًا، والمفتاح في تعديل الحساب.'),
    ChangeItem(Icons.visibility_off_outlined, 'The eye leaves an account out',
        'The eye on a row takes that account out of every figure above it and drops it into a LEFT OUT group inside its own tier, one tap from coming back. The header names the account and how much it took out.',
        titleAr: 'العين بتستبعد الحساب',
        detailAr:
            'العين على أي صف بتخرج الحساب من كل الأرقام اللي فوقه وبتنزّله في مجموعة «مستبعد» جوه طبقته، وبضغطة واحدة يرجع. والهيدر بيقول الحساب وقد إيه اتشال.'),
  ]),
  ReleaseNotes('1.13.0.0.76', 'Edit together', Color(0xFF7E57C2), [
    ChangeItem(
        Icons.playlist_add_check_rounded,
        'Change several things in one edit',
        'Date, category, amount, account, title and note sit in one sheet with a switch each: turn on as many as you want and Apply writes them in a single pass.',
        kind: ChangeKind.feature,
        titleAr: 'غيّر أكتر من حاجة في تعديل واحد',
        detailAr:
            'التاريخ والفئة والمبلغ والحساب والعنوان والملاحظة بقوا في شاشة واحدة ولكل واحد مفتاح: شغّل اللي عايزه ودوس تطبيق يكتبهم كلهم مرة واحدة.'),
    ChangeItem(Icons.schedule_rounded, 'A time to go with the date',
        'Choosing a new date leaves every transaction on its own clock time, and the time beside it sets one time for all of them, so a payment moved to another day keeps the hour it happened.',
        kind: ChangeKind.feature,
        titleAr: 'وقت مع التاريخ',
        detailAr:
            'لما تختار تاريخ جديد كل معاملة بتفضل بوقتها، والخانة اللي جنبه تخليهم كلهم على نفس الوقت، فالحركة اللي تتنقل ليوم تاني بتحتفظ بالساعة اللي حصلت فيها.'),
    ChangeItem(Icons.tune_rounded, 'The edit sheet shows the selection',
        'Every field says what the selected transactions hold now (or that they differ), how many of them the change reaches, and why a field is closed: a split payment keeps its category, a transfer keeps its amount and account.',
        titleAr: 'شاشة التعديل بتوريك المحدد',
        detailAr:
            'كل خانة بتقول المحدد فيه إيه دلوقتي (أو إنهم مختلفين)، والتغيير هيوصل لكام واحدة منهم، وليه خانة مقفولة: المعاملة المقسمة بتحتفظ بفئتها، والتحويل بمبلغه وحسابه.'),
    ChangeItem(Icons.swap_horiz_rounded, 'A transfer is editable',
        'A transfer row is one payment in two entries, and it now takes a new date, title and note on both of them instead of refusing every change.',
        kind: ChangeKind.fix,
        titleAr: 'التحويل بقى يتعدل',
        detailAr:
            'صف التحويل دفعة واحدة في قيدين، وبقى ياخد تاريخ وعنوان وملاحظة جداد على الاتنين بدل ما كان بيرفض أي تغيير.'),
  ]),
  ReleaseNotes(
      '1.12.0.0.75',
      'One day, one version',
      Color(0xFFF57C00),
      [
        ChangeItem(Icons.analytics_outlined, 'Analysis is one screen',
            'Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one Analysis screen, and every figure opens the transactions behind it.',
            kind: ChangeKind.feature,
            titleAr: 'التحليل بقى شاشة واحدة',
            detailAr:
                'الإحصاءات والتحليلات وتحليل السنة والـWrapped بقوا أربع تابات في شاشة تحليل واحدة، وكل رقم بيفتح الحركات اللي وراه.'),
        ChangeItem(
            Icons.pie_chart_outline_rounded,
            'Budgets, goals, circles and plans have their own pages',
            'Budgets owns spending limits and goals have their own screen, both in More under Financial tools with their counts; a circle has a header with a due filter and can be paid from the card; an instalment plan header carries the month total.',
            kind: ChangeKind.feature,
            titleAr: 'الميزانيات والأهداف والجمعيات والأقساط ليهم صفحاتهم',
            detailAr:
                'الميزانيات للحدود والأهداف ليها شاشة لوحدها، والاتنين في More تحت أدوات مالية ومعاهم عددهم؛ الجمعية بقى ليها هيدر بفلتر المستحق ودفع من الكارت؛ وهيدر خطة التقسيط بيقول إجمالي الشهر.'),
        ChangeItem(
            Icons.repeat_rounded,
            'Recurring and the calendar are things you can act on',
            'Pause and resume a series, move its next date, and pay or skip several at once; a calendar day opens the bill, the instalment or the person behind it; Outlook opens with its horizon.',
            kind: ChangeKind.feature,
            titleAr: 'المتكررة والتقويم بقت حاجات تتعمل',
            detailAr:
                'تقدر توقف سلسلة وترجعها، تحرك ميعادها الجاي، وتدفع أو تعدي أكتر من واحدة مرة واحدة؛ ويوم في التقويم بيفتح الفاتورة أو القسط أو الشخص؛ وOutlook بيفتح بالأفق بتاعه.'),
        ChangeItem(Icons.translate_rounded, 'Arabic throughout',
            'Tajawal ships inside the app, the About rows follow the app language, and the Home dashboard labels are translated.',
            kind: ChangeKind.feature,
            titleAr: 'عربي في كل حتة',
            detailAr:
                'خط Tajawal بقى جوه التطبيق، وصفوف About بتتبع لغة التطبيق، وليبلات الهوم اتترجمت.'),
        ChangeItem(
            Icons.auto_graph_rounded,
            'The net worth card explains itself',
            'It states net worth, then what has already been taken off, then what moved in the window; both lines name that window (today, since a date, all time), so they cannot be read as the month of spending beside them.',
            titleAr: 'كارت صافي الثروة بقى بيشرح نفسه',
            detailAr:
                'بيقول صافي الثروة، وبعدين اللي اتخصم منها، وبعدين اللي اتحرك في الفترة؛ والسطرين بقوا بيقولوا الفترة بنفس الكلام (النهارده، من تاريخ، من الأول) فمش ممكن يتقروا كمصروف الشهر اللي جنبهم.'),
        ChangeItem(
            Icons.tune_rounded,
            'Excluding an account now means everywhere',
            'Debt, spending, Analysis, Yearly, Insights and budgets all leave an excluded account out, and the Home budgets tile divides by the same rollover-adjusted allowance as the Budgets screen.',
            titleAr: 'استبعاد حساب بقى معناه في كل حتة',
            detailAr:
                'الدين والمصروف والتحليل وتحليل السنة والتحليلات والميزانيات كلهم بيسيبوه برة؛ وكارت الميزانيات في الهوم بقى بيقسم على نفس المسموح بعد الترحيل اللي شاشة الميزانيات بتقسم عليه.'),
        ChangeItem(
            Icons.event_repeat_rounded,
            'Your turn and the pot live on the circle',
            'Every circle carries its turn month and whether the pot was received, on its card and in its editor, so the forecast reads them from the circle instead of asking. Where the circle\'s own record already says when the pot came, the turn is shown as derived from that date and the field stays empty for you to correct it. A circle with neither keeps the assumption on the Outlook card.',
            kind: ChangeKind.feature,
            titleAr: 'دور الجمعية واستلام المبلغ بقوا على الجمعية نفسها',
            detailAr:
                'كل جمعية بقى عليها شهر دورها وهل استلمت المبلغ ولا لأ، على الكارت وجوه التعديل، والخطة بتقراهم من الجمعية بدل ما تفترض. ولو سجل الجمعية نفسه بيقول المبلغ جه امتى، الدور بيظهر مستنتج من التاريخ والخانة بتفضل فاضية تظبطها. والجمعية اللي مفيهاش الاتنين بيفضل الافتراض مكتوب على كارت Outlook.'),
        ChangeItem(
            Icons.edit_note_rounded,
            'A balance you changed by hand is written down',
            'Editing an account or card balance records the old balance, the new one, the difference, the date and how it happened, in the same write that moves the balance. The account page lists them newest first, a card\'s reconcile line says how much of the gap is recorded, and none of it is a transaction, so spending, budgets and Analysis do not move by a pound. The record travels in every backup.',
            kind: ChangeKind.feature,
            titleAr: 'الرصيد اللي بتعدله بإيدك بقى مكتوب',
            detailAr:
                'تعديل رصيد حساب أو كارت بقى بيسجل الرصيد القديم والجديد والفرق والتاريخ وطريقة التغيير، في نفس الكتابة اللي بتحرك الرصيد. صفحة الحساب بتعرضهم من الأحدث، وسطر التسوية في الكارت بيقول قد إيه من الفرق مسجل، ومفيش حاجة منهم حركة، فالمصروف والميزانيات والتحليل مش بيتحركوا جنيه. والسجل بينزل مع كل نسخة احتياطية.'),
        ChangeItem(
            Icons.account_balance_wallet_outlined,
            'Safe to spend reads the whole forecast',
            'It is the lowest point the plan reaches over the next 12 months, minus your minimum reserve, so a bill due after payday can no longer leave a comfortable green number on the card. When the plan goes under, the card says how short you are and names the day, the bills and the total that do it. When a circle has no pot in the plan, the card names the circle and says the projection assumes no payout, with a tap to set the turn month.',
            titleAr: 'آمن للإنفاق بقى بيقرا الخطة كلها',
            detailAr:
                'بقى أقل نقطة توصلها الخطة في الـ12 شهر الجايين ناقص الاحتياطي، فمش ممكن فاتورة بعد الراتب تسيب رقم أخضر مطمن على الكارت. ولما الخطة تنزل تحت، الكارت بيقول ناقص كام وبيسمّي اليوم والفواتير والإجمالي اللي عملوا كده. ولما مبلغ الجمعية ميكونش في الخطة، الكارت بيسمّي الجمعية ويقول إن الخطة مفترضة إن مفيش مبلغ جاي، وبتدوس عليها تظبط شهر الدور.'),
        ChangeItem(
            Icons.straighten_rounded,
            'Every figure says what it measures',
            'The Accounts total respects your exclusions, cards report what you owe, debts say whose money it is, upcoming measures cash, zero amounts print without a sign, a plan with no end date says so, and the Home allowance is called Daily budget so it cannot be read as the safe-to-spend figure in Outlook.',
            titleAr: 'كل رقم بيقول بيقيس إيه',
            detailAr:
                'إجمالي الحسابات بيحترم المستبعد، الكروت بتقول عليك كام، الديون بتقول فلوس مين، المستحق بيقيس كاش، الأصفار بتتكتب من غير إشارة، والخطة اللي من غير تاريخ انتهاء بتقول كده، والمسموح في الهوم اسمه ميزانية اليوم فمش ممكن يتقري كرقم آمن للإنفاق بتاع Outlook.'),
        ChangeItem(Icons.straighten_rounded, 'Checked at 360 and 400',
            'Every screen above is drawn at both widths in the build, so a truncated amount or label shows up before it ships.',
            titleAr: 'اتجربت على 360 و400',
            detailAr:
                'كل شاشة فوق بتترسم بالعرضين في البيلد، فأي مبلغ أو ليبل بيتقطع بيبان قبل ما ينزل.'),
        ChangeItem(Icons.savings_outlined, "A circle's pot is in the plan",
            'The projection counted a circle\'s instalments but never the money the circle pays back on your turn, so a circle read as a permanent loss. The pot now lands as income on the turn month.',
            kind: ChangeKind.fix,
            titleAr: 'فلوس الجمعية بقت في الخطة',
            detailAr:
                'الخطة كانت بتحسب أقساط الجمعية ومش بتحسب الفلوس اللي بترجعلك في دورك، فالجمعية كانت بتبان خسارة دايمة. المبلغ بقى بينزل دخل في شهر دورك.'),
        ChangeItem(
            Icons.keyboard_rounded,
            'Typing in a split and writing a note',
            'The number pad comes back when you pick an account row in Split across accounts and the copy popup no longer lands on it; Enter makes a new line in a note and the field grows to six lines.',
            kind: ChangeKind.fix,
            titleAr: 'الكتابة في التقسيم والملاحظات',
            detailAr:
                'لوحة الأرقام بترجع لما تختار حساب في التقسيم على حسابات، وبوب-أب النسخ مش بيقع على الصف؛ وEnter بيعمل سطر جديد في الملاحظة والخانة بتكبر لستة سطور.'),
        ChangeItem(
            Icons.trending_up_rounded,
            'Figures that moved while you read them',
            'Every count-up now starts from the value it was showing, never from zero.',
            kind: ChangeKind.fix,
            titleAr: 'الأرقام بتتحرك وانت بتقرا',
            detailAr: 'كل عدّاد بقى يبدأ من الرقم اللي كان عليه، مش من الصفر.'),
        ChangeItem(
            Icons.info_outline_rounded,
            'Sentences that said the wrong thing',
            'A period with no change says so in the same window as the movement line, and the spent tile only calls the month quiet when it is.',
            kind: ChangeKind.fix,
            titleAr: 'جمل كانت بتقول حاجة غلط',
            detailAr:
                'فترة مفيهاش تغيير بتقول كده بنفس كلام سطر الحركة، وكارت المصروف بيسيب الشهر هادي بس لو هو فعلاً هادي.'),
      ],
      headlineAr: 'يوم واحد، نسخة واحدة'),
  ReleaseNotes('1.11.0.0.52', 'Tajawal', Color(0xFF00897B), [
    ChangeItem(Icons.translate_rounded, 'Arabic has its own typeface',
        "Tajawal ships inside the app. Every Arabic string, and every Arabic word you type into a field, renders in it instead of the phone's system font."),
    ChangeItem(Icons.call_split_rounded, 'A payment says which path it takes',
        'Recording a debt payment offers two labelled choices: from a tracked account, which moves that account with the debt, or cash / someone else paid, which moves only the debt.'),
    ChangeItem(Icons.auto_awesome_rounded, "What's new shows one version",
        'This screen now opens on the version you are running and its changes, instead of paging through every past release.'),
    ChangeItem(Icons.history_rounded, 'Every version in Settings',
        'Settings > Changelog lists every release as a card, newest first, with all of its changes.'),
    ChangeItem(Icons.view_list_rounded, 'Every row looks the same',
        'A transaction is drawn the same way everywhere: the ledger, an account history, a card, a calendar day and a debt. Long-press any row to select, then edit or delete.'),
    ChangeItem(Icons.receipt_long_rounded, 'Fees live inside their payment',
        'A fee is never a row of its own: it sits inside the transfer or payment that carried it, with a small tab, in every list and filter.'),
    ChangeItem(Icons.account_balance_wallet_outlined, 'Two accounts, one tab',
        'A payment split across accounts shows one faded tab naming both, with their colours blended, instead of a pill per account with amounts.'),
    ChangeItem(Icons.handshake_rounded, 'A debt opens as a page',
        'Tapping a debt opens a full screen with its details and notes, and every payment against it underneath.'),
    ChangeItem(Icons.tune_rounded, 'Fewer tools in More',
        'Wishlist, Time Deposits & Certificates and Assets left the Financial Tools list. Records you already have still count in net worth.'),
  ]),
  ReleaseNotes('1.10.4.2.50', 'Linked', Color(0xFF2E7D32), [
    ChangeItem(Icons.account_balance_wallet_rounded, 'Accounts add up',
        'An account can no longer show a balance with nothing recorded behind it: loans, savings goals and lending now count in its income, expense and transaction count, and each movement is listed in its history.'),
    ChangeItem(Icons.receipt_long_rounded, 'Fees and splits on the row',
        'A transfer fee is shown on the transfer itself instead of as its own transaction, and a payment split across two accounts names both accounts with the amount taken from each.'),
    ChangeItem(Icons.handshake_rounded, 'Lent card opens',
        'Tapping the active Lent card opens a sheet with what is paid, what is outstanding and every payment on it, instead of doing nothing.'),
    ChangeItem(Icons.account_balance_rounded, 'Net worth counts what is due',
        'Instalments still to be billed count as a liability, the hardcoded dollar figure is gone, and Snapshot History now says what it is for.'),
    ChangeItem(Icons.credit_card_rounded, 'Cards show what they hold',
        'The card deck no longer draws a second set of text under the front card, and a card with instalment plans no longer claims it has no activity.'),
    ChangeItem(Icons.insights_rounded, 'Forecast states its dates',
        'The spending forecast names the dates it projects over and can no longer print "0 days left", and the Wrapped banner names a month that has finished.'),
  ]),
  ReleaseNotes('1.10.4.1.49', 'Deep Clean', Color(0xFF2E7D32), [
    ChangeItem(Icons.savings_rounded, 'Goals count in your money',
        'Savings goals now count in net worth and total assets, and moving money in or out converts at the live rate.'),
    ChangeItem(Icons.groups_rounded, 'Gam3ya stays out of totals',
        'Gam3ya flows no longer leak into income and expense totals.'),
    ChangeItem(Icons.handshake_rounded, 'Exact lent-money deletes',
        'Deleting a lent-money record restores every account it touched, exactly.'),
    ChangeItem(Icons.fact_check_rounded, 'Fuller reconcile preview',
        'The account reconcile preview now counts loans, savings and lending too.'),
    ChangeItem(Icons.calendar_month_rounded, 'Fair budget header',
        'Budgets show monthly equivalents so a weekly allowance compares fairly with monthly spend.'),
    ChangeItem(Icons.backup_rounded, 'Safer saves and restores',
        'Transfers with fees save atomically, trash restores fee and Gam3ya links, and older backups fill in missing columns.'),
  ]),
  ReleaseNotes('1.10.4.0.48', 'Tidy Rows', Color(0xFF00897B), [
    ChangeItem(Icons.schedule_rounded, 'Debt rows match the rest',
        'Lent and borrowed rows now show the date and time above the amount, in the same place and format as every other row.'),
  ]),
  ReleaseNotes('1.10.3.2.47', 'Tidy Transfers', Color(0xFF00897B), [
    ChangeItem(Icons.swap_horiz_rounded, 'One row per transfer',
        'A transfer now shows as a single row: source to destination, the amount, and a fee badge when a fee was charged.'),
    ChangeItem(Icons.calculate_rounded, 'Calculator stays readable',
        'Long sums in the amount box stay on one line and scroll, so the last digits are never cut off.'),
    ChangeItem(Icons.schedule_rounded, 'Time on debts and loans',
        'Lent and borrowed records, repayments and loans now keep a time next to the date.'),
    ChangeItem(Icons.label_rounded, 'Coloured debt rows',
        'Account, type and status on debt and loan rows are coloured chips like the rest.'),
  ]),
  ReleaseNotes('1.10.3.1.46', 'Ledger Check', Color(0xFF2E7D32), [
    ChangeItem(Icons.backup_rounded, 'Safer partial backups',
        'Gam3ya circles, lent-money payments and split-account payments are now included when you back up or restore by group.'),
    ChangeItem(
        Icons.restore_from_trash_rounded,
        'Trash restores split payments',
        'A grouped payment paid from several accounts comes back with its account split and balances.'),
    ChangeItem(Icons.account_balance_rounded, 'Loan overpayment is blocked',
        'A loan payment larger than what is left is refused with a clear message, including when editing.'),
    ChangeItem(Icons.verified_user_rounded, 'Safer releases',
        'Builds are now checked and signed with your key only, and code checks must pass before a release.'),
  ]),
  ReleaseNotes('1.10.3.0.45', 'Settle', Color(0xFF3949AB), [
    ChangeItem(Icons.vertical_align_top_rounded, 'Softer sheets',
        'Bottom sheets rise and close with a smoother curve.'),
    ChangeItem(Icons.layers_rounded, 'Detail screens ease in',
        'Account, card, recurring, Gam3ya, certificate and net worth pages animate in.'),
    ChangeItem(Icons.inbox_outlined, 'Friendlier empty pages',
        'Empty lists show a soft badge that pops in.'),
  ]),
  ReleaseNotes('1.10.2.0.43', 'Glide', Color(0xFFD81B60), [
    ChangeItem(Icons.swap_horiz_rounded, 'Smoother screens',
        'Screens slide and fade into each other.'),
    ChangeItem(Icons.view_list_rounded, 'Lists ease in',
        'Transactions, accounts, budgets, assets, Gam3ya, wishlist and instalments animate in.'),
    ChangeItem(Icons.touch_app_rounded, 'Press feedback',
        'List cards dip slightly under your finger.'),
    ChangeItem(Icons.numbers_rounded, 'Counting totals',
        'Home widget totals count up.'),
  ]),
  ReleaseNotes('1.10.1.0.42', 'Dip', Color(0xFFEF6C00), [
    ChangeItem(Icons.touch_app_rounded, 'Press feedback',
        'Home tiles and the add button dip slightly when pressed.'),
    ChangeItem(Icons.linear_scale_rounded, 'Progress bars glide',
        'Instalment and loan bars fill in smoothly.'),
    ChangeItem(Icons.translate_rounded, 'Arabic dashboard',
        'The new Home widgets and the edit screen read in Arabic.'),
  ]),
  ReleaseNotes('1.10.0.0.41', 'Parent Link', Color(0xFF00897B), [
    ChangeItem(Icons.link_rounded, 'Saved Fawry parent link',
        'Link Fawry+ (or any paylater) to an account in Edit and it stays under it.'),
    ChangeItem(Icons.animation_rounded, 'Smoother Insights',
        'Insights sections ease in as the page opens.'),
  ]),
  ReleaseNotes('1.9.0.0.40', 'Dashboard', Color(0xFF5C6BC0), [
    ChangeItem(Icons.dashboard_customize_outlined, 'Customise Home',
        'Reorder widgets, resize them, remove them or add any from the gallery.'),
    ChangeItem(Icons.trending_up_rounded, 'New Home widgets',
        'Spent this month vs last, upcoming payments and budgets at a glance.'),
    ChangeItem(Icons.filter_alt_rounded, 'Instalments filter',
        'One tap in the filter shows only instalment payments.'),
    ChangeItem(Icons.animation_rounded, 'Count-up numbers',
        'Net worth counts up when you open Home.'),
  ]),
  ReleaseNotes('1.8.0.0.39', 'Interest', Color(0xFF26A69A), [
    ChangeItem(Icons.percent_rounded, 'Loan interest in reports',
        'Only the interest part of each loan payment counts as an expense.'),
    ChangeItem(Icons.call_received_rounded, 'Loan received row',
        'A loan you take shows in Transactions on its start date.'),
    ChangeItem(Icons.skip_next_rounded, 'Skipped counts as paid',
        'Skipped payments now fill the progress at the top.'),
    ChangeItem(Icons.add_rounded, 'One add button',
        'Borrowed and Lent share a single + with a choice.'),
    ChangeItem(Icons.animation_rounded, 'Smoother motion',
        'Cards ease in when a list opens.'),
  ]),
  ReleaseNotes('1.7.1.0.38', 'Filters', Color(0xFF7E57C2), [
    ChangeItem(Icons.filter_alt_rounded, 'Pinned Apply',
        'Apply stays at the bottom of the filter sheet while you scroll.'),
    ChangeItem(Icons.account_balance_wallet_outlined, 'Several accounts',
        'Pick more than one account in the filter.'),
    ChangeItem(Icons.savings_outlined, 'Gam3ya filter',
        'One tap shows only Gam3ya contributions.'),
  ]),
  ReleaseNotes('1.7.0.0.37', 'Icons', Color(0xFF42A5F5), [
    ChangeItem(Icons.grid_view_rounded, 'Icon browser',
        'Search 190+ icons in groups, tinted in the category colour.'),
    ChangeItem(Icons.auto_awesome_rounded, 'Smarter Auto icon',
        'Picks from the name, then the parent category, then the type. Works offline.'),
    ChangeItem(Icons.block_rounded, 'No-transaction repayments',
        'Every repayment can pick an account, or tap the barred circle to update only the debt, loan or plan. The ? explains it.'),
  ]),
  ReleaseNotes('1.6.0.0.36', 'Trash', Color(0xFFEF5350), [
    ChangeItem(Icons.delete_outline_rounded, 'Trash',
        'Deleted transactions, instalments, Gam3ya, debts, loans and accounts wait in Settings > Trash. Restore them or delete for good.'),
    ChangeItem(Icons.schedule_rounded, 'Auto-delete schedule',
        'Choose 7, 14, 30, 60 or 90 days, or turn auto-delete off.'),
    ChangeItem(Icons.auto_awesome_rounded, "This screen",
        'It shows after each update, and reopens from Settings > About.'),
  ]),
  ReleaseNotes('1.5.0.0.35', 'Commitments', Color(0xFF26A69A), [
    ChangeItem(Icons.rule_rounded, 'Reconcile card balance',
        'One tap on a card shows what changes, then fixes a stale balance. No transaction is touched.'),
    ChangeItem(Icons.event_repeat_rounded, 'Instalments on the card',
        'See what is still to be billed and the credit left after instalments. Pick any month to see what falls due.'),
    ChangeItem(Icons.bubble_chart_rounded, 'Compact account picker',
        'Accounts are small chips now, with no balances shown.'),
    ChangeItem(Icons.delete_sweep_outlined, 'Delete a plan cleanly',
        'Deleting an instalment plan can also remove the payments it already posted.'),
  ]),
  ReleaseNotes('1.4.0.0.34', 'Folders', Color(0xFFAB47BC), [
    ChangeItem(Icons.folder_rounded, 'Debt folders',
        'Group people in a folder, like Family Home with Dad and Mom. Folders are saved in backups.'),
    ChangeItem(Icons.calendar_month_rounded, 'Next statement dates',
        'When a card owes nothing it shows the next statement and due dates.'),
    ChangeItem(Icons.skip_next_rounded, 'Plain Skip confirmation',
        'Skipping uses the payment\'s own due date. No date or time to fill in.'),
    ChangeItem(Icons.person_rounded, 'Credit where it is due',
        'Settings > About now credits Mohamed Ashraf, with the original project acknowledged.'),
  ]),
  ReleaseNotes('1.3.1.0.33', 'Money in Motion', Color(0xFFFFB300), [
    ChangeItem(Icons.handshake_rounded, 'Debts & Lending hub',
        'All, Owed to me, I owe, and Loans in one place, kept out of real income and spending.'),
    ChangeItem(Icons.autorenew_rounded, 'Variable bills',
        'Mark a recurring item as "amount varies". You enter the amount when you pay. Income asks for the amount received.'),
    ChangeItem(Icons.pin_rounded, 'Thousands grouping',
        'Amounts group as you type: 12,345.50.'),
    ChangeItem(Icons.swap_horiz_rounded, 'Transfer hint',
        'Typing deposit or withdraw suggests a Transfer.'),
  ]),
  ReleaseNotes('1.3.0.0.32', 'New Look', Color(0xFF42A5F5), [
    ChangeItem(Icons.bubble_chart_outlined, 'Home bubbles',
        'Bubble size is the account\'s share of your total, with the percentage on it.'),
    ChangeItem(Icons.filter_alt_rounded, 'Advanced filters',
        'Colour dots on accounts, Min and Max EGP, a Debts & Lending group, and Balance Correction kept separate.'),
    ChangeItem(Icons.groups_rounded, 'Gam3ya, instalments, your categories',
        'Gam3ya circles, card instalment plans, and your own category scheme, all offline.'),
  ]),
];

/// Every version string the app has ever shown, mapped to the number it
/// carries now. A device that stored the old string keeps working: nothing on
/// it is rewritten, and the comparison resolves through this map, so a card he
/// dismissed stays dismissed through the renumbering.
const Map<String, String> kVersionAliases = {
  '1.0.1': '1.1.0.0.30',
  '1.1': '1.2.0.0.31',
  '1.1.1': '1.2.0.0.31',
  '1.2': '1.2.0.0.31',
  '1.2.1': '1.2.0.0.31',
  '1.3': '1.3.0.0.32',
  '1.4': '1.3.1.0.33',
  '1.5': '1.4.0.0.34',
  '1.6': '1.5.0.0.35',
  '1.7': '1.6.0.0.36',
  '1.8': '1.7.0.0.37',
  '1.8.1': '1.7.1.0.38',
  '1.9': '1.8.0.0.39',
  '1.10': '1.9.0.0.40',
  '1.10.1': '1.10.0.0.41',
  '1.10.1.0.1': '1.10.1.0.42',
  '1.10.2': '1.10.2.0.43',
  '1.10.2.0.1': '1.10.3.0.45',
  '1.10.2.1': '1.10.3.1.46',
  '1.10.3': '1.10.3.2.47',
  '1.10.3.1': '1.10.4.0.48',
  '1.10.4': '1.10.4.1.49',
  '1.10.5': '1.10.4.2.50',
  '1.10.7': '1.11.0.0.52',
  '1.10.22': '1.12.0.0.75',
  '1.10.23': '1.13.0.0.76',
  '1.10.24': '1.14.0.0.77',
  '1.10.25': '1.15.0.0.78',
  '1.10.26': '1.15.1.0.79',
  '1.10.27': '1.16.0.0.80',
  '1.10.28': '1.16.1.0.81',
  '1.11.0': '1.16.2.0.82',
  '1.12.0': '1.17.0.0.83',
  '1.13.0': '1.17.1.1.85',
};

/// The window a version belongs to: generation, phase, capability, behaviour,
/// then a zero in the fix place - so 1.8.4.1.0 and a later 1.8.4.1.2 both
/// resolve to the Mother Tongue window.
String windowKeyOf(String version) {
  final parts = version.split('.');
  if (parts.length < 5) return version;
  return '${parts[0]}.${parts[1]}.${parts[2]}.${parts[3]}';
}

/// Which day each build shipped, where the repository records it. Everything
/// that shipped on the same day is one entry, carrying that day's last
/// version number, with the builds that made it up named inside.
const Map<String, String> kShipDates = {
  '1.22.1.2.132': '2026-12-23',
  '1.22.1.2.131': '2026-12-22',
  '1.22.1.2.130': '2026-12-22',
  '1.22.1.1.129': '2026-12-22',
  '1.22.1.0.128': '2026-12-22',
  '1.22.0.3.127': '2026-12-22',
  '1.22.0.2.126': '2026-12-22',
  '1.22.0.1.125': '2026-12-22',
  '1.22.0.0.124': '2026-12-22',
  '1.21.3.0.122': '2026-12-22',
  '1.1.0.0': '2026-05-05',
  '1.2.0.0': '2026-10-03',
  '1.3.0.0': 'undated',
  '1.3.1.0': 'undated',
  '1.4.0.0': 'undated',
  '1.5.0.0': 'undated',
  '1.6.0.0': 'undated',
  '1.7.0.0': 'undated',
  '1.7.1.0': 'undated',
  '1.8.0.0': 'undated',
  '1.9.0.0': '2026-12-01',
  '1.10.0.0': '2026-12-01',
  '1.10.1.0': '2026-12-01',
  '1.10.2.0': '2026-12-01',
  '1.10.3.0': '2026-12-01',
  '1.10.3.1': '2026-12-01',
  '1.10.3.2': '2026-12-01',
  '1.10.4.0': '2026-12-01',
  '1.10.4.1': '2026-12-02',
  '1.10.4.2': '2026-12-18',
  '1.11.0.0': '2026-12-18',
  '1.12.0.0': '2026-12-18',
  '1.13.0.0': '2026-12-19',
  '1.14.0.0': '2026-12-19',
  '1.15.0.0': '2026-12-20',
  '1.15.1.0': '2026-12-20',
  '1.16.0.0': '2026-12-20',
  '1.16.1.0': '2026-12-20',
  '1.16.2.0': '2026-12-20',
  '1.17.0.0': '2026-12-20',
  '1.17.3.3': '2026-12-20',
  '1.17.3.2': '2026-12-20',
  '1.17.3.1': '2026-12-20',
  '1.17.3.0': '2026-12-20',
  '1.17.2.0': '2026-12-20',
  '1.17.1.1': '2026-12-20',
  // The run of builds that made the ledger rebuild, its glass pop-ups, the
  // rebuilt filters, the Syrian pound and the filter colour shipped as one
  // night's work: one card, named once.
  '1.19.1.0': '2026-12-21',
  '1.19.2.0': '2026-12-21',
  '1.19.3.0': '2026-12-21',
  '1.19.4.0': '2026-12-21',
  '1.19.5.0': '2026-12-21',
  '1.19.6.0': '2026-12-21',
  '1.19.7.0': '2026-12-21',
  '1.19.8.0': '2026-12-21',
  '1.19.9.0': '2026-12-21',
  '1.19.10.0': '2026-12-21',
  '1.19.11.0': '2026-12-21',
  '1.19.12.0': '2026-12-21',
  '1.19.13.0': '2026-12-21',
  '1.19.14.0': '2026-12-21',
  '1.21.2.0.121': '2026-12-22',
  '1.21.1.0.120': '2026-12-22',
  '1.21.0.0.119': '2026-12-22',
  '1.20.0.0.118': '2026-12-21',
  '1.19.16.0.117': '2026-12-21',
  '1.19.15.0.116': '2026-12-21',
  '1.19.14.1.115': '2026-12-21',
  '1.19.14.0.114': '2026-12-21',
};

/// The entry for the version the app is running, folded with the other builds
/// that shipped the same day. A build with no entry of its own falls back to
/// the newest one.
ReleaseNotes currentReleaseNotes() {
  ReleaseNotes? own;
  for (final notes in kReleaseNotes) {
    if (notes.version == kAppVersion) {
      own = notes;
      break;
    }
  }
  own ??= kReleaseNotes.first;
  return groupedReleaseNotes(own);
}

/// The name of each window, which is what the card shows: one number, one
/// name, then the list. A window is named for what it did, not for the build
/// that happened to land last in it.
const Map<String, String> kWindowNames = {
  '1.22.1.2.132': 'Glass',
  '1.22.1.2.131': 'One Figure',
  '1.22.1.2.130': 'Own Language',
  '1.22.1.1.129': 'Reachable',
  '1.22.1.0.128': 'One Rule',
  '1.22.0.3.127': 'Nothing by Hand',
  '1.1.0.0': 'Keel',
  '1.2.0.0': 'Molting',
  '1.10.4.0': 'Current',
  '1.8.0.0': 'Trellis',
  '1.10.4.1': 'Detox',
  '1.12.0.0': 'Qalam',
  '1.14.0.0': 'Chorus',
  '1.17.0.0': 'Mother Tongue',
  '1.17.3.3': 'Mother Tongue',
  '1.17.3.2': 'Mother Tongue',
  '1.17.3.1': 'Mother Tongue',
  '1.17.3.0': 'Mother Tongue',
  '1.17.2.0': 'Mother Tongue',
  '1.17.1.1': 'Mother Tongue',
  '1.19.2.0.100': 'Hearth',
  '1.19.3.0.101': 'Hearth',
  '1.19.3.0.102': 'Hearth',
  '1.19.4.0.103': 'Hearth',
  '1.19.5.0.104': 'Hearth',
  '1.19.6.0.105': 'Hearth',
  '1.19.7.0.106': 'Hearth',
  '1.19.8.0.107': 'Hearth',
  '1.19.9.0.108': 'Hearth',
  '1.19.10.0.109': 'Hearth',
  '1.19.11.0.110': 'Hearth',
  '1.19.12.0.111': 'Hearth',
  '1.19.13.0.112': 'Hearth',
  '1.19.14.0.113': 'Hearth',
  '1.22.0.2.126': 'One Set',
  '1.22.0.1.125': 'One Figure',
  '1.22.0.0.124': 'Whole Ledger',
  '1.21.3.0.122': 'The Dot Tells',
  '1.21.2.0.121': 'Half Past',
  '1.21.1.0.120': 'Every Line Holds',
  '1.21.0.0.119': 'One Line',
  '1.20.0.0.118': 'What\'s Left',
  '1.19.16.0.117': 'Own Name',
  '1.19.15.0.116': 'Small Print',
  '1.19.14.1.115': 'One Sheet',
  '1.19.14.0.114': 'Hearth',
};

/// The same names in Arabic, because the card speaks the interface language.
const Map<String, String> kWindowNamesAr = {
  '1.22.1.2.132': 'زجاج',
  '1.22.1.2.131': 'رقم واحد',
  '1.22.1.2.130': 'بلسانه',
  '1.22.1.1.129': 'الطريق',
  '1.22.1.0.128': 'قاعدة واحدة',
  '1.22.0.3.127': 'الحرس',
  '1.1.0.0': 'القاعدة',
  '1.2.0.0': 'التجدد',
  '1.10.4.0': 'التيار',
  '1.8.0.0': 'التعريشة',
  '1.10.4.1': 'التنقية',
  '1.12.0.0': 'القلم',
  '1.14.0.0': 'الجوقة',
  '1.17.0.0': 'اللغة الأم',
  '1.17.3.3': 'اللغة الأم',
  '1.17.3.2': 'اللغة الأم',
  '1.17.3.1': 'اللغة الأم',
  '1.17.3.0': 'اللغة الأم',
  '1.17.2.0': 'اللغة الأم',
  '1.17.1.1': 'اللغة الأم',
  '1.19.2.0.100': 'هيرث',
  '1.19.3.0.101': 'هيرث',
  '1.19.3.0.102': 'هيرث',
  '1.19.4.0.103': 'هيرث',
  '1.19.5.0.104': 'هيرث',
  '1.19.6.0.105': 'هيرث',
  '1.19.7.0.106': 'هيرث',
  '1.19.8.0.107': 'هيرث',
  '1.19.9.0.108': 'هيرث',
  '1.19.10.0.109': 'هيرث',
  '1.19.11.0.110': 'هيرث',
  '1.19.12.0.111': 'هيرث',
  '1.19.13.0.112': 'هيرث',
  '1.19.14.0.113': 'هيرث',
  '1.22.0.2.126': 'أرقام موحّدة',
  '1.22.0.1.125': 'شكل واحد',
  '1.22.0.0.124': 'دفتر كامل',
  '1.21.3.0.122': 'النقطة بتقول',
  '1.21.2.0.121': 'ونص',
  '1.21.1.0.120': 'كل سطر ماسك',
  '1.21.0.0.119': 'سطر واحد',
  '1.20.0.0.118': 'اللي فاضل',
  '1.19.16.0.117': 'اسمه',
  '1.19.15.0.116': 'الخط الصغير',
  '1.19.14.1.115': 'شيت واحد',
  '1.19.14.0.114': 'هيرث',
};

/// Every build that shipped the same day as [entry], folded into one entry
/// that carries the day's last version number. A build with no recorded date
/// stands on its own, because inventing a day would be worse than a lone card.
/// The notes for a version, in the language the app is running, so an Arabic
/// screen never prints an English release body. Null when this build has no
/// entry for that version, and then the release's own body is used.
String? localizedUpdateNotes(String version, bool isAr) {
  for (final n in kReleaseNotes) {
    if (n.version != version) continue;
    final lines = <String>[];
    for (final it in n.items) {
      final title = isAr && it.titleAr != null ? it.titleAr! : it.title;
      final detail = isAr && it.detailAr != null ? it.detailAr! : it.detail;
      lines.add('• $title\n$detail');
    }
    return lines.join('\n\n');
  }
  return null;
}

/// The history as the Changelog screen shows it: one card per shipped day,
/// not one per build. A night's work is one card.
List<ReleaseNotes> changelogCards() {
  // One card per release, not per build. Every build that carried the same
  // release name is one card, printed under the highest version in that train,
  // holding the union of what its builds did. A build in the middle of a train
  // gets no card of its own: its work already sits inside the next one.
  final names = <String>[];
  final trains = <String, List<ReleaseNotes>>{};
  for (final n in kReleaseNotes) {
    trains.putIfAbsent(n.headline, () {
      names.add(n.headline);
      return <ReleaseNotes>[];
    }).add(n);
  }

  final out = <ReleaseNotes>[];
  for (final name in names) {
    final builds = trains[name]!; // newest first, as the list is
    final head = builds.first;
    // A line belongs to the build where it first landed. Walk the train from
    // its oldest build up to learn that, then print the card newest first with
    // each line appearing once, under that build's position in the list.
    final firstSeen = <String, int>{};
    for (var i = builds.length - 1; i >= 0; i--) {
      for (final it in builds[i].items) {
        firstSeen.putIfAbsent(it.title.trim().toLowerCase(), () => i);
      }
    }
    final items = <ChangeItem>[];
    for (var i = 0; i < builds.length; i++) {
      for (final it in builds[i].items) {
        if (firstSeen[it.title.trim().toLowerCase()] == i) items.add(it);
      }
    }
    out.add(ReleaseNotes(head.version, name, head.color, items,
        headlineAr: head.headlineAr));
  }

  // A line written again by a later release stays where it first landed. The
  // cards are newest first, so the walk goes from the oldest card up.
  final claimed = <String>{};
  final kept = <ReleaseNotes>[];
  for (final card in out.reversed) {
    final items = <ChangeItem>[];
    for (final it in card.items) {
      if (claimed.add(it.title.trim().toLowerCase())) items.add(it);
    }
    kept.add(ReleaseNotes(card.version, card.headline, card.color, items,
        headlineAr: card.headlineAr));
  }
  return kept.reversed.toList();
}

ReleaseNotes groupedReleaseNotes(ReleaseNotes entry) {
  final version = kVersionAliases[entry.version] ?? entry.version;
  final window = windowKeyOf(version);
  final day = kShipDates[window];
  if (day == null) return entry;
  final sameDay = kReleaseNotes
      .where((n) =>
          kShipDates[windowKeyOf(kVersionAliases[n.version] ?? n.version)] ==
          day)
      .toList();
  if (sameDay.length <= 1) return entry;
  final heading = sameDay.first; // the list is newest first
  final items = <ChangeItem>[];
  for (final n in sameDay) {
    items.addAll(n.items);
  }
  // One list, under the day's number, with nothing marking where one build
  // ended and the next began. Where a later build restates what an earlier one
  // did, the earlier line is dropped: the card keeps the later state, once.
  final seen = <String>{};
  final merged = <ChangeItem>[];
  for (final it in items) {
    if (kRestatedByALaterBuild.contains(it.title)) continue;
    if (!seen.add(it.title.toLowerCase())) continue;
    merged.add(it);
  }
  return ReleaseNotes(
    heading.version,
    kWindowNames[heading.version] ?? heading.headline,
    heading.color,
    merged,
    headlineAr: kWindowNamesAr[heading.version] ?? heading.headlineAr,
  );
}

/// Lines an earlier build in the same window wrote that a later build states
/// again. The card shows the later one; the repository's changelog keeps both.
const Set<String> kRestatedByALaterBuild = {
  'One build, one number',
  'The entry flow is drawn in Ember',
  'The form became rows',
  'Keypad and Save in the same hand',
  'A category can have two names',
  'The accounts section lines up',
  'The date reads as one phrase',
};

const String kSignature = 'Built by Mohamed Ashraf';

/// The version whose card he chose not to see again. It holds the version
/// alone, not the build, so a new build of the same version keeps the card
/// away and the next version brings it back without any migration.
const String _prefKey = 'whats_new_silenced_version';

/// The card keeps appearing on every open until he says "do not show again"
/// on it. Opening the card, reading it and closing it changes nothing: only
/// that control silences it, and only for this version.
Future<void> maybeShowWhatsNew(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  // The baseline, written before anything can return early. A fresh install, a
  // silenced version and a card that never drew all move the mark here, so the
  // next card can never cover two versions of notes at once.
  await recordLaunch(prefs, version: kAppVersion, build: kAppBuild);
  final silenced = prefs.getString(_prefKey);
  if (silenced == kAppVersion) return;
  if (!context.mounted) return;
  final app = context.read<AppProvider>();
  // A fresh install (no data yet) records nothing and shows nothing: there is
  // no earlier version to report changes against.
  final existingInstall =
      prefs.getBool('whats_new_installed') == true || app.accounts.isNotEmpty;
  await prefs.setBool('whats_new_installed', true);
  if (!existingInstall || !context.mounted) return;
  await showWhatsNew(context);
}

/// His "do not show again": the card stops appearing until the next version.
Future<void> silenceWhatsNewForThisVersion() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefKey, kAppVersion);
}

Future<void> showWhatsNew(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, __, ___) => const WhatsNewScreen(),
    transitionsBuilder: (_, anim, __, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  ));
}

class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final notes = currentReleaseNotes();
    final accent = notes.color;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 8, 0),
            child: Row(children: [
              const Expanded(
                child: Text("What's new",
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              // Closing the card leaves it armed: it comes back on the next
              // open. Only this control silences it, and only for this
              // version.
              IconButton(
                key: const Key('whatsNewSilence'),
                tooltip: "Don't show again",
                icon: const Icon(Icons.visibility_off_outlined),
                onPressed: () async {
                  await silenceWhatsNewForThisVersion();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
              IconButton(
                key: const Key('whatsNewClose'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: ReleaseCard(notes: notes, active: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(kSignature,
                key: const Key('whatsNewSignature'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w800,
                    color: cs.primary)),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text('Based on Expensy by Mina Android, GPL-3.0',
                style: TextStyle(fontSize: 11, color: Colors.white38)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('whatsNewDone'),
                style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextButton.icon(
              key: const Key('whatsNewTour'),
              icon: const Icon(Icons.explore_rounded),
              label: const Text('Take a quick tour (optional)'),
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const WhatsNewTour()));
              },
            ),
          ),
        ]),
      ),
    );
  }
}

/// One release as a card: version chip, the release name, and one row per
/// change that opens to its longer explanation. Shared by the What's new sheet
/// and the Changelog screen so both read the same way.
class ReleaseCard extends StatefulWidget {
  final ReleaseNotes notes;
  final bool active;
  const ReleaseCard({super.key, required this.notes, required this.active});
  @override
  State<ReleaseCard> createState() => _ReleaseCardState();
}

class _ReleaseCardState extends State<ReleaseCard> {
  int? _open;

  /// Sections he closed with a tap. Deliberately not persisted and not a
  /// preference: every time the card opens, all four are open again. A card
  /// that reopens with its own content shut is a card that hides itself.
  final Set<ChangeKind> _closed = <ChangeKind>{};

  static const Map<ChangeKind, String> _kindEn = {
    ChangeKind.feature: 'New',
    ChangeKind.change: 'Changed',
    ChangeKind.fix: 'Fixed',
    ChangeKind.improved: 'Improved',
  };
  static const Map<ChangeKind, String> _kindAr = {
    ChangeKind.feature: 'جديد',
    ChangeKind.change: 'اتغير',
    ChangeKind.fix: 'اتصلح',
    ChangeKind.improved: 'اتحسن',
  };

  @override
  Widget build(BuildContext context) {
    final n = widget.notes;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final kindLabel = isAr ? _kindAr : _kindEn;
    final headline = isAr && n.headlineAr != null ? n.headlineAr! : n.headline;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          // A light sweep, not a reading direction: physical in both languages.
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [n.color.withValues(alpha: 0.35), const Color(0xFF0B0B0B)],
        ),
        border: Border.all(color: n.color.withValues(alpha: 0.55)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
              color: n.color, borderRadius: BorderRadius.circular(20)),
          child: Text('v${n.version}',
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 12),
        Text(headline,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        // Four sections in his order: New, Changed, Fixed, Improved. An entry
        // that fits none of them is not written, and a section with nothing in
        // it prints no heading. Improved lives here only - it is not a level on
        // the ladder.
        for (final kind in ChangeKind.values)
          if (n.items.any((it) => it.kind == kind)) ...[
            // The whole header row is the tap target, and it carries the count
            // so a closed section still says how much it holds.
            _sectionHeader(n, kind, kindLabel[kind]!, isAr: isAr),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _closed.contains(kind)
                  ? const SizedBox(width: double.infinity)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < n.items.length; i++)
                          if (n.items[i].kind == kind) _item(n, i, isAr: isAr),
                      ],
                    ),
            ),
          ],
      ]),
    );
  }

  Widget _sectionHeader(
    ReleaseNotes n,
    ChangeKind kind,
    String label, {
    required bool isAr,
  }) {
    final count = n.items.where((it) => it.kind == kind).length;
    final open = !_closed.contains(kind);
    return InkWell(
      key: Key('whatsNewSection_${kind.name}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() {
        if (!_closed.remove(kind)) _closed.add(kind);
      }),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: n.color.withValues(alpha: 0.95)),
            ),
            const SizedBox(width: 6),
            Text(
              Numerals.count(count),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: n.color.withValues(alpha: 0.6)),
            ),
            const Spacer(),
            // The chevron sits on the reading edge: the row follows the
            // direction of the text, so it lands on the right in English and on
            // the left in Arabic without a special case.
            AnimatedRotation(
              turns: open ? 0 : -0.25,
              duration: const Duration(milliseconds: 160),
              child: Icon(Icons.expand_more_rounded,
                  size: 18, color: n.color.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(ReleaseNotes n, int i, {required bool isAr}) {
    final it = n.items[i];
    final title = isAr && it.titleAr != null ? it.titleAr! : it.title;
    final detail = isAr && it.detailAr != null ? it.detailAr! : it.detail;
    final open = _open == i;
    return TweenAnimationBuilder<double>(
      key: ValueKey('${n.version}_$i${widget.active}'),
      tween: Tween(begin: 0, end: widget.active ? 1 : 0),
      duration: Duration(milliseconds: 350 + i * 120),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, (1 - t) * 24), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            key: Key('change_${n.version}_$i'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _open = open ? null : i),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: n.color.withValues(alpha: 0.2),
                            shape: BoxShape.circle),
                        child: Icon(it.icon, size: 19, color: n.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                fontSize: 14.5, fontWeight: FontWeight.w700)),
                      ),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more_rounded,
                            color: Colors.white54),
                      ),
                    ]),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 220),
                      crossFadeState: open
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox(width: double.infinity),
                      secondChild: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(48, 8, 4, 2),
                        child: Text(detail,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: Colors.white70)),
                      ),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TourStep {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final Widget Function()? open;
  const _TourStep(this.icon, this.title, this.body, [this.action, this.open]);
}

/// Optional, skippable walkthrough of the screens that changed. Each step can
/// open the real screen; Skip is on every step.
class WhatsNewTour extends StatefulWidget {
  const WhatsNewTour({super.key});
  @override
  State<WhatsNewTour> createState() => _WhatsNewTourState();
}

class _WhatsNewTourState extends State<WhatsNewTour> {
  int _i = 0;
  static final List<_TourStep> _steps = [
    _TourStep(Icons.bubble_chart_rounded, 'Home bubbles',
        'Each bubble is an account. Bigger means a bigger share of your total, and the percentage is on it. Tap one to open it.'),
    _TourStep(
        Icons.handshake_rounded,
        'Debts & Lending',
        'One hub with tabs: All, Owed to me, I owe, Loans. Put people in folders like Family Home.',
        'Open Debts & Lending',
        () => const DebtsLoansScreen()),
    _TourStep(
        Icons.credit_card_rounded,
        'Cards',
        'Open a card to see statement and due dates, instalments by month, and Reconcile balance if a balance drifts.',
        'Open Accounts',
        () => const AccountsScreen()),
    _TourStep(
        Icons.filter_alt_rounded,
        'Filters',
        'On Transactions, the filter button has account and debt chips with colour dots, Min and Max EGP, and a separate Adjustments section.',
        'Open Transactions',
        () => const TransactionsScreen()),
    _TourStep(Icons.auto_awesome_rounded, 'Come back any time',
        "Settings > About > What's new reopens this one, and Settings > Changelog holds every past version."),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final st = _steps[_i];
    final last = _i == _steps.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              Text('Step ${_i + 1} of ${_steps.length}',
                  style: const TextStyle(color: Colors.white60)),
              const Spacer(),
              TextButton(
                key: const Key('tourSkip'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Skip'),
              ),
            ]),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                      position:
                          Tween(begin: const Offset(0.08, 0), end: Offset.zero)
                              .animate(a),
                      child: c),
                ),
                child: Column(
                  key: ValueKey(_i),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.18),
                          shape: BoxShape.circle),
                      child: Icon(st.icon, size: 46, color: cs.primary),
                    ),
                    const SizedBox(height: 24),
                    Text(st.title,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Text(st.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15, height: 1.45, color: Colors.white70)),
                    if (st.open != null) ...[
                      const SizedBox(height: 20),
                      OutlinedButton(
                        key: Key('tourOpen$_i'),
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => st.open!())),
                        child: Text(st.action ?? 'Open'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('tourNext'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () {
                  if (last) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() => _i++);
                  }
                },
                child: Text(last ? 'Finish' : 'Next'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
