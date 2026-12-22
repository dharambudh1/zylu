import 'dart:async';

import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// Triggers an offline queue flush whenever the app resumes from background.
class BackgroundSyncCoordinator with WidgetsBindingObserver {
  BackgroundSyncCoordinator({
    required this.onResumeFlush,
    this.minInterval = AppConstants.syncResumeCooldown,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<void> Function() onResumeFlush;
  final Duration minInterval;
  final DateTime Function() _clock;

  bool _attached = false;
  DateTime? _lastFlushAt;

  void attach() {
    if (_attached) return;
    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  void detach() {
    if (!_attached) return;
    WidgetsBinding.instance.removeObserver(this);
    _attached = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = _clock();
    if (_lastFlushAt != null && now.difference(_lastFlushAt!) < minInterval) {
      return;
    }
    _lastFlushAt = now;
    unawaited(onResumeFlush());
  }
}
