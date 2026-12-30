import 'package:brdysch_cards/utils/invite_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extractInviteToken handles web URLs, custom scheme URLs, query params, and raw codes', () {
    expect(extractInviteToken('https://cards.brdysch.online/join/k9x2mQ_12-ab'), 'k9x2mQ_12-ab');
    expect(extractInviteToken('brdyschcards://join/k9x2mQ_12-ab'), 'k9x2mQ_12-ab');
    expect(extractInviteToken('https://cards.brdysch.online/?join=k9x2mQ_12-ab'), 'k9x2mQ_12-ab');
    expect(extractInviteToken('k9x2mQ_12-ab'), 'k9x2mQ_12-ab');
    expect(extractInviteToken('https://cards.brdysch.online/decks/123'), isNull);
    expect(extractInviteToken(''), isNull);
  });

  test('buildInviteUrl formats clean join URL', () {
    expect(
      buildInviteUrl('https://cards.brdysch.online/', 'abc_123'),
      'https://cards.brdysch.online/join/abc_123',
    );
  });
}
