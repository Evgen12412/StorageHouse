import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kladovka/presentation/screens/frame_show_list.dart';

void main() {
  // Ensure proper widget binding before running the app
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кладовка',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'), // English
        Locale('ru', 'RU'), // Russian
      ],
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const FrameShowList(),
      // Add navigator key to ensure proper navigation context
      navigatorKey: GlobalKey<NavigatorState>(),
    );
  }
}