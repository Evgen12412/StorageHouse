import 'package:flutter/material.dart';
import 'package:kladovka/presentation/widgets/App_drawer.dart';
import 'package:kladovka/presentation/widgets/Button_custom.dart';
import 'package:kladovka/presentation/widgets/Button_next.dart';
import 'package:kladovka/presentation/widgets/ImageWavePainter.dart';
import 'dart:ui' as ui;

class FrameAddObjects extends StatefulWidget {
  const FrameAddObjects({super.key});

  @override
  State<FrameAddObjects> createState() => _FrameAddObjects();
}

class _FrameAddObjects extends State<FrameAddObjects> {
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
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF4CAF50),
          elevation: 4,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _scaffoldKey.currentState?.openEndDrawer();
              },
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
            ),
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            '➕ Добавить предмет',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                       
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 400),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              ButtonCustom(
                                onPressed: () {}, 
                                text: "Выберите хранилище", 
                                icon: Icons.warehouse,
                                backgroundColor: Colors.blue.shade50,
                                textColor: Colors.blue.shade800,
                                iconColor: Colors.blue.shade700,
                              ),
                              const SizedBox(height: 20),

                              ButtonCustom(
                                onPressed: () {}, 
                                text: "Выберите коробку", 
                                icon: Icons.inventory_2,
                                backgroundColor: Colors.orange.shade50,
                                textColor: Colors.orange.shade800,
                                iconColor: Colors.orange.shade700,
                              ),
                              const SizedBox(height: 20),
                              
                              // Поле для имени предмета
                              TextField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: 'Имя предмета',
                                  labelStyle: TextStyle(color: Colors.grey.shade700),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.green.shade400, width: 2),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 20),
                              
                              // Выбор статуса
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Статус:',
                                    style: TextStyle(
                                      fontSize: 16, 
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade800
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      _buildStatusChip('Важный', Icons.star, Colors.amber),
                                      _buildStatusChip('Не значительный', Icons.check_circle, Colors.blue),
                                      _buildStatusChip('Иногда понадобиться', Icons.access_time, Colors.purple),
                                    ],
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Поле для комментария
                              TextField(
                                controller: _commentController,
                                decoration: InputDecoration(
                                  labelText: 'Комментарий (необязательно)',
                                  labelStyle: TextStyle(color: Colors.grey.shade700),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.green.shade400, width: 2),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                style: const TextStyle(fontSize: 16),
                                maxLines: 3,
                                minLines: 2,
                              ),
                              const SizedBox(height: 20),

                              ButtonCustom(
                                onPressed: () {}, 
                                text: "Сделать фото", 
                                icon: Icons.camera_alt,
                                backgroundColor: Colors.purple.shade50,
                                textColor: Colors.purple.shade800,
                                iconColor: Colors.purple.shade700,
                              ),
                              const SizedBox(height: 20),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_nameController.text.isNotEmpty && _selectedStatus != null) {
                                      _createBox();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade600,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 4,
                                  ),
                                  child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Text(
                                        "Создать",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              
                              ButtonNext(
                                onPressed: () {
                                  // Действие для кнопки "Далее"
                                },
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        endDrawer: const AppDrawer(),
      ),
    );
  }

  Widget _buildStatusChip(String status, IconData icon, Color color) {
    final isSelected = _selectedStatus == status;
    
    return FilterChip(
      label: Text(
        status,
        style: TextStyle(
          color: isSelected ? Colors.white : color,
          fontWeight: FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
      backgroundColor: isSelected ? color : color.withOpacity(0.2),
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected ? Colors.white : color,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      showCheckmark: false,
      side: BorderSide.none,
      elevation: isSelected ? 2 : 0,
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
      
      String message = 'Предмет "${_nameController.text}" создан!\nСтатус: $_selectedStatus';
      if (_commentController.text.isNotEmpty) {
        message += '\nКомментарий: ${_commentController.text}';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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