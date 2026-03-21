import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/app_open_count.dart';

/// Shows a Tally questionnaire in a full-screen dialog with WebView.
/// Records submission in SharedPreferences so it won't show again.
/// Set TALLY_FORM_URL in .env (e.g. https://tally.so/r/xxxxx)
class TallyQuestionnaireDialog {
  static const String _defaultUrl = 'https://tally.so/r/lbAxvB';

  static String get formUrl =>
      dotenv.env['TALLY_FORM_URL'] ?? _defaultUrl;

  static Future<void> show(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const _TallyQuestionnairePage(),
      ),
    );
  }
}

class _TallyQuestionnairePage extends StatefulWidget {
  const _TallyQuestionnairePage();

  @override
  State<_TallyQuestionnairePage> createState() => _TallyQuestionnairePageState();
}

class _TallyQuestionnairePageState extends State<_TallyQuestionnairePage> {
  late final WebViewController _controller;

  /// Listens for Tally.FormSubmitted via postMessage (embed/iframe) or custom event (custom domain).
  static const _tallyFormSubmittedListener = r'''
    (function() {
      if (!window.TallyEvent || !window.TallyEvent.postMessage) return;
      function notify(data) {
        try {
          window.TallyEvent.postMessage(JSON.stringify({event: "FormSubmitted", raw: data}));
        } catch (e) {}
      }
      window.addEventListener("message", function(e) {
        try {
          var data = e && e.data;
          if (!data) return;
          var str = typeof data === "string" ? data : JSON.stringify(data);
          if (str.indexOf("Tally.FormSubmitted") !== -1) notify(str);
        } catch (err) {}
      });
      window.addEventListener("Tally.FormSubmitted", function(e) {
        try {
          notify(JSON.stringify(e.detail || {}));
        } catch (err) {}
      });
    })();
  ''';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _initController();
  }

  Future<void> _initController() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.addJavaScriptChannel(
      'TallyEvent',
      onMessageReceived: (JavaScriptMessage message) async {
        if (kDebugMode) {
          debugPrint('[TallyEvent] received: ${message.message}');
        }
        try {
          final data = message.message;
          if (data.contains('FormSubmitted')) {
            await AppOpenCount.markQuestionnaireSubmitted();
            if (mounted) Navigator.of(context).pop();
          }
        } catch (e) {
          if (kDebugMode) debugPrint('[TallyEvent] error: $e');
        }
      },
    );
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (String url) {
          if (kDebugMode) debugPrint('[Tally] Page finished: $url');
          _controller.runJavaScript(_tallyFormSubmittedListener);
        },
      ),
    );
    await _controller.loadRequest(Uri.parse(TallyQuestionnaireDialog.formUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Survey'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: WebViewWidget(
        controller: _controller,
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<VerticalDragGestureRecognizer>(
            () => VerticalDragGestureRecognizer(),
          ),
          Factory<HorizontalDragGestureRecognizer>(
            () => HorizontalDragGestureRecognizer(),
          ),
        },
      ),
    );
  }
}
