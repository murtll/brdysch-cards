import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';

QueryExecutor openAppDatabaseConnection() {
  return DatabaseConnection.delayed(Future(() async {
    final result = await WasmDatabase.open(
      databaseName: 'brdysch_cards',
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
    );
    if (result.missingFeatures.isNotEmpty) {
      debugPrint(
        'Drift web storage=${result.chosenImplementation.name}, '
        'missingFeatures=${result.missingFeatures.map((e) => e.name).join(",")}',
      );
    }
    return result.resolvedExecutor;
  }));
}
