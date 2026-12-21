<div align="center">

<img src="assets/splash_icon.png" alt="Qirsh" width="112" height="112" />

# Qirsh

<p align="center">
  <b>A personal finance app for Egypt, built for one person and one phone.</b><br/>
  Every account, transaction and balance stays on the device. EGP only. Arabic and English.
</p>

[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat&logo=android&logoColor=white)](https://developer.android.com) [![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?style=flat&logo=flutter&logoColor=white)](https://flutter.dev) [![License](https://img.shields.io/badge/License-GPL--3.0-black?style=flat)](LICENSE) [![Builds](https://img.shields.io/badge/Builds-releases-blue?style=flat)](https://github.com/iammohammedashraf/qirsh/releases)

</div>

---

## What it is

Qirsh (قِرش) is a local-first money app for Android. It is not a product and not a service: it is the app one person uses every day, shaped by how money actually works in Egypt - EGP accounts, instalments, gam3ya circles, paylater cards, and money lent to and borrowed from people.

Nothing is uploaded. There is no account, no server and no sync. The database is a file on the phone, and a backup is a file you keep.

## What it does today

**Accounts and balances.** Cash, bank accounts, credit and debit cards, wallets, savings, gold, and paylater cards. Every account has a balance that is derived from its transactions, not typed over them, and an account can be excluded from totals without being hidden.

**Recording money.** Expenses, income and transfers, with splits across categories, a fee carried inside the same transaction, an expression field that adds and subtracts as you type, and a keypad that takes Arabic-Indic digits as easily as Latin ones.

**Instalments and paylater.** A plan carries its schedule, its fee and its paid amounts; a card carries its statements, its closing day and its minimum payment; a purchase can become a plan without retyping it.

**Loans and people.** A loan carries its schedule and its interest, and a payment records the loan it was paid against. Money lent to a person and money borrowed from one are tracked per person, with reminders and a history of what moved.

**Gam3ya circles.** A circle has its members, its monthly due, its turn order and a payout, and the app keeps the money that came in and the debt against each person in the same row as the bill.

**Budgets, goals, wishlist, certificates.** Spending limits with rollover and a notification before you pass them, savings goals with progress, a wishlist with what each item costs and what is still missing, and certificates with their maturity dates and reminders.

**Calendar and recurring.** A calendar day opens the bill, the instalment or the person behind it; a recurring series can be paused, resumed, moved, paid or skipped, and several can be handled at once.

**Analysis.** Statistics, Insights, Yearly Analysis and Wrapped are four tabs of one Analysis screen, and every figure opens the transactions behind it.

**Backup and restore.** A local, encrypted backup file, a selective export that refuses a file that would not restore cleanly, and an import that checks the file before it touches the database.

**The small things.** Home-screen widgets, a quick-add tile and shortcut, notifications for bills and reminders, and an in-app update check that downloads the build and hands it to Android's installer.

## How it is built

Flutter and Dart, with the database on the phone (sqflite and drift), no backend and no network dependency for anything the app does. The UI is Jetpack-Compose-style Material 3 written in Dart, with a design system of its own; the money rules live in plain Dart with tests around them, and every screen is drawn and checked at two widths.

Android only. The app is published from this repository, not from a store.

## Where builds come from

Every build is on the [releases page](https://github.com/iammohammedashraf/qirsh/releases). Each build carries its own APK named `Qirsh <version> (x<build>).apk`, and the newest build's release also carries `app-release.apk`, a stable name for the latest one. The app can update itself from those releases.

**One thing to know right now:** the package id is moving to `com.egyqirsh`, so build `1.19.16.0 (x117)` is published as a **pre-release** and installs beside the old app rather than over it. Export a file from the old app, import it into the new one, then uninstall the old one. When the move is done, the release goes back to being the latest and the in-app updater works normally.

## The name

The app was called Expensy Personal, and the code still carries that name in places: the Dart package, the Kotlin namespace `com.ma.expensy` and the `expensy_saf` plugin are the names the source was written under, and they are kept so the history stays readable. What the app installs as, and what it is called on the phone, is Qirsh.

It is a fork of [mina-android/Expensy](https://github.com/mina-android/Expensy). The design, the architecture and the code it started from are theirs, and the fork stays under the same **GPL-3.0** license with that attribution intact.

## Licence

GPL-3.0. See [LICENSE](LICENSE).

---

<div dir="rtl">

# قرش

**تطبيق فلوس شخصي لمصر، معمول لشخص واحد وموبايل واحد.** كل حساب وقيد ورصيد بيفضل على الجهاز. الجنيه المصري بس. عربي وإنجليزي.

## إيه هو

قرش تطبيق فلوس بيشتغل من غير إنترنت. مش منتج ومش خدمة: ده التطبيق اللي واحد بيستخدمه كل يوم، ومبني على طريقة ما الفلوس بتشتغل في مصر فعلاً - حسابات بالجنيه، وأقساط، وجمعيات، وكروت تقسيط، وفلوس مسلفة ومستلفة من ناس.

مفيش حاجة بتترفع على أي سيرفر. مفيش حساب ولا مزامنة. قاعدة البيانات ملف على الموبايل، والنسخة الاحتياطية ملف بتحتفظ بيه.

## بيعمل إيه دلوقتي

- **حسابات وأرصدة:** كاش وبنوك وكروت ائتمان وخصم ومحافظ وتوفير وذهب وكروت تقسيط، والرصيد بيتحسب من القيود مش بيتكتب فوقها، وتقدر تستثني حساب من الإجماليات من غير ما تخفيه.
- **تسجيل الفلوس:** مصروف ودخل وتحويل، مع تقسيم على أكتر من فئة، ورسوم جوه نفس العملية، وخانة بتجمع وتطرح وانت بتكتب، ولوحة أرقام بتاخد الأرقام العربية زي اللاتينية.
- **أقساط وتقسيط:** خطة شايلة جدولها ورسومها والمدفوع منها، وكارت شايل كشفه ويوم قفله والحد الأدنى، والشراء يتحول خطة من غير ما تكتبه تاني.
- **سلف وناس:** القرض شايل جدوله وفايدته، والدفعة بتسجل القرض اللي اتدفعت عليه. والفلوس المسلفة والمستلفة بتتتبع لكل شخص، مع تنبيهات وتاريخ للحركة.
- **جمعيات:** الجمعية شايلها أعضاؤها والشهري والدور والقبض، والتطبيق بيحط الفلوس اللي دخلت والدين على كل شخص في نفس صف القسط.
- **ميزانيات وأهداف وقائمة أمنيات وشهادات:** حدود صرف مع ترحيل وتنبيه قبل ما تعديها، وأهداف ادخار بنسبة تقدم، وقائمة أمنيات بسعر كل حاجة والمتبقي عليها، وشهادات بتاريخ استحقاق وتنبيه.
- **تقويم ومتكرر:** يوم في التقويم بيفتح الفاتورة أو القسط أو الشخص اللي وراه، والسلسلة المتكررة تتوقف وتكمل وتتأجل وتتدفع وتتخطى، وأكتر من واحدة مرة واحدة.
- **تحليل:** الإحصاءات والرؤى والتحليل السنوي وWrapped أربع تابات في شاشة تحليل واحدة، وكل رقم بيفتح القيود اللي وراه.
- **نسخ احتياطي واسترجاع:** نسخة محلية مشفرة، وتصدير انتقائي بيرفض الملف اللي مش هيسترجع صح، واستيراد بيفحص الملف قبل ما يلمس قاعدة البيانات.
- **الحاجات الصغيرة:** ودجتس على الشاشة الرئيسية، وإضافة سريعة من البلاطة أو الاختصار، وتنبيهات للفواتير والتذكيرات، وفحص تحديث جوه التطبيق بينزّل النسخة وبيسلمها لمثبّت أندرويد.

## بيتعمل إزاي

Flutter وDart، وقاعدة البيانات على الموبايل (sqflite وdrift)، من غير سيرفر ومن غير اعتماد على الشبكة في أي حاجة التطبيق بيعملها. الواجهة Material 3 مكتوبة بـDart وليها نظام تصميم خاص بيها، وقواعد الفلوس مكتوبة Dart عادي حواليها اختبارات، وكل شاشة بتترسم وتتراجع بعرضين.

أندرويد بس. التطبيق بينشر من المستودع ده، مش من متجر.

## النسخ بتجي منين

كل نسخة على [صفحة الإصدارات](https://github.com/iammohammedashraf/qirsh/releases). كل نسخة معاها ملف APK باسم `Qirsh <النسخة> (x<رقم البناء>).apk`، وأحدث نسخة معاها كمان `app-release.apk` كاسم ثابت للأخيرة. والتطبيق بيحدّث نفسه من الإصدارات دي.

**حاجة لازم تعرفها دلوقتي:** اسم الحزمة بيتغير لـ`com.egyqirsh`، فالنسخة `1.19.16.0 (x117)` منشورة كـ**إصدار تجريبي** وبتتثبت جنب التطبيق القديم مش فوقه. صدّر ملف من القديم واستورده في الجديد وبعدين اشيل القديم. ولما النقل يخلص، الإصدار بيرجع أحدث إصدار والتحديث من جوه التطبيق بيشتغل عادي.

## الاسم

التطبيق كان اسمه Expensy Personal، والكود لسه شايل الاسم في أماكن: حزمة Dart، وnamespace الكوتلن `com.ma.expensy`، وإضافة `expensy_saf`، دي الأسماء اللي المصدر اتكتب بيها ومسيبة عشان التاريخ يتقرأ. اللي التطبيق بيتثبت بيه واللي بيتنادى بيه على الموبايل هو قرش.

وهو fork من [mina-android/Expensy](https://github.com/mina-android/Expensy). التصميم والمعمارية والكود اللي بدأ منه ليهم، والـfork بيفضل تحت نفس رخصة **GPL-3.0** وبنفس النسبة دي.

## الرخصة

GPL-3.0. شوف [LICENSE](LICENSE).

</div>
