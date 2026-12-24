import 'package:flutter/widgets.dart';

/// The optical inset a page-level section header needs.
///
/// A card draws its 1px border inside its own box, and a glyph carries about a
/// pixel of left bearing, so a header written at the same inset as the card it
/// labels reads as hanging a couple of pixels outside it. The header and its
/// subtitle move in by exactly that much - no further, or the header starts to
/// look indented under nothing.
const double kSectionHeaderInset = 2;

/// Applies [kSectionHeaderInset] on the start edge, in either language.
class SectionHeaderInset extends StatelessWidget {
  const SectionHeaderInset({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: kSectionHeaderInset),
        child: child,
      );
}
