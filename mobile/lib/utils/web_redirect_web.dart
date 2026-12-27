import 'package:web/web.dart' as web;

void redirectBrowserTo(String url) {
  web.window.location.assign(url);
}
