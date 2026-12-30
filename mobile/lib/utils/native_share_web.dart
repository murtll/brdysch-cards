import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> shareInviteText({required String title, required String text}) async {
  try {
    await web.window.navigator.share(web.ShareData(title: title, text: text)).toDart;
    return true;
  } catch (_) {
    return false;
  }
}
