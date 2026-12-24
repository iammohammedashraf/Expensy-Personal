// lib/services/bank_sms.dart
//
// The phone's inbox, as far as the bank reader needs it.
//
// Two ways exist to hear what a bank says about a card: read the SMS the bank
// sends, or listen to the notifications the bank's own app posts. This stage
// takes the SMS road, because it is the one that asks least of him: one system
// dialog ("allow Qirsh to read your messages") against a walk through Settings
// to switch on notification access for this app, and - the part that decides
// it - the inbox already holds the messages that arrived before he installed
// this build, while a notification listener can only start from the moment it
// is switched on. The notification road is left for a later stage; the
// ingestion and the review do not care which road a message came from.
//
// The native side (android/app/src/main/kotlin/com/ma/expensy/MainActivity.kt,
// channel "qirsh/bank_sms") returns rows exactly as the provider holds them.
// Nothing here filters by sender: that decision belongs to the configured
// sender list, which lives in settings and can change without the phone
// knowing. The rows this class hands back that match nothing are dropped by
// the caller and never stored.

import 'package:flutter/services.dart';

/// One message as it sits in the phone's inbox.
class BankInboxMessage {
  /// The phone's own id for the message, or '' when the platform could not
  /// name it (the caller then derives one from the content).
  final String platformId;
  final String sender;
  final String body;
  final DateTime receivedAt;

  const BankInboxMessage({
    required this.platformId,
    required this.sender,
    required this.body,
    required this.receivedAt,
  });

  static BankInboxMessage? fromMap(Map<dynamic, dynamic> m) {
    final body = (m['body'] as String?) ?? '';
    if (body.trim().isEmpty) return null;
    final ms = (m['dateMs'] as num?)?.toInt() ?? 0;
    return BankInboxMessage(
      platformId: (m['id'] as String?) ?? '',
      sender: (m['address'] as String?) ?? '',
      body: body,
      receivedAt: ms > 0
          ? DateTime.fromMillisecondsSinceEpoch(ms)
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// The channel to Android, and the one place that knows its method names.
class BankSms {
  BankSms._();

  static const MethodChannel _channel = MethodChannel('qirsh/bank_sms');

  /// Whether the app may read the inbox right now.
  static Future<bool> hasPermission() async {
    try {
      return await _channel.invokeMethod<bool>('hasPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Every test and every desktop build lands here. The reader says so
      // rather than pretending the phone refused.
      return false;
    }
  }

  /// Asks the system for the permission. True only when it was granted: a
  /// refusal, a dismissal and a platform without the channel all read false,
  /// and the screen offers the system settings page for the refusal case.
  static Future<bool> requestPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// The inbox, newest first, back to [since]. [limit] bounds one read so a
  /// phone with years of messages cannot make the first scan slow.
  static Future<List<BankInboxMessage>> read({
    required DateTime since,
    int limit = 800,
  }) async {
    try {
      final rows = await _channel.invokeListMethod<dynamic>('readMessages', {
        'sinceMs': since.millisecondsSinceEpoch,
        'limit': limit,
      });
      if (rows == null) return const [];
      return rows
          .whereType<Map<dynamic, dynamic>>()
          .map(BankInboxMessage.fromMap)
          .whereType<BankInboxMessage>()
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  /// Opens the system page where a refused permission is granted. Only used
  /// after a refusal: the dialog itself cannot be shown twice by the app.
  static Future<void> openSettings() async {
    try {
      await _channel.invokeMethod('openSettings');
    } on PlatformException {
      // Nothing to do: the screen keeps saying what to switch on.
    } on MissingPluginException {
      // Desktop and tests: no settings page to open.
    }
  }
}
