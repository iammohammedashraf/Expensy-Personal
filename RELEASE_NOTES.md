<!--
Each section below is the body of one release. A section carries both languages:
English first, then a line holding only an HTML comment whose text is ar, then
the Arabic half. The release page on GitHub draws the two halves one after the
other and hides the marker; the app's update card shows the half the screen can
read, and an Arabic screen shows nothing rather than an English body mangled by
the direction.
-->

## Qirsh 1.22.2.1.135 "One Ledger"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Your ledger can come in from Cashew now, and it cannot come in twice. The import reads Cashew's own data file or its CSV, puts every line in front of you before anything is filed, and stamps what it writes, so a second run of the same file knows it has seen those rows.

**New**

- **The import.** Pick Cashew's data file or its CSV. Accounts that already exist are matched by name, new ones are listed as new, and every line lands on one review screen with its account, category, date and amount. Nothing is written until Import is pressed.
- **The lines you are unsure about are yours.** The screen separates what it matched, what needs your call and what it left out, and a category you pick once applies to the whole selection.
- **Bulk edit.** Category, account, direction, date and time, amount, description, note and currency, applied to the selection: the same surface a single row gets, because a bulk edit is only worth having if it can do what the row can.
- **Transfers stay one movement.** Cashew's own link pairs the two halves, so a transfer does not read as an expense and an income that never met.
- **A balance edit is a correction.** Cashew's balance lines arrive as correction rows of the shape the app writes when you change a balance by hand, so they show in the account's history and deleting one is the undo.
- **It cannot double.** Every import is a batch, and every row carries the batch's stamp and a fingerprint. Run the same file twice and the app offers to replace the batch it already wrote or to cancel; it will not add a second copy of anything.
- **The first import is adopted, not re-imported.** Rows from build 131, written before batches existed, are recognised by account, date, amount and direction, and stamped in place: no value is touched and no row is added.
- **The hub reads as one row per tool.** More's nine tools are short rows now: an icon, the name and the one number that matters, two to a row at half the height they were. Circles count circles, plans count open plans, and Analysis says the period it opens on.
- **Instalments say what is left and when they end.** The month's figure carries the whole picture beside it, what is still to be paid across every plan, and each card says what is left of what its plans started at and the month of the last payment. A card with nothing open shows no line at all.
- **Removing a batch keeps your edits.** A row you have changed since it came in stays, loses its stamp, and the app tells you how many it kept.

**Fixed**

- **The card page has one available figure.** The top figure was the statement's own available, which left out what the running plans will still take, while a row underneath showed the true one, so the same card offered two answers. The top figure is what he can still spend now - the limit less the statement, the unbilled and what the plans will still take, floored at zero - and the still-to-be-billed amount explains it in the sentence under it instead of competing with it.
- **The instalments title sits on the block's axis.** The title was centred on the space left between the back arrow and the far edge, so the month, the figure and the plan count sat on an axis of their own. Both are on the screen's axis now, and a long title truncates evenly on both sides.
- **Arabic stops borrowing the English code.** The settings chip said EGP while every figure on the same screen said ج.م; it says ج.م now. The instalments remaining line no longer puts a nominative count after a preposition, so "فاضل ٢٨,٥٠٠.٠٠ ج.م · خطتان" reads in every plural form the language has.
- **The Past band follows an edit.** It reloaded on how many rows the ledger held, so an amount edited in place, a split changed, a category renamed or exchange rates arriving after the first paint left it on the old figures while the Trends sheet was already right. It reloads on the rows themselves now, which is the test the sheet always used.

<!-- ar -->

## قرش 1.22.2.1.135 «دفتر واحد»

بناء أندرويد شخصي (arm64 release APK). بيتثبّت فوق اللي قبله وبيحافظ على بياناتك. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, والحق الأصلي محفوظ.

دفترك بقى يقدر يدخل من كاشيو، وما ينفعش يدخل مرتين. الاستيراد بيقرا ملف بيانات كاشيو نفسه أو الـ CSV بتاعه، وبيحط كل سطر قدامك قبل ما يتسجل أي حاجة، وبيختم اللي بيكتبه، فلو شغّلت نفس الملف تاني التطبيق عارف إنه شاف السطور دي.

**جديد**

- **الاستيراد.** اختار ملف بيانات كاشيو أو الـ CSV. الحسابات الموجودة بتتطابق بالاسم، والجديدة بتتكتب جديدة، وكل سطر بيوصل على شاشة مراجعة واحدة بحسابه وتصنيفه وتاريخه ومبلغه. ومفيش حاجة بتتكتب قبل ما تدوس استيراد.
- **السطور اللي مش متأكد منها بتبقى لك.** الشاشة بتفصل المطابق، واللي محتاج قرارك، واللي اتستبعد، وتصنيف بتختاره مرة بيتطبق على التحديد كله.
- **تعديل جماعي.** التصنيف، والحساب، والنوع، والتاريخ والوقت، والمبلغ، والوصف، والملاحظة، والعملة، بيتطبقوا على التحديد: نفس السطح اللي السطر الواحد بياخده، لأن التعديل الجماعي ما يستاهلش إلا لو بيعمل اللي السطر بيعمله.
- **التحويلات فضلت حركة واحدة.** رابط كاشيو نفسه بيزوّج الرجلين، فالتحويل ما بقاش يتقرا مصروف ودخل ما اتقابلوش.
- **تعديل الرصيد بقى تصحيح.** سطور رصيد كاشيو بتيجي تصحيحات بنفس شكل اللي التطبيق بيكتبه لما تغيّر رصيد بإيدك، فبتظهر في سجل الحساب ومسحها هو التراجع.
- **ما ينفعش يتضاعف.** كل استيراد بقى دفعة، وكل سطر شايل ختم الدفعة وبصمة. شغّل نفس الملف تاني والتطبيق بيقولك تستبدل الدفعة اللي اتكتبت أو تلغي؛ وما بيضيفش نسخة تانية من أي حاجة.
- **أول استيراد بيتبنّى، مش بيتستورد تاني.** سطور بناء 131، اللي اتكتبت قبل ما الدفعات توجد، بتتعرف بالحساب والتاريخ والمبلغ والاتجاه، وبتتختم في مكانها: مفيش قيمة بتتلمس ومفيش سطر بيتضاف.
- **المزيد بقى سطر واحد لكل أداة.** أدوات المزيد التسعة بقت سطور قصيرة: أيقونة والاسم والرقم الوحيد اللي يهم، اتنين في السطر بنص الطول اللي كانوا عليه. الجمعيات بتعد الجمعيات، والخطط بتعد الخطط المفتوحة، والتحليل بيقول الفترة اللي بيفتح عليها.
- **التقسيط بقى بيقول فاضل إيه وبيخلص إمتى.** رقم الشهر بقى جنبه الصورة الكاملة، اللي لسه متبقي على كل الخطط، وكل بطاقة بتقول فاضل إيه من اللي خططها بدأت بيه وشهر آخر قسط. والبطاقة اللي مفيش عليها حاجة مفتوحة مابتعرضش سطر خالص.
- **مسح الدفعة بيحافظ على تعديلاتك.** السطر اللي غيّرته بعد ما دخل بيفضل، وبيشيل ختمه، والتطبيق بيقولك حافظ على كام سطر.

**اللي اتصلّح**

- **صفحة البطاقة بقى لها رقم متاح واحد.** الرقم اللي فوق كان المتاح بتاع الكشف، اللي مابيحسبش اللي الخطط الجارية لسه هتاخده، والسطر اللي تحته كان بيوري الرقم الصح، فالبطاقة الواحدة كانت بتدي إجابتين. الرقم اللي فوق بقى الفلوس اللي يقدر يصرفها دلوقتي - الحد ناقص الكشف وغير المفوتر واللي الخطط لسه هتاخده، وأرضية على صفر - والمبلغ اللي لسه هيتفوتر بيشرحه في الجملة اللي تحته بدل ما ينافسه.
- **عنوان التقسيط بقى على محور البلوك.** العنوان كان متوسّط في المساحة اللي بين سهم الرجوع والطرف التاني، فالشهر والرقم وعدد الخطط كانوا على محور تاني. الاتنين بقوا على محور الشاشة، والعنوان الطويل بيتقص من الناحيتين بالتساوي.
- **العربي بقى ما بيستلفش كود العملة من الإنجليزي.** شيب الإعدادات كان بيقول EGP وكل رقم على نفس الشاشة بيقول ج.م؛ بقى بيقول ج.م. وسطر المتبقي في التقسيط ما بقاش يحط عدد مرفوع بعد حرف جر، فـ«فاضل ٢٨,٥٠٠.٠٠ ج.م · خطتان» بيتقرا صح مع كل صيغ الجمع.
- **شريط اللي فات بقى يتابع التعديل.** كان بيعيد التحميل على عدد السطور، فتعديل مبلغ في مكانه، أو تغيير تقسيمة، أو إعادة تسمية تصنيف، أو أسعار صرف بتوصل بعد أول رسم، كانت بتسيبه على الأرقام القديمة وشيت الاتجاهات أصلاً صح. بقى بيعيد التحميل على السطور نفسها، وهو الاختبار اللي الشيت كان بيستخدمه من الأول.

## Qirsh 1.22.2.0.134 "One Door"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

The screens that each answered a piece of where you stand are one screen now, and the settings that were behind a gear are rows on the page you already open. Position opens on three bands: what is safe to spend now, what is coming in the next thirty days, and what the period did. Trends, the net-worth figure and the calendar's forward list are rows and sheets inside it instead of screens of their own. More carries the whole settings body under its tools, four sections with the three chips on top. The round's own reason: every figure on Position opens the rows behind it, and the thirty-day total says what it is made of.

**New**

- **A fourth tab.** Position sits in the bar between Transactions and More, and it is where the app answers where you stand.
- **Position, in three bands.** Now: safe to spend with the two lines that explain it, the shortfall when the plan goes under, net worth as a row and the reserve. Next: what is due in thirty days with its parts, the next five dues and the next three months. Past: the period's spending and income, the change against the window before it, the biggest expense and the top six categories, each opening its own rows, and a row into the full analysis.
- **The thirty-day total says its parts.** Bills, instalments, loans and what he owes people, four parts that sum to the headline. Every line it counted before is in one of the four and savings goals stay outside it, so the headline figure does not move.
- **Five sheets.** Safe to spend's arithmetic, with every committed amount and its date, the reserve, the lowest point and the circles the plan leaves out; Worth, with a door on every row and add-an-asset; the forward list, from the thirty-day total; a month's projection, itemized; and a day, with the lines due and the transactions recorded. A row that names an object opens it, and a row that only names a figure does not pretend to.
- **A month grid.** One cell per day, a dot on every day something is due, today outlined, and a cell opens that day's sheet. The week starts on Saturday.
- **Every figure opens its rows.** Spent opens the transactions list on the period's expenses and income on its income. The list shows the period as a chip under the header with a clear, because a filter the reader cannot see is a filter they will read as missing money, and it counts as one active filter so the badge agrees with the list. The filter sheet gains a period row beside the amount range: both ends picked together, an any-period state when nothing is set, a clear, and a place in the active-filter strip and in reset-all.
- **Trends is a sheet in Position.** Analysis goes from four tabs to three: this month, year by year, Wrapped. The Trends body is the same widget on the same engine, hosted by the Past band, so nothing is recomputed and no money code moved. The tile on Home that opened Trends opens the Past band.

**Changed**

- **More is one door.** The gear, the "N tools" subtitle, the net-worth hero and the Settings card are gone from More; its four sections are one grid under Tools, and the three cards whose rows now live in Settings are gone from it. The settings body is drawn by More and nowhere else, so no tree can hold two settings screens.
- **The settings body is four sections, with the three chips on top.** Theme, language and currency jump to their row, then Display, Transactions, Data & backup and About. Haptics moves into Display, currency and categories into Transactions, the display name into About, and trash into Data beside the new backup and export rows and a count line. Out: the dynamic-colour switch, the What's new row and the developer dialog. The privacy row is a line under About instead of a row with no action.
- **The net-worth doors lead to the composition.** Home's net-worth card, the net-worth history tile and the net-worth shortcut inside Accounts open the Position screen with the Worth sheet already up. More drops the outlook, net worth and calendar cards, because their doors are in the tab now.

**Fixed**

- **The Cashew import button speaks the screen's language.** It was a hardcoded English label in an otherwise localised screen, so an Arabic phone showed it in English.
- **The band labels keep their joins in Arabic.** The letter-spacing that makes NOW and NEXT read as labels pulled the Arabic word apart, so it is off in Arabic, as it is on the account group headers.

<!-- ar -->

## قرش 1.22.2.0.134 «باب واحد»

بناء أندرويد شخصي (arm64 release APK). بيتثبّت فوق اللي قبله وبيحافظ على بياناتك. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, والحق الأصلي محفوظ.

الشاشات اللي كل واحدة كانت بترد على حتة من «أنا واقف فين» بقت شاشة واحدة، والإعدادات اللي كانت ورا جير بقت سطور في الصفحة اللي بتفتحها أصلاً. المركز بيفتح على تلات شرايط: اللي آمن تصرفه دلوقتي، واللي جاي في التلاتين يوم، واللي الفترة عملته. والاتجاهات ورقم صافي الثروة وقايمة الالتزامات الجاية بقت سطور وشيتات جواه بدل شاشات لوحدها. والمزيد شايل جسم الإعدادات كله تحت أدواته، أربع أقسام والتلات شرائح فوق. وسبب الجولة نفسه: كل رقم في المركز بيفتح السطور اللي وراه، وإجمالي التلاتين يوم بقى بيقول مكوّناته.

**جديد**

- **تاب رابع.** المركز قعد في الشريط بين المعاملات والمزيد، وهو مكان إجابة التطبيق عن «أنا واقف فين».
- **المركز، على تلات شرايط.** دلوقتي: الآمن للصرف بالسطرين اللي بيشرحوه، والعجز لما الخطة تنزل تحت، وصافي الثروة كسطر، والاحتياطي. الجاي: اللي مستحق في تلاتين يوم بمكوّناته، وخمس استحقاقات جاية، وتلات شهور جاية. اللي فات: صرف الفترة ودخلها، والتغيّر مقابل الفترة اللي قبلها، وأكبر مصروف، وأكبر ست فئات، كل واحد بيفتح سطوره، وسطر للتحليل الكامل.
- **إجمالي التلاتين يوم بقى بيقول مكوّناته.** فواتير، وأقساط، وقروض، واللي هو مدين بيه لناس: أربع حتت مجموعهم هو العنوان. وكل سطر كان داخل فيه موجود في واحدة من الأربعة، ومدخرات الأهداف فضلت برّه، فالعنوان ما اتحركش.
- **خمس شيتات.** حساب الآمن للصرف، وكل مبلغ محجوز بتاريخه، والاحتياطي، وأوطى نقطة، والدواير اللي الخطة بتستبعدها؛ والثروة، وعلى كل سطر باب وزرار إضافة أصل؛ وقايمة الالتزامات الجاية، من إجمالي التلاتين يوم؛ وتوقّع شهر، مفصّل؛ ويوم، بالسطور المستحقة والمعاملات المسجّلة. والسطر اللي بيسّمّي حاجة بيفتحها، والسطر اللي بيسّمّي رقم بس ما بيدّعيش.
- **شبكة الشهر.** خانة لكل يوم، ونقطة على كل يوم عليه حاجة مستحقة، والنهاردة متحوّط، والخانة بتفتح شيت اليوم. والأسبوع بيبدأ السبت.
- **كل رقم بيفتح سطوره.** المصروف بيفتح قايمة المعاملات على مصاريف الفترة، والدخل على دخلها. والقايمة بتوري الفترة كشريحة تحت الهيدر بزرار مسح، لأن فلتر القاري مش شايفه بيقراه فلتر ناقص فلوس، وبيتحسب كفلتر واحد شغّال فالشريحة تتفق مع القايمة. وشيت الفلتر بقى فيه سطر فترة جنب مدى المبلغ: الطرفين بيتختاروا مع بعض، وحالة «أي فترة» لما مفيش حاجة، ومسح، ومكان في شريط الفلاتر الشغّالة وفي مسح الكل.
- **الاتجاهات بقت شيت في المركز.** التحليل بقى تلات تابات بدل أربعة: الشهر ده، سنة بسنة، والتغليف. وجسم الاتجاهات هو نفس الويدجت على نفس المحرك، مضيفه شريط اللي فات، فمفيش حاجة بتتحسب تاني ومفيش كود فلوس اتحرك. والبلاطة في الرئيسية اللي كانت بتفتح الاتجاهات بقت بتفتح شريط اللي فات.

**اللي اتغيّر**

- **المزيد بقى باب واحد.** الجير، وسطر «N أدوات»، وهيرو صافي الثروة، وكارت الإعدادات اتشالوا من المزيد؛ أقسامه الأربعة بقوا شبكة واحدة تحت الأدوات، والتلات كروت اللي سطورهم بقت في الإعدادات اتشالوا منه. وجسم الإعدادات بيترسم في المزيد وبس، فمفيش شجرة بتحمل شاشتين إعدادات.
- **جسم الإعدادات أربع أقسام، والتلات شرائح فوق.** الثيم واللغة والعملة بينطّوا لسطرهم، وبعدهم العرض، والمعاملات، والبيانات والنسخ الاحتياطي، وحول. الاهتزاز راح للعرض، والعملة والفئات راحوا للمعاملات، واسمك راح لحول، وسلة المهملات راحت للبيانات جنب سطور الباك اب والتصدير الجديدة وسطر عدّ. وخرج: سويتش اللون الديناميكي، وسطر «الجديد في»، ونافذة المطوّر. وسطر الخصوصية بقى سطر تحت حول بدل سطر من غير فعل.
- **أبواب صافي الثروة بقت بتوصل للتكوين.** كارت صافي الثروة في الرئيسية، وبلاطة تاريخه، والاختصار جوه الحسابات، بيفتحوا شاشة المركز وشيت الثروة مفتوح. والمزيد شال كروت النظرة المستقبلية وصافي الثروة والتقويم، لأن أبوابهم بقت في التاب.

**اللي اتصلّح**

- **زرار استيراد كاشيو بقى بلغة الشاشة.** كان ليبل إنجليزي مكتوب في شاشة متعرّبة بالكامل، فالموبايل العربي كان بيوريه بالإنجليزي.
- **عناوين الشرايط بقت محافظة على وصلاتها في العربي.** المسافة بين الحروف اللي بتخلي NOW وNEXT يتقروا كعنوان كانت بتفك الكلمة العربي، فاتشالت من العربي زي ما اتشالت من عناوين مجموعات الحسابات.

## Qirsh 1.22.1.3.133 "Counted Once"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Three things you reported this morning, fixed. The duplicate warning fired on payments that only shared an amount, the account page's Money in / out chip found nothing while the line above it counted thousands, and a hand edit to a balance never reached the account's own history. The thread through them: the app was adding up rows without asking whether a row was already part of another one, or whether two rows were the same payment.

**Fixed**

- **The duplicate warning means it.** It fired on any two payments that cost the same, whatever they were for, and the dialog then listed three lines that said only the amount and the date. It compares the account, the card the money left on, the amount in its own currency, the direction, two calendar days and the words now. Two coffees on consecutive days are not one payment any more, and a payment made on a debit card is caught when it is entered twice instead of never being caught at all. Each row in the dialog carries the words, the category, the account when it is not the one you are saving on, and the time.
- **Money in / out finds them.** A transfer carries its own category, so the chip matched nothing while the summary above it counted 3,831.50 of transfers. The four chips cover everything exactly once, and each day header carries what that day did to the account, signed, so a day of spending and a day of moving money read without adding the rows up by hand.
- **A transfer counts once.** That 3,831.50 was the same money counted twice: a transfer onto a card that belongs to the account puts both legs on that account. One figure per transfer now, signed, summed by its group.
- **A hand edit is in the history, and names its entry.** A manual balance edit and a reconcile both write one row and name the transaction they wrote, so the row opens it, the chevron only appears when there is something to open, and deleting the correction is the undo. Gold repricing writes none. The period line stops calling a balance change income: money in and out come from transactions, and loans landing, savings contributions and corrections are their own figure, Balance changes.
- **The card page has a name for each figure.** What the issuer still allows is Credit available, and Available is what is left after the instalments, on the card page, the cards header and the account pickers. A card that owes nothing says when the next statement is instead of counting down to a payment that does not exist, and the instalments tile names the month it shows.

<!-- ar -->

## قرش 1.22.1.3.133 «مرة واحدة»

بناء أندرويد شخصي (arm64 release APK). بيتثبّت فوق اللي قبله وبيحافظ على بياناتك. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, والحق الأصلي محفوظ.

تلات حاجات قلتها الصبح النهاردة، واتصلّحت. تحذير التكرار كان بيطلع على معاملات مشتركين في المبلغ بس، وشريط «داخل / خارج» في صفحة الحساب ما كانش بيلاقي حاجة والسطر اللي فوقه بيعد بالآلاف، وتعديل الرصيد بإيدك ما كانش بيوصل لسجل الحساب. والخيط اللي بينهم واحد: التطبيق كان بيجمع سطور من غير ما يسأل إذا كان السطر جزء من سطر تاني، ولا إذا كان السطرين معاملة واحدة.

**اللي اتصلّح**

- **تحذير التكرار بقى بيفرّق.** كان بيطلع على أي معاملتين بنفس المبلغ مهما كانوا، والنافذة بعدها كانت بتوري تلات سطور مش مكتوب فيهم غير المبلغ والتاريخ. بقى بيقارن الحساب، والكارت اللي الفلوس خرجت منه، والمبلغ بعملته، والاتجاه، ويومين ميلاديين، والكلام. قهوتين في يومين ورا بعض مش معاملة واحدة خلاص، والمعاملة على كارت الدفع بقت بتتكشف لو اتسجلت مرتين بدل ما كانت تفوت خالص. وكل سطر في النافذة بقى شايل الكلام، والفئة، والحساب لو مش اللي بتسجل عليه، والوقت.
- **داخل / خارج بقى بيلاقيهم.** التحويل ليه فئة خاصة، فالشريط ما كانش بيلاقي حاجة والسطر اللي فوقه بيعد ٣٬٨٣١٫٥٠ تحويلات. الأربع شرائح بقوا بيغطوا كل حاجة مرة واحدة، وكل عنوان يوم بقى شايل اللي اليوم عمله في الحساب، بإشارته، فيوم صرف ويوم تحويل بيتقروا من غير ما تجمع السطور بإيدك.
- **التحويل بيتحسب مرة واحدة.** الـ ٣٬٨٣١٫٥٠ دول كانوا نفس الفلوس محسوبة مرتين: التحويل على كارت تابع للحساب بيخلي الرجلين على نفس الحساب. بقى رقم واحد لكل تحويل، بإشارته، مجموع بالمجموعة.
- **تعديل الإيد في السجل وباسم معاملته.** تعديل الرصيد بإيدك والمطابقة بقوا بيكتبوا سطر واحد وبيسموا المعاملة اللي كتبوها، فالسطر بيفتحها، والسهم ما بيظهرش غير لما يكون فيه حاجة تتفتح، ومسح التصحيح هو التراجع. وإعادة تسعير الدهب ما بتكتبش حاجة. وسطر الفترة بقى ما بيسمّيش تغيير الرصيد دخل: الداخل والخارج من المعاملات بس، والقروض اللي بتنزل والمدخرات والتصحيحات بقوا رقم لوحدهم، تغييرات الرصيد.
- **صفحة الكارت بقى لكل رقم اسم.** المتاح من الحد هو اللي المُصدر لسه بيسمح بيه، و«المتاح» هو اللي فاضل بعد الأقساط، في صفحة الكارت وهيدر الكروت واختيار الحساب. والكارت اللي مش عليه حاجة بيقول الكشف الجاي إمتى بدل ما يعدّ لدفعة مش موجودة، وبلاطة الأقساط بقت بتسمّي الشهر اللي بتوريه.

## Qirsh 1.22.1.2.132 "Glass"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Every pop-up in the app comes up on the same glass. The page behind it blurs and dims instead of being replaced, and the sheet itself is a dark pane laid over it: black enough to read on, with the page still faintly under it where a bright card sits behind. The sheet's action button takes the app's own accent in both languages, so a sheet belongs to the page behind it rather than to the theme's primary.

**Changed**

- **One surface for every sheet.** Twenty-one sheets that each painted their own block now open on the shared pane, in both languages, with the same blur and the same corners. Three keep their own surface: the certificates list, a certificate's page, and the accounts add/edit sheet, because each is wrapped in a theme of its own that paints an opaque box over the backdrop, and a sheet that comes up light on black would be worse than one left alone.
- **The action button is the app's accent.** Every sheet that saves, applies or confirms draws its button in the app's own accent instead of the theme's lavender primary.
- **Two buttons that could not be seen.** Create Preset and Save Changes sat at the end of forms longer than a phone, below the fold. Both are pinned under the scroll now, so the button that finishes a form is on the first screen.
- **The account groups speak Arabic.** CASH & BANK and CARDS & PAYLATER were the English words themselves, used as lookup keys, so an Arabic sheet carried them in Latin. They read نقد وبنك, محافظ إلكترونية, مدخرات and بطاقات ودفع آجل, and the letter-spacing that makes the Latin capitals read as a label is off for Arabic, where it pulls the joins apart.

**Fixed**

- **Backups carry the app's name.** A backup was still called expensy_backup_..., the automatic ones expensy_auto_..., the snapshot taken before a restore expensy_prerestore_... and the selective export expensy_selective_backup_.... They are qirsh_... now, and so are the Excel export and the PDF report. Files already on your phone keep their names and still restore, and the automatic backup's retention counts both names so none is left stranded on the device.

<!-- ar -->

## قرش 1.22.1.2.132 «زجاج»

بناء أندرويد شخصي (arm64 release APK). بيتثبّت فوق اللي قبله وبيحافظ على بياناتك. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, والحق الأصلي محفوظ.

كل نافذة في التطبيق بقت بتطلع على نفس الزجاج. الصفحة اللي وراها بتبقى مموّهة وغمقانة بدل ما تتشال، والشيت نفسه لوح غامق عليها: أسود يكفي للقراية، والصفحة لسه باينة تحته خفيف لو فيه كارت فاتح وراه. وزرار الشيت بقى بلون التطبيق في اللغتين، فالشيت بقى تابع للصفحة اللي وراه مش للون الثيم.

**اللي اتغيّر**

- **سطح واحد لكل شيت.** واحد وعشرين شيت كان كل واحد بيرسم بلوكه بقوا بيفتحوا على السطح المشترك، في اللغتين، بنفس التمويه ونفس الأركان. وتلاتة فضلوا على سطحهم: قائمة الشهادات، وصفحة الشهادة، وشيت إضافة وتعديل الحساب، لأن كل واحد منهم ملفوف بثيم بيرسم صندوق معتم فوق الخلفية، وشيت بيطلع فاتح على أسود أسوأ من شيت اتساب زي ما هو.
- **زرار الشيت بلون التطبيق.** كل شيت بيحفظ أو بيطبّق أو بيأكد بقى بيرسم زراره بلون التطبيق بدل اللون البنفسجي الافتراضي.
- **زراير مكانتش بتتشاف.** إنشاء نموذج وحفظ التغييرات كانوا في آخر فورم أطول من الموبايل، تحت الشاشة. الاتنين بقوا مثبّتين تحت الاسكرول، فالزرار اللي بيخلص الفورم بقى في أول شاشة.
- **مجموعات الحسابات بقت بالعربي.** CASH & BANK و CARDS & PAYLATER كانوا الكلمات الإنجليزي نفسها ومستخدمين كمفاتيح، فالشيت العربي كان شايلهم بحروف لاتيني. بقوا نقد وبنك، محافظ إلكترونية، مدخرات، وبطاقات ودفع آجل، والمسافة بين الحروف اللي بتناسب اللاتيني اتشالت من العربي لأنها بتفك الوصل.

**اللي اتصلّح**

- **الباك اب بقى باسم التطبيق.** الباك اب كان لسه اسمه expensy_backup_...، والاوتوماتيك expensy_auto_...، والنسخة اللي بتتعمل قبل الاسترجاع expensy_prerestore_...، والتصدير الانتقائي expensy_selective_backup_.... بقوا qirsh_... وكذلك تصدير الإكسل وتقرير الـ PDF. والملفات اللي على الموبايل فضلت باسمها ولسه بتترجع، والباك اب الاوتوماتيك لسه بيعدّ الاسمين فمفيش ملف بيتوه على الجهاز.

## Qirsh 1.22.1.2.131 "One Figure"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

Every screen in this round answers one question, and answers it once. The accounts list says what is in each account and what the month did to it. The account page answers what the period did to the account, against the period before it. The card page answers what is owed, when, and how much room is left. The add sheet asks what kind of account it is before it asks anything else. The pencil and the pin left every row for the account page's top bar, so a list is a reading surface again.

**Changed**

- **The accounts row carries both.** The balance is the row's figure again, with the month's movement as a small coloured line under it. A month that moved nothing says nothing, instead of the same sentence printed down the list.
- **The account page answers the period.** One net figure, the period before it beside it with its own dates, income and spending on one line under them. The transaction count moved to the list header where it counts the list, and the four filters sit on one row instead of wrapping onto two. The period control is still the shared one Home and Insights read; it now sits on the figure it changes.
- **The card page answers what is owed.** The statement balance with its due date and how close it is beside it, available credit next to it, and the statement date, the unbilled amount and the limit on one line under them. The card art keeps its utilization bar and lost the sentence the panel now says once.
- **The add sheet asks the kind first.** The kind decides every field after it, so it comes before the name. The set-aside switch appears where it means something: a savings account, or an account that already has it on, so it can still be turned off.
- **The list is for reading.** The pencil and the pin are off every account row; the account page's top bar carries pin, edit and delete, where the account is managed.

**Fixed**

- **"See all" drew two solid blocks.** Its button style carried a bare text style, which drops the font family, so the label fell back to whatever font the platform had - in both languages.
- **The card page's reconcile row speaks the app's language.** The row and its dialog were hardcoded English on an Arabic screen, and its sentence ran English words into Arabic figures. Each line is its own message now, so each figure sits inside a sentence its own language built.
- **The filter row fits.** The English fourth filter was cut mid-word at the screen edge; it reads "Money in / out" now, with all four chips on one row.
- **The add sheet's currency row.** It printed the code twice and the English currency name on an Arabic sheet. It says the symbol once, and the name only when the name is in the screen's language.

<!-- ar -->

بناء أندرويد شخصي (arm64 release APK). بيتثبّت فوق اللي قبله وبيحافظ على بياناتك. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, والحق الأصلي محفوظ.

كل شاشة في الجولة دي بترد على سؤال واحد، ومرة واحدة. قائمة الحسابات بتقول اللي في كل حساب والحركة عملت فيه إيه الشهر ده. صفحة الحساب بترد على اللي الفترة عملته في الحساب، مقارنة بالفترة اللي قبلها. صفحة البطاقة بترد على المطلوب وإمتى وفاضل كام. وشيت الإضافة بيسأل نوع الحساب قبل أي حاجة تانية. والقلم والدبوس نزلوا من كل سطر على شريط صفحة الحساب، فالقائمة رجعت للقراءة.

**اللي اتغيّر**

- **سطر الحساب بقى شايل الاتنين.** الرصيد رجع هو رقم السطر، وحركة الشهر تحته سطر صغير بلون. والشهر اللي مافيهوش حركة مابيقولش حاجة، بدل ما نفس الجملة تتطبع على كل سطر.
- **صفحة الحساب بترد على الفترة.** رقم واحد صافي، والفترة اللي قبله جنبه بتاريخها، والدخل والمصروف في سطر واحد تحتهم. وعدّ المعاملات نزل على عنوان القائمة بيعدّ اللي فيها، والفلاتر الأربعة بقوا على سطر واحد بدل ما يتلّفوا على سطرين. وتحكم الفترة لسه هو المشترك اللي الرئيسية والتحليلات بيقروا منه، بس بقى قاعد على الرقم اللي بيغيّره.
- **صفحة البطاقة بترد على المطلوب.** رصيد الكشف ومعاه تاريخ الاستحقاق وقربها منه، والمتاح جنبه، وتاريخ الكشف وغير المفوتر والحد في سطر واحد تحتهم. وكارت البطاقة فضل فيه شريط الاستخدام، وشال السطر اللي البانل بقى يقوله مرة واحدة.
- **شيت الإضافة بيسأل النوع الأول.** النوع بيحدد كل خانة بعده، فبقى قبل الاسم. ومفتاح التخصيص بيظهر في مكانه: حساب توفير، أو حساب شغال عليه بالفعل، عشان يفضل يقدر يقفله.
- **القائمة للقراءة.** القلم والدبوس نزلوا من كل سطر؛ شريط صفحة الحساب بقى فيه الدبوس والتعديل والحذف، مكان إدارة الحساب.

**اللي اتصلّح**

- **«عرض الكل» كان بيرسم مستطيلين.** ستايل الزرار كان شايل ستايل نص من غير نوع خط، فالكلام كان بيرجع لخط النظام - في اللغتين.
- **سطر مطابقة الرصيد بقى بلغة التطبيق.** السطر والحوار كانوا إنجليزي ثابت على شاشة عربي، والجملة كانت بتمزج كلمات إنجليزي بأرقام عربي. كل سطر بقى رسالة لوحده، فكل رقم قاعد جوّه جملة لغته هي اللي بتبنيها.
- **سطر الفلاتر بقى يوسع.** الفلتر الرابع بالإنجليزي كان بيتقطع في نص الكلمة عند طرف الشاشة؛ بقى «Money in / out»، والأربعة على سطر واحد.
- **سطر العملة في شيت الإضافة.** كان بيطبع الكود مرتين واسم العملة بالإنجليزي على شيت عربي. بقى يقول الرمز مرة واحدة، والاسم بس لما يكون بلغة الشاشة.

## Qirsh 1.22.1.2.130 "Own Language"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

This is the first build since 1.22.0.0.124 that installs from the app itself. It carries the debts and instalments round, the updater fix, and the card and sheet fixes that came out of reading them.

**Fixed**

- **The updater installs again.** The downloaded APK landed in a folder the FileProvider that hands it to Android's installer has no root for, so every install since the updater shipped failed with "Failed to find configured root that contains ..." and the phone stayed on an older build. It lands in the app's files directory now, which the provider already declares, and a previous download is cleared before a new one starts. A guard test reads the download folder and the provider's roots and fails when the folder has no root behind it.
- **The update card speaks the screen's language, or says nothing.** It printed the release's Markdown as plain text, so the first thing anybody read about a build was `**Fixed**` and backticks; it now draws the heading, the bold leads, the code and the bullets. On an Arabic screen a build with no Arabic notes shows the version and the button and no body, because an English body on an Arabic screen is mangled by bidi and reads as a broken app.
- **The release notes scroll.** A body longer than the card ran past its edge with the buttons drawn over it. It scrolls inside a bound now, and two render tests draw a body long enough to overflow, in both languages.
- **The payment sheet speaks the screen's language.** Its account row said "Account" and its help dialog was English from the title to the button. Both read in the app's language now.
- **A paid payment is one that carried money.** The loan page counted every instalment in the schedule as paid, so a plan with a skip read as further along than it was. The count follows money only, pinned by a test with a skip between two real payments.
- **An ongoing plan is not nothing.** A subscription with no end date contributed zero to the calendar's forward total. Every subscription counts now.
- **The debt page speaks the app's language.** Its two section headings were hardcoded English on an Arabic screen, and so was the payment count beside one of them.
- **A box where a glyph should be.** The zero-spend celebration carried an emoji the app's fonts cannot draw. The app ships no emoji font, and the string carries none.
- **One word for a variable amount.** Two screens printed a hardcoded English "Varies" and a third printed 0.00 for the same plan. The summary line is built in one place now.
- **The haze no longer cuts the page.** The colour behind every screen ended on a straight horizontal line wherever the screen was wide, because its gradient reached zero outside its own box.

**Changed**

- **One month, one control, one total.** The plans screen states the month once, at the top, above the total it belongs to; the cards below are a breakdown of that month. The tile keeps its label - "Due this month".
- **One haze rule.** A single reach for every page in the debts and instalments territory, strongest behind the hero and gone inside the first screen. The debt page's colour sits behind its amount instead of filling the block.
- **The forward total says which way the money goes.** "You owe people" replaces "Expected Repayments", and the other two lines lost the "Due" their own title already said. The card takes the full width of the screen instead of hugging its text.
- **The amount leads the sheet.** The pay and skip sheets open with the amount as the figure and the plan's name under it.
- **The first action sits beside the sentence.** With no payments logged, the loan page carries its Log Payment button inside the empty state.
- **The add button is the module's colour.** The lended and loans lists still carried the default purple.

## Qirsh 1.22.1.1.129 "Reachable"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

This build carries two things at once: the debts and instalments round, and the fix that lets the in-app updater install at all. One install covers both.

**Fixed**

- **The updater installs again.** The downloaded APK landed in the app's code cache, which the FileProvider that hands it to Android's installer has no root for, so every install since the updater shipped failed with "Failed to find configured root that contains ...". It lands in the app's files directory now, which the provider already declares, and a previous download is cleared before a new one starts. A guard test reads the download folder and the provider's declared roots and fails when the folder has no root behind it.
- **The release notes read as notes.** The card printed `**Fixed**`, `**Changed**` and backticks literally. It draws the subset the bodies use now - heading, bold, inline code, bullets, and a link read as its own words - and a body longer than the card scrolls inside a bound instead of running past the edge under the buttons.
- **A paid payment is one that carried money.** The loan page counted every instalment in the schedule as paid, so a plan with a skipped instalment read as further along than it was: a skip moves the date on and writes no money. The count follows money only, pinned by a test with a skip between two real payments.
- **An ongoing plan is not nothing.** A subscription with no end date contributed zero to the calendar's forward total, because the walk over its dates gave up at the missing end. Every subscription now counts.
- **The debt page speaks the app's language.** Its two section headings were hardcoded English on an Arabic screen, and so was the payment count beside one of them.
- **A box where a glyph should be.** The zero-spend celebration carried an emoji the app's fonts cannot draw, so the phone printed a hollow box. The app ships no emoji font, and the string carries none.
- **One word for a variable amount.** Two screens printed a hardcoded English "Varies" for a plan whose amount changes and a third printed 0.00 for the same plan. The summary line is built in one place now, so the sheets cannot disagree.
- **The haze no longer cuts the page.** The colour behind every screen ended on a straight horizontal line wherever the screen was wide, because its gradient reached zero outside its own box.

**Changed**

- **One month, one control, one total.** The plans screen states the month once, at the top, above the total it belongs to; the cards below are a breakdown of that month instead of repeating it once each. The tile keeps its label - "Due this month" - because a bare figure in a box does not say what it is.
- **One haze rule.** A single reach for every page in the debts and instalments territory, strongest behind the hero and gone inside the first screen, so a child page looks like the parent that opened it. The debt page's colour sits behind its amount instead of filling the block.
- **The forward total says which way the money goes.** The calendar's third line read "Expected Repayments", which sounds like money coming in when it is money he owes; it reads "You owe people" now, and the other two lines lost the "Due" their own title already said.
- **The amount leads the sheet.** The pay and skip sheets open with the amount as the figure and the plan's name under it, instead of both on one grey line.
- **The first action sits beside the sentence.** With no payments logged, the loan page carries its Log Payment button inside the empty state, and the floating one stays away until there is a list.
- **The add button is the module's colour.** The lended and loans lists still carried the default purple floating button.

## Qirsh 1.22.1.0.128 "One Rule"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Fixed**

- **A paid payment is one that carried money.** The loan page counted every instalment in the schedule as paid, so a plan with a skipped instalment read as further along than it was: a skip writes a zero payment and moves the date on. The count follows money only now, and a test pins it with a skip sitting between two real payments.
- **An ongoing plan is not nothing.** A subscription with no end date contributed zero to the calendar's forward total, because the walk over its dates gave up at the missing end. Every subscription he has was quietly absent from the one figure that card exists to answer.
- **The debt page speaks the app's language.** Its two section headings were hardcoded English on an Arabic screen, and so was the payment count beside one of them.
- **A box where a glyph should be.** The zero-spend celebration carried an emoji the app's fonts cannot draw, so the phone printed a hollow box. The app ships no emoji font, and the string no longer carries one.
- **One word for a variable amount.** Two screens printed a hardcoded English "Varies" for a plan whose amount changes and a third printed 0.00 for the same plan. All three now say the same localized word, because the summary line is built in one place.
- **The haze no longer cuts the page.** The colour behind every screen ended on a straight horizontal line wherever the screen was wide, because its gradient reached zero outside its own box.

**Changed**

- **One month, one control, one total.** The plans screen states the month once, at the top, above the total it belongs to; the cards below are a breakdown of that month instead of repeating it once each. The tile keeps its label - "Due this month" - because a bare figure in a box does not say what it is.
- **One haze rule.** A single reach for every page in the debts and instalments territory, strongest behind the hero and gone inside the first screen, so a child page looks like the parent that opened it.
- **The colour comes from behind.** The debt page's hero was a full-bleed colour slab; the amount carries the colour now and the surface fades into the page around it.
- **The amount leads the sheet.** The pay and skip sheets open with the amount as the figure and the plan's name under it, instead of both on one grey line.
- **The forward total says which way the money goes.** The calendar's third line read "Expected Repayments", which sounds like money coming in when it is money he owes; it reads "You owe people" now, and the other two lines lost the "Due" they repeated under a card that already said it.
- **The first action sits beside the sentence.** With no payments logged, the loan page carries its Log Payment button inside the empty state, and the floating one stays out of the way until there is a list.
- **The add button is the module's colour.** The lended and loans lists still carried the default purple floating button.

## Qirsh 1.22.0.3.127 "Nothing by Hand"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Fixed**

- **A card's kind is the app's word.** The chip on a card's face printed its stored type token whenever the switch behind it had no case for that kind, and it had none for a debit or a prepaid card: an Arabic card read `DEBIT` in Latin letters while the app already carried خصم مباشر and مسبقة الدفع. Both kinds are named now, and the debit card frame in the gate asserts the app's word in both languages and that no raw `DEBIT` survives in Arabic.
- **A sheet cannot print money its own way.** Both picker sheets took an optional money formatter and fell back to `toStringAsFixed(2)`, so a caller that forgot one put a plain Western figure on the screen - the last way a figure could still reach an Arabic screen in the wrong digits. The formatter is required now, and the two callers that had been leaning on the fallback pass one.

**Changed**

- **The date symbols are loaded where the app starts.** The app leaned on the Material localizations delegate for intl's date data, which covers anything drawn on a screen and nothing else. The background worker, a notification and an export all format dates with no tree, and Arabic throws there. `initDateLocales()` runs once in `main()` and again inside the Workmanager isolate; the date helper does not load data lazily.
- **Two more source guards, in the shape of the count guard.** One fails the gate if `initializeDateFormatting` appears anywhere but the single file that owns it, so the loading cannot creep back into a formatter. The other fails if a file under `lib/services` builds a date formatter without naming its locale - off the tree there is no delegate, so the ambient locale is not a decision anybody made.

## Qirsh 1.22.0.2.126 "One Set"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Fixed**

- **A count is printed in the same numerals as everything else.** Nineteen places wrote a number into a sentence without the app's numeral handling - the selected count in the ledger header, a card's due-in-days line, the backup integrity count, lended's active records, wrapped's zero-spend days, the instalments header, a loan's paid payments, the export count, the changelog count, the import review's two counts, the bill's people count, the recurring skip and pay labels, and the instalment group headers. On an Arabic screen they sat in Western digits beside Arabic-Indic figures; now one set is used throughout.
- **The Cards tab uses the height it has.** The tab reserved the floating button's lane outside its list instead of inside it, which shortened the list by the height of the button and left a dead band at the foot of the tab that nothing could paint into. The lane is now reserved inside the list, as the Accounts tab already did, so the deck and its panel reach the bottom edge and scroll clear of the button.

**Changed**

- **The test harness draws what a phone draws.** Every render test now sets the language where the app reads it - in the saved settings the provider loads - instead of setting it and having the provider put it back. Arabic frames were being drawn in Arabic strings over the English numeral set, which is why some of them showed Western digits. A guard test now fails the gate if any count reaches a sentence without the app's numeral handling.

## Qirsh 1.22.0.1.125 "One Figure"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**Fixed**

- **Every figure in the app is drawn the same way.** The whole amount of the figure at its own size, the fraction beside it smaller and dimmer, the currency with it - one widget, on every screen. Eighty figures that still drew a plain string now draw like the rest: the ledger, the calendar, budgets, loans, lended and the people you lent to, goals, the wishlist, certificates, net worth, insights, the outlook, the cards and their instalments, the sheets that ask for money and the More screen's total. A figure takes the colour of the line it sits on instead of forcing one.
- **Arabic dates are spelled in Arabic.** A certificate's start and maturity read 1 مارس 2026 rather than a Latin month carried to the end of the line, and the day stays in front of the month.
- **The Cards tab adds up, and now says so out loud.** Room is the limit less what the card carries, a card over its limit reads zero instead of a negative, a card with no limit says what it carries, and the header pair is the sum of the faces. A test pins all of it in both languages, so the tab cannot drift from the cards it summarises.

**Changed**

- **The amount widget keeps the row's colour** unless a figure is the headline of its screen, and a figure that is the whole of a centred line can say so.

## Qirsh 1.22.0.0.124 "Whole Ledger"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**New**

- **Your books from another app come across.** Backup imports a Cashew export: pick the CSV and the app reads it into a draft - accounts, categories, amounts, dates and notes - with a review screen that shows what matched, what needs your call and what is left out. Import stays closed until every line has a category, and what you have filed before teaches the matcher.
- **A dot beside the version.** On Home and in Settings it says where this build stands: green when it is the newest, amber one build behind, red two or more, compared by build number. Tap it and it asks the release feed at once.
- **A balance correction is its own kind of row.** Change an account's balance by hand and the app posts a correction: a withdrawal or a deposit, never income and never an expense. It moves that account and nothing else - it stays out of spending, budgets and Analysis - and deleting it puts the balance back.

**Changed**

- **The account picker is a tree**, with subcategories in place, and the money model's links (transfers, fees, loans, gam3ya) read as one story rather than separate rows.
- **The fee sits under the amount** in the shared transaction row, so a transaction reads the same on every screen, and a transfer carries its fee in the same place as a payment.
- **The time is the system picker**, themed to the app: minutes reachable one by one, a typed path for any minute, and no dial of our own to get wrong.
- **The entry screen is four rows shorter.** The Description row is gone; the card above already carries what it held, and the list names an entry by its category.

**Fixed**

- **The note sheet lifts once.** It used to lift by the keyboard twice - once in the sheet's frame and once inside its own padding - which is what made it jump between hugging its content and filling the screen.
- **A failed update check no longer buys six hours of silence.** The window starts when the feed answers, not when the app asks.
- **The date sheet is two steps**, date then time, instead of offering a second step that redrew the same thing.
- **Arabic figures read the right way round**: a signed amount is one left-to-right run, so the minus stays in front of the figure instead of drifting to the end of the line, and the currency stays on the same side of it on every row.

## Qirsh 1.21.3.0.122 "The Dot Tells"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A dot beside the version**

- On Home under the date, and beside the version number in Settings: a dot and one word that say where this build stands against the newest one the app has seen.

**Green, amber, red**

- Green and "Latest version" when this is the newest build, amber and "Update available" one build behind, red and "Outdated" two or more behind. The two versions are compared by their last number, the build number, so the answer does not rest on a releases list that never holds the build that is running.

**Tap it to check now**

- A tap on the dot asks the release feed at once, past the six-hour window, and opens the update card when there is something newer. Until now the only check was the automatic one, and there was no way to ask.

**A failed check buys no silence**

- The six hours used to start when the app asked, so a check that failed still bought six hours of quiet. The window now starts only when the feed answered: a failed check leaves the next one free to run at once.

## Qirsh 1.21.2.0.121 "Half Past"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The fee, under the amount**

- A transaction row carries its fee chip directly beneath the amount, aligned with it, instead of under the description. It stays a quiet tab in the fee colour, and it lives in the shared row, so every screen that shows a transaction reads the same.

**The dial is one colour**

- The hand is a plain line with only the pivot dot at the centre, the active number no longer carries a dark square inside its accent block, and the number, the ring and the hand are one accent.

**The time has a period**

- An AM/PM control sits beside the time, in the app's language. The sheet shows twelve hours and stores the twenty-four hour value, and the ring and the hand follow the period.

**The transfer form is four things**

- The description row and the transfer fee row are gone. The fee lives on the amount card, so it is entered one way and one way only: the amount with its fee and date, then From, then To.

## Qirsh 1.21.1.0.120 "Every Line Holds"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A bill can be deleted again**

- A bill that had someone else's part on it refused to delete. Every one of them. The share lines now go with the bill, and the undo bar and the Trash screen bring them back with it, receivable and all.

**A category that still has entries is moved, not deleted**

- Deleting a subcategory now asks where its entries should go, exactly as a parent category does. Before, it deleted the subcategory and left its entries naming something that was gone: the colour left the row, the spending fell out of the budget above it, and the Analysis screen quietly moved it to Other.

**Deleting a person leaves the bill standing**

- A bill that named someone keeps its line and the name, and drops the link to a person who is no longer there, instead of pointing at nothing.

**Deletes go in the right order**

- A circle, a recurring plan and a lend record now remove what belongs to them before they go, and deleting an account takes the share lines of its bills with it. Nothing is left pointing at something that is gone.

**The Data integrity tile counts every link**

- Four links it used to skip are counted now, so the number it shows is the whole number.
- The count is read once when the app starts, so the tile carries it without being opened. It stays quiet while it is zero.
