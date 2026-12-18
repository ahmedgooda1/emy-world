import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/palette.dart';
import 'core/strings.dart';
import 'domain/game_state.dart';
import 'state/providers.dart';
import 'ui/game_screen.dart';
import 'ui/theme.dart';

class EmyWorldApp extends StatelessWidget {
  const EmyWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: S.appTitle,
      debugShowCheckedModeBanner: false,
      theme: emyTheme(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<Object>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const BootGate(),
    );
  }
}

class BootGate extends ConsumerWidget {
  const BootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<GameState?> save = ref.watch(startupSaveProvider);
    return save.when(
      data: (GameState? state) => GameScreen(saved: state),
      loading: () => const SplashView(),
      error: (Object error, StackTrace stack) => const GameScreen(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[EmyColors.skyTop, EmyColors.skyMid, EmyColors.horizon],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('🏡', style: TextStyle(fontSize: 54)),
              SizedBox(height: 10),
              Text(
                S.appTitle,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFF8E8),
                ),
              ),
              SizedBox(height: 8),
              Text(S.appTagline, style: TextStyle(color: Color(0xCCFFF8E8))),
            ],
          ),
        ),
      ),
    );
  }
}
