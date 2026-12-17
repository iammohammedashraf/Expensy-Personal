// Arabic typeface: Tajawal ships inside the app and is the fallback for every
// text style, so Arabic never lands on the device's system font. This test
// checks the wiring, then draws Arabic in a text field with the bundled font
// and writes the render to build/arabic-font-render.png for the build to keep.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/app_theme.dart';

const List<String> _tajawalFiles = [
  'assets/fonts/Tajawal-Regular.ttf',
  'assets/fonts/Tajawal-Medium.ttf',
  'assets/fonts/Tajawal-Bold.ttf',
  'assets/fonts/Tajawal-ExtraBold.ttf',
];

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    // flutter test can run without a generated asset bundle; read the file.
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadTajawal() async {
  final loader = FontLoader(kArabicFontFamily);
  for (final path in _tajawalFiles) {
    loader.addFont(_fontBytes(path));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Tajawal is bundled at four weights with its licence', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: $kArabicFontFamily'));
    for (final path in _tajawalFiles) {
      expect(pubspec, contains(path), reason: '$path is not in pubspec');
      expect(File(path).existsSync(), isTrue, reason: '$path is missing');
    }
    expect(File('assets/fonts/licenses/tajawal-OFL.txt').existsSync(), isTrue);
  });

  test('every text style falls back to Tajawal for Arabic', () {
    for (final font in kFonts.keys) {
      final theme = buildTheme(seed: 'violet', dark: false, appFont: font);
      final styles = <TextStyle?>[
        theme.textTheme.displayLarge,
        theme.textTheme.headlineSmall,
        theme.textTheme.titleLarge,
        theme.textTheme.bodyLarge,
        theme.textTheme.bodyMedium,
        theme.textTheme.labelMedium,
      ];
      for (final style in styles) {
        expect(style, isNotNull);
        expect(style!.fontFamilyFallback, contains(kArabicFontFamily),
            reason: 'style fallback missing for $font');
      }
    }
  });

  testWidgets('Arabic typed into a field resolves to Tajawal', (tester) async {
    await _loadTajawal();
    tester.view.physicalSize = const Size(1080, 1400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final theme = buildTheme(seed: 'violet', dark: false, appFont: 'inter');
    final controller = TextEditingController(text: 'مصاريف الشهر');
    addTearDown(controller.dispose);

    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: RepaintBoundary(
          key: const Key('arabicRender'),
          // Painted on the theme surface, so the kept render shows the app's
          // own colours rather than transparency.
          child: Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Tajawal — الخط العربي',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('arabicField'),
                  controller: controller,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'اسم المعاملة',
                    hintText: 'اكتب هنا',
                  ),
                ),
                const SizedBox(height: 12),
                Text('الميزانية الشهرية ٤٬٥٠٠ ج.م',
                    key: const Key('arabicSentence'),
                    textDirection: TextDirection.rtl,
                    style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {},
                  child: const Text('حفظ'),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // The field's own style, which is what the engine draws the typed text with.
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.style.fontFamilyFallback, contains(kArabicFontFamily));

    // The Arabic sentence outside the field, as the engine resolves it.
    final rich = tester.widget<RichText>(find.descendant(
        of: find.byKey(const Key('arabicSentence')),
        matching: find.byType(RichText)));
    final span = rich.text as TextSpan;
    expect(span.style?.fontFamilyFallback, contains(kArabicFontFamily));

    // Draw it with the bundled font and keep the pixels for the build.
    final boundary = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const Key('arabicRender')));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build').createSync(recursive: true);
      File('build/arabic-font-render.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
      expect(image.width, greaterThan(100));
      expect(image.height, greaterThan(100));
    });
    expect(File('build/arabic-font-render.png').lengthSync(), greaterThan(2000));
  });
}
