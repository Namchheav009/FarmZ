import 'package:flutter/material.dart';

export 'app/app.dart';
import 'app/app.dart';
import 'core/config/app_config.dart';

void main() => runApp(AgriLinkApp(config: AppConfig.fromEnvironment()));
