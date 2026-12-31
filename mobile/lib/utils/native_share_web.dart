import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> shareInviteText({required String title, required String text}) async {
  try {
    final data = title.isEmpty
        ? web.ShareData(text: text)
        : web.ShareData(title: title, text: text);
    await web.window.navigator.share(data).toDart;
    return true;
  } catch (_) {
    return false;
  }
}
