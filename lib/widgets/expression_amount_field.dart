import 'package:flutter/material.dart';

/// Font size for an amount expression: steps down in small stages as the text
/// gets longer, never below [min]. Pure so it can be unit tested.
double expressionFontSize(String text, {double base = 28, double min = 18}) {
  final n = text.length;
  double size = base;
  if (n > 10) size = base - 3;
  if (n > 16) size = base - 6;
  if (n > 24) size = base - 9;
  return size < min ? min : size;
}

/// The read-only amount box of the add/edit transaction screen. The expression
/// stays on ONE line and scrolls sideways, and the caret is kept at the end
/// so the newest digit or operator is always visible. The text is never
/// wrapped, so nothing is clipped against the bottom border.
class ExpressionAmountField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final InputDecoration decoration;
  final double height;

  /// Overrides for screens that set the amount in their own type scale.
  /// Null keeps the shared behaviour.
  final TextStyle? textStyle;
  final TextAlign? textAlign;

  const ExpressionAmountField({
    super.key,
    required this.controller,
    required this.decoration,
    this.focusNode,
    this.onTap,
    this.height = 76,
    this.textStyle,
    this.textAlign,
  });

  @override
  State<ExpressionAmountField> createState() => _ExpressionAmountFieldState();
}

class _ExpressionAmountFieldState extends State<ExpressionAmountField> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_keepCaretAtEnd);
  }

  @override
  void didUpdateWidget(ExpressionAmountField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_keepCaretAtEnd);
      widget.controller.addListener(_keepCaretAtEnd);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_keepCaretAtEnd);
    _scroll.dispose();
    super.dispose();
  }

  // The keypad rewrites the whole text, which leaves the caret at the start
  // or nowhere. Move it to the end so the field scrolls to the newest input.
  void _keepCaretAtEnd() {
    final c = widget.controller;
    final end = c.text.length;
    final sel = c.selection;
    if (!(sel.isCollapsed && sel.baseOffset == end)) {
      c.value = c.value.copyWith(
        selection: TextSelection.collapsed(offset: end),
        composing: TextRange.empty,
      );
    }
    // Scroll to the newest input even when the field has no focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (_scroll.offset != max) _scroll.jumpTo(max);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: TextField(
        maxLines: 1,
        textAlignVertical: TextAlignVertical.center,
        controller: widget.controller,
        focusNode: widget.focusNode,
        keyboardType: TextInputType.none,
        readOnly: true,
        showCursor: true,
        scrollController: _scroll,
        scrollPhysics: const ClampingScrollPhysics(),
        onTap: widget.onTap,
        decoration: widget.decoration,
        textAlign: widget.textAlign ?? TextAlign.end,
        style: widget.textStyle ??
            TextStyle(
                fontSize: expressionFontSize(widget.controller.text),
                fontWeight: FontWeight.w800),
      ),
    );
  }
}
