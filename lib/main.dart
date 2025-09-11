import 'package:flutter/material.dart';
// import 'package:kladovka/presentation/screens/frame_add_box.dart';
import 'package:kladovka/presentation/screens/frame_add_objects.dart';
import 'package:kladovka/presentation/screens/frame_show_list.dart';
// import 'package:kladovka/presentation/screens/frame_screen.dart';
// import 'package:kladovka/presentation/screens/frame_screen_create_storage.dart';

void main() {
  // runApp(const FrameScreen());
  // runApp(const FrameScreenCreateStorage());
  // runApp(const FrameAddBox());
 runApp(const FrameAddObjects());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кладовка',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
       home: const FrameShowList(),
      // home: const FrameAddObjects(),
    );
  }
}