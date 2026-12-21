import 'dart:async';

import 'package:zerohunger/data/store_hours.dart';

/// Jam buka toko dimatikan untuk semua test agar hasilnya tidak bergantung
/// pada jam eksekusi. Test khusus jam buka menyalakannya sendiri.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  StoreHours.enforced = false;
  await testMain();
}
