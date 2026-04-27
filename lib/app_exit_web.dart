import 'package:web/web.dart' as web;

Future<void> closeApp() async {
  try {
    web.window.close();
  } catch (_) {
    // Browsers often block script-initiated close for tabs they did not open.
  }

  try {
    web.window.location.replace('about:blank');
  } catch (_) {
    // Ignore if navigation is blocked.
  }
}