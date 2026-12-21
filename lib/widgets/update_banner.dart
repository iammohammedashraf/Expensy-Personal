// note: the mark in the home header, and the card behind it. It asks once when
// the app opens (the service throttles the ask), and stays quiet unless there is
// a newer build. With the self-updater compiled out it draws nothing at all.
import 'package:flutter/material.dart';

import '../screens/whats_new_screen.dart';
import '../services/update_service.dart';
import '../utils/build_flags.dart';
import 'update_card.dart';

class UpdateBanner extends StatefulWidget {
  final UpdateService? service;
  const UpdateBanner({super.key, this.service});

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  late final UpdateService _service = widget.service ?? UpdateService();
  UpdateRelease? _release;

  @override
  void initState() {
    super.initState();
    if (kSelfUpdaterEnabled) _check();
  }

  Future<void> _check() async {
    final check = await _service.check();
    if (!mounted || check.release == null) return;
    setState(() => _release = check.release);
  }

  Future<void> _open() async {
    final release = _release;
    if (release == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: UpdateSheet(service: _service, release: release),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kSelfUpdaterEnabled || _release == null) return const SizedBox.shrink();
    return UpdateMark(onTap: _open);
  }
}
