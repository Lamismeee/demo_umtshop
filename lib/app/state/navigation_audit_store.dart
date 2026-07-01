import 'package:flutter/foundation.dart';

enum NavigationEventKind {
  redirect,
  navigate,
  deepLink,
  auth,
  popResult,
}

class NavigationEvent {
  const NavigationEvent({
    required this.timestamp,
    required this.kind,
    required this.summary,
    this.from,
    this.to,
    this.detail,
  });

  final DateTime timestamp;
  final NavigationEventKind kind;
  final String summary;
  final String? from;
  final String? to;
  final String? detail;

  String get timeLabel {
    final time = timestamp;
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }
}

class NavigationAuditStore extends ChangeNotifier {
  static const int maxEvents = 50;

  final List<NavigationEvent> _events = [];

  List<NavigationEvent> get events => List.unmodifiable(_events);

  void log({
    required NavigationEventKind kind,
    required String summary,
    String? from,
    String? to,
    String? detail,
  }) {
    _events.insert(
      0,
      NavigationEvent(
        timestamp: DateTime.now(),
        kind: kind,
        summary: summary,
        from: from,
        to: to,
        detail: detail,
      ),
    );

    if (_events.length > maxEvents) {
      _events.removeLast();
    }

    notifyListeners();
  }

  void clear() {
    if (_events.isEmpty) return;
    _events.clear();
    notifyListeners();
  }
}
