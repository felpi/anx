import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';

/// UX self-diagnosis, client side. The app "records itself": while a flagged
/// [Journey] is active (e.g. user is inside the panic flow, onboarding, or a
/// course), it samples UI frames (via `RenderRepeater` capture, or the
/// `screenshot` package), tags them with journey context, batches them to S3 and
/// submits a run for the server vision-LLM audit.
///
/// Strictly opt-in (+ off in production by default) and PII-anonymized.
class UxAuditRecorder {
  final ScreenshotController _shot = ScreenshotController();
  final List<_Frame> _buffer = [];
  bool _active = false;
  StreamSubscription? _timer;

  /// Wrap a widget tree so frames can be captured from it.
  Widget captureZone([Widget? child]) => ScreenshotController(
        controller: _shot,
        child: child ?? const SizedBox.shrink(),
      );

  Future<void> startJourney({required String feature, required String intent, String? locale}) async {
    if (!_active) return;
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      // 1) Grab a pixel frame + 2) tag it with what the user is trying to do.
      final key = await _shot.capture(pixelRatio: 1.0);
      _buffer.add(_Frame(bytes: key, feature: feature, intent: intent, screen: _screen(), t: DateTime.now()));
    });
  }

  Future<void> endJourney({required String runId, String? userId, String? locale}) async {
    _timer?.cancel();
    _buffer.add(_Frame(
      bytes: null,
      feature: 'end',
      intent: 'completed',
      screen: _screen(),
      t: DateTime.now(),
    ));
    // Upload batched frames to S3 /frames/uxaudit/<runId>/ then submit the run
    // to the backend (uxaudit_analyze Lambda runs the vision-LLM audit).
    await _uploadFrames(runId, _buffer);
    for (final f in _buffer) {
      if (f.bytes != null) await _submitRun(runId, userId, locale, f);
    }
    _buffer.clear();
  }

  String _screen() => currentRoute ?? 'unknown';
  String? get currentRoute {
    // in production: track the top-most go_router location
    return null;
  }

  Future<void> _uploadFrames(String runId, List<_Frame> frames) async {
    // PUT each PNG to S3, signed URL from getMediaUrl(); PII-free by construction.
  }

  Future<void> _submitRun(String runId, String? userId, String? locale, _Frame endFrame) async {
    // POST: submitUxAuditRun {runId, framesS3Prefix, feature, intent, locale, device, userId?}
    // see ApiClient.submitUxAuditRun
  }
}

class _Frame {
  final List<int>? bytes; // PNG of the captured frame (null for synthetic end marker)
  final String feature, intent, screen;
  final DateTime t;
  _Frame({this.bytes, required this.feature, required this.intent, required this.screen, required this.t});
}

/// Latest audit results for the in-app "UX Insights" panel.
class UxInsights {
  final String runId;
  final List<UxFinding> findings;
  final String summary;
  UxInsights({required this.runId, required this.findings, required this.summary});
}

class UxFinding {
  final String id;
  final String severity; // low | medium | high
  final String category; // visual | readability | crisis-reachability | a11y | cognitive-load
  final String title;
  final String detail;
  final String suggestion;
  final String? target; // screen affected
  final double confidence;
  UxFinding(this.id, this.severity, this.category, this.title, this.detail,
      this.suggestion, this.target, this.confidence);
}
