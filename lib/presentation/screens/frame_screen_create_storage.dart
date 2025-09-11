import 'package:flutter/material.dart';
import 'package:kladovka/presentation/widgets/App_drawer.dart';
import 'package:kladovka/presentation/widgets/Button_custom.dart';
import 'package:kladovka/presentation/widgets/Button_next.dart';
import 'package:kladovka/presentation/widgets/ImageWavePainter.dart';
import 'package:kladovka/services/file_service/enhanced_file_service.dart';
import 'package:kladovka/services/rust_service/rust_backend.dart';
import 'dart:ui' as ui;



class FrameScreenCreateStorage extends StatefulWidget {
  const FrameScreenCreateStorage({super.key});

  @override
  State<FrameScreenCreateStorage> createState() => _FrameScreenCreateStorage();
}

class _FrameScreenCreateStorage extends State<FrameScreenCreateStorage> {
  ui.Image? _backgroundImage;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedFolderPath = "Пусто";
  String folderName = "Пусто";
  FolderAnalysis? folderAnalysis;
  bool isLoading = false;
  bool rustAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await EnhancedFileService.initialize();
    setState(() {
      rustAvailable = EnhancedFileService.isRustAvailable;
    });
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
                  children: [
                    Text(
                      '📝 Создать хранилище',
                      style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                      ),
                    const SizedBox(height: 30),
                   Container(
                    width: 300,
                    child: Column(
                      children: [
                        // Поле для имени хранилища
                        TextField(
                          decoration: const InputDecoration(
                            labelText: 'Имя хранилища',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Поле для комментария
                        TextField(
                          decoration: const InputDecoration(
                            labelText: 'Комментарий (необязательно)',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          style: const TextStyle(fontSize: 16),
                          maxLines: 3,
                          minLines: 2,
                        ),
                        const SizedBox(height: 20),

                        ButtonCustom(onPressed: () {}, text: "Создать", icon: Icons.create),
                        const SizedBox(height: 20),
                        ButtonNext(),
                      ],
                    ),
                  ),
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