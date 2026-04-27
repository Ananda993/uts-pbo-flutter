import 'dart:io';

import 'package:flutter/services.dart';

Future<void> closeApp() async {
  if (Platform.isAndroid || Platform.isIOS || Platform.isFuchsia) {
    await SystemNavigator.pop();
    return;
  }

  exit(0);
}