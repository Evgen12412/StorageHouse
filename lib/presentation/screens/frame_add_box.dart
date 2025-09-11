import 'package:flutter/material.dart';
import 'package:kladovka/presentation/widgets/App_drawer.dart';
import 'package:kladovka/presentation/widgets/Button_custom.dart';
import 'package:kladovka/presentation/widgets/Button_next.dart';
import 'package:kladovka/presentation/widgets/ImageWavePainter.dart';
import 'dart:ui' as ui;

class FrameAddBox extends StatefulWidget {
  const FrameAddBox({super.key});

  @override
  State<FrameAddBox> createState() => _FrameAddBoxState();
}

class _FrameAddBoxState extends State<FrameAddBox> {
  ui.Image? _backgroundImage;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? _selectedStatus;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final data = await DefaultAssetBundle.of(context)
          .load('assets/images/foto.png');
      final bytes = data.buffer.asUint8List();
      final image = await decodeImageFromList(bytes);
      
      setState(() {
        _backgroundImage = image;
      });
    } catch (e) {
      print('Ошибка загрузки изображения: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final waveHeight = screenHeight / 3;

    return MaterialApp( // Добавлен MaterialApp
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
            
            // Основной контент со скроллом
            Positioned(
              top: waveHeight,
              left: 0,
              right: 0,
              bottom: 0,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        '📦 Добавить коробку',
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
                            // Поле для имени коробки
                            TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Имя коробки',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            
                            // Выбор статуса
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Статус:',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _buildStatusChip('Пустой', Icons.inventory),
                                    _buildStatusChip('Заполнен', Icons.check_box),
                                    _buildStatusChip('Есть место', Icons.space_bar),
                                  ],
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Поле для комментария
                            TextField(
                              controller: _commentController,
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

                            ButtonCustom(
                              onPressed: () {}, 
                              text: "Выберите хранилище", 
                              icon: Icons.storage,
                            ),
                            const SizedBox(height: 20),

                            ButtonCustom(
                              onPressed: () {
                                if (_nameController.text.isNotEmpty && _selectedStatus != null) {
                                  _createBox();
                                }
                              }, 
                              text: "Создать", 
                              icon: Icons.create,
                            ),
                            const SizedBox(height: 20),
                            
                            ButtonNext(
                              onPressed: () {
                                // Действие для кнопки "Далее"
                              },
                            ),
                            
                            const SizedBox(height: 40),
                            
                            if (isLoading)
                              const CircularProgressIndicator(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        endDrawer: const AppDrawer(),
      ),
    );
  }

  Widget _buildStatusChip(String status, IconData icon) {
    final isSelected = _selectedStatus == status;
    
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(status),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
      selectedColor: Colors.green.shade100,
      labelStyle: TextStyle(
        color: isSelected ? Colors.green.shade800 : Colors.black87,
      ),
    );
  }

  void _createBox() {
    setState(() {
      isLoading = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        isLoading = false;
      });
      
      String message = 'Коробка "${_nameController.text}" создана!\nСтатус: $_selectedStatus';
      if (_commentController.text.isNotEmpty) {
        message += '\nКомментарий: ${_commentController.text}';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
      
      // Очищаем поля после создания
      _nameController.clear();
      _commentController.clear();
      setState(() {
        _selectedStatus = null;
      });
    });
  }
}