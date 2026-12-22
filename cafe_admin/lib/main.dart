import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await EasyLocalization.ensureInitialized();
    await Api.instance.load();
  } catch (e) {
    // لەجیاتی شاشەیەکی ڕەش، هۆکارەکە پیشان بدە
    runApp(StartupError(error: e));
    return;
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ckb'), Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ckb'),
      startLocale: const Locale('ckb'),
      child: const MyApp(),
    ),
  );
}

class StartupError extends StatelessWidget {
  final Object error;
  const StartupError({super.key, required this.error});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: SelectableText('Startup error:\n\n$error')),
          ),
        ),
      );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;

    return ValueListenableBuilder<bool>(
      valueListenable: Api.instance.loggedIn,
      builder: (context, loggedIn, _) => MaterialApp(
        // گۆڕینی زمان یان چوونەدەرەوە هەموو شاشەکان لە سەرەتاوە دروست دەکاتەوە
        key: ValueKey('$lang-$loggedIn'),
        debugShowCheckedModeBanner: false,
        title: 'Cafe Admin',
        localizationsDelegates: [
          ...context.localizationDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: context.supportedLocales,
        // Flutter خۆی پشتگیری ckb ناکات، بۆیە ویجێتە ئامادەکان عەرەبی بەکاردەهێنن
        locale: lang == 'ckb' ? const Locale('ar') : context.locale,
        theme: buildTheme(),
        builder: (context, child) => Directionality(
          textDirection: lang == 'en' ? ui.TextDirection.ltr : ui.TextDirection.rtl,
          child: child!,
        ),
        home: loggedIn ? const HomeShell() : const LoginScreen(),
      ),
    );
  }
}
