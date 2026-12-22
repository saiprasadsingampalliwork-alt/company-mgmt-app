import 'package:flutter/material.dart';

import 'app.dart';
import 'data/session_store.dart';
import 'state/app_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final model = AppModel(sessions: SecureSessionStore());
  runApp(AppScope(model: model, child: const ConnectsApp()));
  model.restore();
}
