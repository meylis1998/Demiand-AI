import 'dart:async';

import 'package:demiand_ai/core/config/app_config.dart';
import 'package:demiand_ai/core/config/environment.dart';
import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/error/error_handler.dart';
import 'package:demiand_ai/core/services/analytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Bloc observer for logging state changes
class AppBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (kDebugMode) {
      debugPrint('onCreate: ${bloc.runtimeType}');
    }
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint('onChange: ${bloc.runtimeType}');
      debugPrint('  currentState: ${change.currentState}');
      debugPrint('  nextState: ${change.nextState}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    if (kDebugMode) {
      debugPrint('onError: ${bloc.runtimeType}');
      debugPrint('  error: $error');
      debugPrint('  stackTrace: $stackTrace');
    }
    ErrorHandler.instance.handleException(error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    if (kDebugMode) {
      debugPrint('onClose: ${bloc.runtimeType}');
    }
  }
}

/// Bootstraps the application
Future<void> bootstrap({
  required FutureOr<Widget> Function() builder,
  Environment environment = Environment.dev,
}) async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Configure dependencies (this also registers AppConfig)
  await configureDependencies(environment);

  // Initialize analytics
  final config = getIt<AppConfig>();
  if (config.enableAnalytics) {
    await getIt<AnalyticsService>().initialize();
  }

  // Set up Bloc observer
  Bloc.observer = AppBlocObserver();

  // Run app with error handling
  await runZonedGuarded(
    () async {
      // Handle Flutter errors
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        ErrorHandler.instance.handleException(
          details.exception,
          details.stack,
        );
      };

      // Handle async errors
      PlatformDispatcher.instance.onError = (error, stack) {
        ErrorHandler.instance.handleException(error, stack);
        return true;
      };

      runApp(await builder());
    },
    ErrorHandler.instance.handleException,
  );
}
