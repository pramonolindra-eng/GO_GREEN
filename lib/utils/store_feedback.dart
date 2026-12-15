import 'package:flutter/material.dart';

import '../state/app_store.dart';
import '../widgets/app_snackbar.dart';

/// Menjalankan aksi async pada [AppStore] (refresh/pagination) lalu
/// menampilkan pesan error terakhir sebagai SnackBar bila ada.
Future<void> runStoreActionWithFeedback(
  BuildContext context,
  AppStore store,
  Future<void> Function() action,
) async {
  await action();
  if (!context.mounted) return;
  final error = store.lastError;
  if (error == null) return;
  store.clearLastError();
  AppSnackBar.error(context, error);
}
