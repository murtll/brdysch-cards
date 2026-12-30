import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _platformChannel = MethodChannel('brdysch_cards/platform');

Future<bool> exportCsvFile({required String filename, required String content}) async {
  try {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, filename));
    await file.writeAsBytes(utf8.encode(content), flush: true);
    final res = await _platformChannel.invokeMethod<bool>('shareFile', {
      'path': file.path,
      'mimeType': 'text/csv',
      'subject': filename,
    });
    return res ?? true;
  } on MissingPluginException {
    return false;
  }
}
