import 'package:flutter/material.dart';
import 'app.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(Shoes_App(prefs: prefs));
}
