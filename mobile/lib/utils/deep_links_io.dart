import 'package:flutter/services.dart';

const _platformChannel = MethodChannel('brdysch_cards/platform');

Future<String?> consumeInitialDeepLink() async {
  try {
    return await _platformChannel.invokeMethod<String>('getInitialLink');
  } on MissingPluginException {
    return null;
  } catch (_) {
    return null;
  }
}

void listenToDeepLinks(void Function(String link) onLink) {
  _platformChannel.setMethodCallHandler((call) async {
    if (call.method == 'onDeepLink' && call.arguments is String) {
      onLink(call.arguments as String);
    }
  });
}
