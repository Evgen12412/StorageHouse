import 'package:flutter/material.dart';
import 'package:kladovka/presentation/widgets/App_drawer.dart';
import 'package:kladovka/presentation/widgets/Button_choice.dart';
import 'package:kladovka/presentation/widgets/Button_next.dart';
import 'package:kladovka/presentation/widgets/ImageWavePainter.dart';
import 'package:kladovka/services/file_service/enhanced_file_service.dart';
import 'package:kladovka/services/rust_service/rust_backend.dart';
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

// Улучшенный метод выбора папки с анализом через Rust
Future<void> _pickFolder() async {
  setState(() {
    isLoading = true;
  });

  try {
    final result = await EnhancedFileService.pickAndAnalyzeFolder();
    
    if (result != null && result['error'] == null) {
      setState(() {
        selectedFolderPath = result['path'];
        folderName = result['name'];
        folderAnalysis = result['analysis'];
      });
    } else if (result != null && result['error'] != null) {
      // Показываем ошибку пользователю
      _showErrorDialog(result['error']);
    }
  } catch (e) {
    print('Error: $e');
    _showErrorDialog('Произошла ошибка при выборе папки: $e');
  } finally {
    setState(() {
      isLoading = false;
    });
  }
}

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ошибка'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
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
                        // Статус Rust бэкенда
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: rustAvailable ? Colors.green.shade100 : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                rustAvailable ? Icons.check_circle : Icons.warning,
                                size: 16,
                                color: rustAvailable ? Colors.green.shade700 : Colors.orange.shade700,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rustAvailable ? 'Rust бэкенд активен' : 'Rust бэкенд недоступен',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: rustAvailable ? Colors.green.shade700 : Colors.orange.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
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
                        if (selectedFolderPath != "Пусто") ...[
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
                          // Информация об анализе папки
                          if (folderAnalysis != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Анализ папки',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _buildStatItem('Файлы', folderAnalysis!.totalFiles.toString()),
                                      _buildStatItem('Папки', folderAnalysis!.totalDirs.toString()),
                                      _buildStatItem('Размер', EnhancedFileService.formatFileSize(folderAnalysis!.totalSize)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                    Spacer(flex: 1,),
                    isLoading 
                        ? const CircularProgressIndicator()
                        : ButtonChoice(onPressed: _pickFolder),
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