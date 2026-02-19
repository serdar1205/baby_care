import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/locator.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();

  await initLocator();
  runApp(App());
}


