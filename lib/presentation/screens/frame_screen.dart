import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:kladovka/presentation/widgets/App_drawer.dart';
import 'package:kladovka/presentation/widgets/Button_choice.dart';
import 'package:kladovka/presentation/widgets/Button_next.dart';
import 'package:kladovka/presentation/widgets/ImageWavePainter.dart';
import 'dart:ui' as ui;



class FrameScreen extends StatefulWidget {
  const FrameScreen({super.key});

  @override
  State<FrameScreen> createState() => _FrameScreenState();
}

class _FrameScreenState extends State<FrameScreen> {
  ui.Image? _backgroundImage;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedFolderPath = "Пусто";
  String folderName = "Пусто";

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final data = await DefaultAssetBundle.of(context)
        .load('assets/images/foto.png');
    final bytes = data.buffer.asUint8List();
    final image = await decodeImageFromList(bytes);
    
    setState(() {
      _backgroundImage = image;
    });
  }

// Простейший вариант без проверки разрешений
Future<void> _pickFolder() async {
  try {
    // Прямой вызов file_picker
    final String? folderPath = await FilePicker.platform.getDirectoryPath();
    
    if (folderPath != null) {
      setState(() {
        selectedFolderPath = folderPath;
        folderName = folderPath.split(RegExp(r'[\\/]')).last;
        if (folderName.isEmpty) folderName = "Папка";
      });
    }
  } catch (e) {
    print('Error: $e');
  }
}

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final waveHeight = screenHeight / 3;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          centerTitle: true,
          title: const Text(
            "Кладовка",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFF8C8C8C),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _scaffoldKey.currentState?.openEndDrawer();
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            // Волна с фоновой картинкой
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CustomPaint(
                painter: ImageWavePainter(image: _backgroundImage),
                size: Size(MediaQuery.of(context).size.width, waveHeight),
              ),
            ),
            
            // Основной контент
            Positioned(
              top: waveHeight,
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(
                child: Column(
                  children: <Widget>[
                    Column(
                      children: [
                        Text(
                          "Вы выбрали:",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          folderName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (selectedFolderPath != "Пусто")
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              selectedFolderPath,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                    Spacer(flex: 1,),
                    ButtonChoice(onPressed: _pickFolder),
                    Spacer(flex: 1,),
                    ButtonNext(
                      onPressed: selectedFolderPath != "Пусто" 
                          ? () {
                              // Действие при нажатии "Далее"
                              print("Переход с выбранной папкой: $selectedFolderPath");
                            }
                          : null,
                    ),
                    Spacer(flex: 2,),
                  ],
                ),
              ),
            ),
          ],
        ),
        endDrawer: const AppDrawer(),
      ),
    );
  }
}