import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/bootstrap.dart';
import 'core/assets/app_assets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(AppAssets.interLicense);
    yield LicenseEntryWithLineBreaks([AppAssets.interFamily], license);
  });
  runApp(const AppBootstrap());
}
