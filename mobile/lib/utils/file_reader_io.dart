import 'dart:io';

Future<String> readTextFileFromPath(String path) => File(path).readAsString();
