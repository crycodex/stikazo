import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/app.dart';
import 'package:stikazo/app/licenses.dart';

void main() {
  registerExtraLicenses();
  runApp(const ProviderScope(child: StikazoApp()));
}
