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
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
            color: Colors.grey[600],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    // Адаптивная высота волны на основе размера экрана
    final waveHeight = isSmallScreen 
        ? screenHeight * 0.25 
        : (isTablet ? screenHeight * 0.35 : screenHeight / 3);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            "Кладовка",
            style: TextStyle(
              fontSize: isSmallScreen ? 20 : (isTablet ? 28 : 24),
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFF8C8C8C),
          actions: [
            IconButton(
              icon: Icon(
                Icons.more_vert,
                size: isSmallScreen ? 20 : 24,
              ),
              onPressed: () {
                _scaffoldKey.currentState?.openEndDrawer();
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: screenHeight - 
                MediaQuery.of(context).padding.top - 
                kToolbarHeight,
            ),
            child: Stack(
              children: [
                // Волна с фоновой картинкой
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: CustomPaint(
                    painter: ImageWavePainter(image: _backgroundImage),
                    size: Size(screenWidth, waveHeight),
                  ),
                ),
            
                // Основной контент
                Positioned(
                  top: waveHeight,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 12 : (isTablet ? 32 : 16),
                      vertical: isSmallScreen ? 16 : (isTablet ? 24 : 20),
                    ),
                    child: Column(
                      children: <Widget>[
                        Column(
                          children: [
                            // Статус Rust бэкенда
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isSmallScreen ? 6 : 8, 
                                vertical: isSmallScreen ? 3 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: rustAvailable ? Colors.green.shade100 : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    rustAvailable ? Icons.check_circle : Icons.warning,
                                    size: isSmallScreen ? 14 : 16,
                                    color: rustAvailable ? Colors.green.shade700 : Colors.orange.shade700,
                                  ),
                                  SizedBox(width: isSmallScreen ? 3 : 4),
                                  Text(
                                    rustAvailable ? 'Rust бэкенд активен' : 'Rust бэкенд недоступен',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                                      color: rustAvailable ? Colors.green.shade700 : Colors.orange.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: isSmallScreen ? 12 : (isTablet ? 20 : 16)),
                            Text(
                              "Вы выбрали:",
                              style: TextStyle(
                                fontSize: isSmallScreen ? 16 : (isTablet ? 20 : 18),
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: isSmallScreen ? 6 : 8),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isSmallScreen ? 8 : (isTablet ? 24 : 16),
                              ),
                              child: Text(
                                folderName,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 18 : (isTablet ? 24 : 20),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (selectedFolderPath != "Пусто") ...[
                              Padding(
                                padding: EdgeInsets.only(
                                  top: isSmallScreen ? 6 : 8,
                                  left: isSmallScreen ? 8 : (isTablet ? 24 : 16),
                                  right: isSmallScreen ? 8 : (isTablet ? 24 : 16),
                                ),
                                child: Text(
                                  selectedFolderPath,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              // Информация об анализе папки
                              if (folderAnalysis != null) ...[
                                SizedBox(height: isSmallScreen ? 12 : (isTablet ? 20 : 16)),
                                Container(
                                  margin: EdgeInsets.symmetric(
                                    horizontal: isSmallScreen ? 8 : (isTablet ? 24 : 16),
                                  ),
                                  padding: EdgeInsets.all(isSmallScreen ? 8 : (isTablet ? 16 : 12)),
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
                                          fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 6 : 8),
                                      isSmallScreen
                                        ? Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                children: [
                                                  _buildStatItem('Файлы', folderAnalysis!.totalFiles.toString()),
                                                  _buildStatItem('Папки', folderAnalysis!.totalDirs.toString()),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              _buildStatItem('Размер', EnhancedFileService.formatFileSize(folderAnalysis!.totalSize)),
                                            ],
                                          )
                                        : Row(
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
                        SizedBox(height: isSmallScreen ? 24 : (isTablet ? 40 : 32)),
                        isLoading 
                            ? CircularProgressIndicator(
                                strokeWidth: isSmallScreen ? 2 : 3,
                              )
                            : ButtonChoice(onPressed: _pickFolder),
                        SizedBox(height: isSmallScreen ? 24 : (isTablet ? 40 : 32)),
                        ButtonNext(
                          onPressed: selectedFolderPath != "Пусто" 
                              ? () {
                                  // Действие при нажатии "Далее"
                                  print("Переход с выбранной папкой: $selectedFolderPath");
                                }
                              : null,
                        ),
                        SizedBox(height: isSmallScreen ? 40 : (isTablet ? 60 : 50)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        endDrawer: const AppDrawer(),
      ),
    );
  }
}