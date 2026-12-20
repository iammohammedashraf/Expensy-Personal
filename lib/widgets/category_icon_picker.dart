// lib/widgets/category_icon_picker.dart
// note: Pop-up icon browser: search bar, grouped sections, icons tinted in the
// category colour. Returns a 1-based catalogue index (0 = Auto).
import 'package:flutter/material.dart';
import 'motion.dart';
import '../utils/category_icon_catalog.dart';
import 'shared_widgets.dart';

Future<int?> showCategoryIconPicker(
  BuildContext context, {
  required int selected,
  required Color color,
  String name = '',
  String? parentName,
  String type = 'expense',
}) {
  return showModalBottomSheet<int>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _IconPickerSheet(
        selected: selected,
        color: color,
        name: name,
        parentName: parentName,
        type: type),
  );
}

class _IconPickerSheet extends StatefulWidget {
  final int selected;
  final Color color;
  final String name;
  final String? parentName;
  final String type;
  const _IconPickerSheet(
      {required this.selected,
      required this.color,
      required this.name,
      required this.parentName,
      required this.type});

  @override
  State<_IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends State<_IconPickerSheet> {
  String _q = '';

  bool _matches(int i) {
    if (_q.isEmpty) return true;
    final o = kCategoryIconOptions[i];
    final hay =
        '${o.label} ${o.keywords} ${iconGroupAt(i)}'.toLowerCase();
    return _q
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .every(hay.contains);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auto = suggestCategoryIconIndex(widget.name,
        parentName: widget.parentName, type: widget.type);
    final byGroup = <String, List<int>>{};
    for (var i = 0; i < kCategoryIconOptions.length; i++) {
      if (_matches(i)) (byGroup[iconGroupAt(i)] ??= []).add(i);
    }
    Widget cell(int i) {
      final o = kCategoryIconOptions[i];
      final sel = widget.selected == i + 1;
      return Tooltip(
        message: o.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pop(context, i + 1),
          child: Container(
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: sel ? 0.28 : 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: widget.color.withValues(alpha: sel ? 0.95 : 0.25)),
            ),
            child: Icon(o.icon, size: 22, color: widget.color),
          ),
        ),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, MediaQuery.of(context).viewInsets.bottom),
        child: Column(children: [
          TextField(
            key: const Key('iconSearch'),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search icons (oil, fuel, internet, gym...)',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _q = v.trim()),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ActionChip(
              key: const Key('iconAuto'),
              avatar: Icon(Icons.auto_awesome_outlined,
                  size: 16, color: cs.primary),
              label: Text(auto > 0
                  ? 'Auto: ${kCategoryIconOptions[auto - 1].label}'
                  : 'Auto (based on name)'),
              side: BorderSide(
                  color: cs.primary
                      .withValues(alpha: widget.selected == 0 ? 0.9 : 0.3)),
              onPressed: () => Navigator.pop(context, 0),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: byGroup.isEmpty
                ? const Center(child: Text('No icons match'))
                : CustomScrollView(slivers: [
                    for (final g in kIconGroupOrder)
                      if (byGroup[g] != null) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 0, 8),
                            child: Text(g,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: cs.onSurface
                                        .withValues(alpha: 0.6))),
                          ),
                        ),
                        SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 6,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8),
                          delegate: SliverChildBuilderDelegate(
                              (_, k) => cell(byGroup[g]![k]),
                              childCount: byGroup[g]!.length),
                        ),
                      ],
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ]),
          ),
        ]),
      ),
    );
  }
}
