import 'package:flutter/services.dart';

const _platformChannel = MethodChannel('brdysch_cards/platform');

Future<bool> shareInviteText({required String title, required String text}) async {
  try {
    final res = await _platformChannel.invokeMethod<bool>('shareText', {
      'title': title,
      'text': text,
    });
    return res ?? true;
  } on MissingPluginException {
    return false;
  } catch (_) {
    return false;
  }
}
