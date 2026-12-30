String buildInviteUrl(String appBaseUrl, String token) {
  final base = appBaseUrl.endsWith('/') ? appBaseUrl.substring(0, appBaseUrl.length - 1) : appBaseUrl;
  return '$base/join/${Uri.encodeComponent(token)}';
}

String? extractInviteToken(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  // Raw token without scheme/slashes
  if (!trimmed.contains('/') && !trimmed.contains('?') && !trimmed.contains(':')) {
    if (RegExp(r'^[A-Za-z0-9_-]{4,128}$').hasMatch(trimmed)) {
      return trimmed;
    }
    return null;
  }

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;

  final joinQuery = uri.queryParameters['join'];
  if (joinQuery != null && RegExp(r'^[A-Za-z0-9_-]{4,128}$').hasMatch(joinQuery.trim())) {
    return joinQuery.trim();
  }

  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  // brdyschcards://join/<token> parses host='join', pathSegments=['<token>']
  if (uri.host == 'join' && segments.isNotEmpty) {
    final cand = segments.first.trim();
    if (RegExp(r'^[A-Za-z0-9_-]{4,128}$').hasMatch(cand)) return cand;
  }

  final idx = segments.indexOf('join');
  if (idx != -1 && idx + 1 < segments.length) {
    final cand = segments[idx + 1].trim();
    if (RegExp(r'^[A-Za-z0-9_-]{4,128}$').hasMatch(cand)) return cand;
  }

  return null;
}
