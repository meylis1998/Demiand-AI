import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/localization/localization.dart';
import 'package:demiand_ai/core/router/app_router.dart';
import 'package:demiand_ai/core/theme/app_theme.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Root application widget
class DemiandApp extends StatelessWidget {
  /// Creates a DemiandApp
  const DemiandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: _buildBlocProviders(),
      child: const _AppView(),
    );
  }

  List<BlocProvider<dynamic>> _buildBlocProviders() {
    return [
      // Auth BLoC - global auth state management
      BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),

      // Localization BLoC - global locale management
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc()..add(const LoadSavedLocaleEvent()),
      ),
    ];
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final router = getIt<AppRouter>().router;

    return BlocBuilder<LocalizationBloc, LocalizationState>(
      builder: (context, localizationState) {
        return MaterialApp.router(
          title: 'Demiand AI',
          debugShowCheckedModeBanner: false,

          // Theme
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,

          // Routing
          routerConfig: router,

          // Localization
          locale: localizationState.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ru'),
          ],
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // Builder for global overlays
          builder: (context, child) {
            return MediaQuery(
              // Prevent text scaling beyond 1.2x for accessibility
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  MediaQuery.of(context).textScaler.scale(1).clamp(0.8, 1.2),
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
