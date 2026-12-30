import 'package:web/web.dart' as web;

import 'invite_link.dart';

Future<String?> consumeInitialDeepLink() async {
  final current = Uri.base.toString();
  final token = extractInviteToken(current);
  if (token != null) {
    try {
      web.window.history.replaceState(null, '', '/');
    } catch (_) {}
    return current;
  }
  return null;
}

void listenToDeepLinks(void Function(String link) onLink) {}
