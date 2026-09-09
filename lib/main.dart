import 'dart:async';
import 'dart:ui';


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core/constants.dart';
import 'data/services/prayer_notification_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'logic/blocs/prayer_cubit.dart';
import 'logic/blocs/radio_bloc.dart';
import 'logic/blocs/recording_bloc.dart';
import 'presentation/screens/radio_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Radio Suara Nabawiy',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'mipmap/ic_launcher',
  );

  // Inisialisasi locale id_ID untuk intl
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi service notifikasi jadwal sholat (non-blocking)
  PrayerNotificationService().init();

  // Force portrait orientation for a radio app
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar to blend with the gradient
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  ));

  // Global error handler so uncaught errors don't cause a white screen.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('[PlatformDispatcher] Uncaught error: $error');
    return true;
  };

  runApp(const SuaraNabawiyApp());
}

/// Root widget of the Suara Nabawiy Online radio application.
class SuaraNabawiyApp extends StatelessWidget {
  const SuaraNabawiyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RadioBloc()),
        BlocProvider(create: (_) => RecordingBloc()),
        BlocProvider(create: (_) => PrayerCubit()..loadSchedule()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: 'Roboto',
        ),
        home: const RadioScreen(),
      ),
    );
  }
}
