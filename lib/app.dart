import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'data/services/supabase_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/chalet_provider.dart';
import 'presentation/auth_wrapper.dart';
import 'presentation/web_safe_wrapper.dart';
import 'package:flutter/foundation.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChaletProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar'),
        ],
        locale: const Locale('ar'),
        theme: AppTheme.lightTheme,
        home: kIsWeb ? const WebSafeWrapper() : const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
