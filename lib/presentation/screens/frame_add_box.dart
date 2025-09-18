import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';

class FrameAddBox extends StatefulWidget {
  final String? storageId; // Опциональный ID хранилища
  
  const FrameAddBox({super.key, this.storageId});

  @override
  State<FrameAddBox> createState() => _FrameAddBoxState();
}

class _FrameAddBoxState extends State<FrameAddBox> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _maxCapacityController = TextEditingController();
  
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;
  String? _selectedStorageId;
  String? _selectedStorageName;
  List<Storage> _availableStorages = [];
  final StorageService _storageService = StorageService.instance;
  
  // Image handling
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isImageLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStorageId = widget.storageId;
    // Set the storage name immediately if ID is provided
    if (_selectedStorageId != null) {
      // We'll set the name after loading storages
    }
    _initializeService();
  }

  /// Initializes the storage service
  Future<void> _initializeService() async {
    print('Initializing storage service...');
    try {
      final initialized = await _storageService.initialize();
      print('Storage service initialized: $initialized');
      setState(() {
        _isInitialized = initialized;
        if (!initialized) {
          _error = 'Не удалось инициализировать сервис хранения';
        }
      });
      
      if (initialized) {
        print('Loading storages...');
        await _loadStorages();
      }
    } catch (e) {
      print('Exception initializing service: $e');
      setState(() {
        _error = 'Ошибка инициализации: $e';
        _isInitialized = false;
      });
    }
  }

  Future<void> _loadStorages() async {
    try {
      print('Loading storages...');
      final response = await _storageService.getStorageList();
      print('Storage list response: ${response.success}, count: ${response.data?.length}');
      if (response.success && response.data != null) {
        setState(() {
          _availableStorages = response.data!;
          print('Available storages: ${_availableStorages.length}');
          // Если передан storageId, найдем соответствующее хранилище
          if (_selectedStorageId != null) {
            print('Looking for storage with ID: $_selectedStorageId');
            final storage = _availableStorages.firstWhere(
              (s) => s.id == _selectedStorageId,
              orElse: () => _availableStorages.isNotEmpty ? _availableStorages.first : Storage.empty(),
            );
            print('Found storage: ${storage.name}, ID: ${storage.id}');
            // Only set the name if we found a valid storage
            if (storage.id.isNotEmpty) {
              _selectedStorageName = storage.name;
              print('Set selected storage name to: $_selectedStorageName');
            } else {
              print('Storage not found or empty');
            }
          }
        });
      } else {
        print('Failed to load storages: ${response.error}');
      }
    } catch (e) {
      print('Exception loading storages: $e');
      setState(() {
        _error = 'Ошибка загрузки хранилищ: $e';
      });
    }
  }



  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _maxCapacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Добавить коробку',
          style: TextStyle(
            fontSize: isSmallScreen ? 16 : (isTablet ? 22 : 18),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: isSmallScreen ? 20 : 24,
          ),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              size: isSmallScreen ? 20 : 24,
            ),
            onPressed: _showHelpDialog,
            tooltip: 'Помощь',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            // Карточка с информацией
            _buildInfoCard(),
            // Основное содержимое
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      // Нижняя панель с кнопками
      bottomNavigationBar: BottomAppBar(
        height: isSmallScreen ? 60 : (isTablet ? 80 : 70),
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 8 : (isTablet ? 24 : 16),
        ),
        color: Colors.white,
        surfaceTintColor: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Кнопка отмены
            IconButton(
              icon: Icon(
                Icons.close, 
                color: Colors.red.shade600, 
                size: isSmallScreen ? 24 : (isTablet ? 32 : 28),
              ),
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              tooltip: 'Отмена',
            ),
            
            // Кнопка сохранения (центральная)
            Container(
              decoration: BoxDecoration(
                color: _isValidForm() ? Colors.blue.shade700 : Colors.grey.shade400,
                shape: BoxShape.circle,
                boxShadow: _isValidForm() ? [
                  BoxShadow(
                    color: Colors.blue.shade700.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ] : null,
              ),
              child: IconButton(
                icon: _isLoading 
                    ? SizedBox(
                        width: isSmallScreen ? 16 : 20,
                        height: isSmallScreen ? 16 : 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: isSmallScreen ? 1.5 : 2,
                        ),
                      )
                    : Icon(
                        Icons.save, 
                        color: Colors.white, 
                        size: isSmallScreen ? 24 : (isTablet ? 32 : 28),
                      ),
                onPressed: _isValidForm() && !_isLoading ? _createBox : null,
                tooltip: 'Создать',
              ),
            ),
            
            // Кнопка очистки
            IconButton(
              icon: Icon(
                Icons.clear_all, 
                color: Colors.orange.shade600, 
                size: isSmallScreen ? 24 : (isTablet ? 32 : 28),
              ),
              onPressed: _clearForm,
              tooltip: 'Очистить',
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the info card at the top
  Widget _buildInfoCard() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 8 : (isTablet ? 20 : 16)),
      padding: EdgeInsets.all(isSmallScreen ? 12 : (isTablet ? 24 : 20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 8 : (isTablet ? 16 : 12)),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2,
              color: Colors.orange.shade700,
              size: isSmallScreen ? 24 : (isTablet ? 36 : 32),
            ),
          ),
          SizedBox(width: isSmallScreen ? 8 : (isTablet ? 20 : 16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Новая коробка',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : (isTablet ? 24 : 20),
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 2 : 4),
                Text(
                  _selectedStorageName != null
                      ? 'Добавить в хранилище "$_selectedStorageName"'
                      : 'Выберите хранилище и заполните информацию',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!_isInitialized)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 6 : 8, 
                vertical: isSmallScreen ? 3 : 4,
              ),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Оффлайн',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (_isInitialized)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 6 : 8, 
                vertical: isSmallScreen ? 3 : 4,
              ),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Онлайн',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the main content area
  Widget _buildContent() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Ошибка',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _initializeService,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 8 : 16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Основная информация
            _buildSectionCard(
              title: 'Основная информация',
              icon: Icons.info_outline,
              children: [
                // Выбор хранилища
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.warehouse),
                    title: Text(_selectedStorageName ?? 'Выберите хранилище'),
                    subtitle: _selectedStorageName != null
                        ? const Text('Нажмите для изменения')
                        : const Text('Обязательное поле'),
                    trailing: const Icon(Icons.arrow_drop_down),
                    onTap: _showStorageSelector,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Название коробки *',
                    hintText: 'например, Книги, Одежда, Инструменты',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory_2),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Название обязательно';
                    }
                    if (value.trim().length < 2) {
                      return 'Название должно содержать минимум 2 символа';
                    }
                    if (value.trim().length > 100) {
                      return 'Название не может быть длиннее 100 символов';
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    labelText: 'Описание (необязательно)',
                    hintText: 'Краткое описание содержимого коробки',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  maxLines: 3,
                  maxLength: 500,
                  validator: (value) {
                    if (value != null && value.length > 500) {
                      return 'Описание не может быть длиннее 500 символов';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _maxCapacityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Максимальная вместимость (необязательно)',
                    hintText: 'количество предметов',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.space_dashboard),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final intValue = int.tryParse(value);
                      if (intValue == null || intValue <= 0) {
                        return 'Введите положительное число';
                      }
                      if (intValue > 10000) {
                        return 'Максимальное значение: 10000';
                      }
                    }
                    return null;
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Фото коробки
            _buildSectionCard(
              title: 'Фото коробки',
              icon: Icons.camera_alt,
              children: [
                if (_selectedImage != null) ...[
                  // Показываем выбранное изображение
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.of(context).size.width;
                      final isSmallScreen = screenWidth < 360;
                      final isTablet = screenWidth > 600;
                      final imageHeight = isSmallScreen ? 150.0 : (isTablet ? 250.0 : 200.0);
                      
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            children: [
                              Image.file(
                                _selectedImage!,
                                width: double.infinity,
                                height: imageHeight,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: isSmallScreen ? 4 : 8,
                                right: isSmallScreen ? 4 : 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.close, 
                                      color: Colors.white, 
                                      size: isSmallScreen ? 16 : 20,
                                    ),
                                    onPressed: _removeImage,
                                    tooltip: 'Удалить фото',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: MediaQuery.of(context).size.width < 360 ? 8 : 12),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle, 
                        color: Colors.green, 
                        size: MediaQuery.of(context).size.width < 360 ? 14 : 16,
                      ),
                      SizedBox(width: MediaQuery.of(context).size.width < 360 ? 6 : 8),
                      Text(
                        'Фото выбрано',
                        style: TextStyle(
                          color: Colors.green, 
                          fontSize: MediaQuery.of(context).size.width < 360 ? 12 : 14,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Кнопка для выбора фото
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.of(context).size.width;
                      final isSmallScreen = screenWidth < 360;
                      final isTablet = screenWidth > 600;
                      final imageHeight = isSmallScreen ? 120.0 : (isTablet ? 180.0 : 150.0);
                      
                      return Container(
                        width: double.infinity,
                        height: imageHeight,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade300,
                            style: BorderStyle.solid,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade50,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _isImageLoading ? null : _captureImage,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isImageLoading) ...[
                                  CircularProgressIndicator(
                                    strokeWidth: isSmallScreen ? 2 : 3,
                                  ),
                                  SizedBox(height: isSmallScreen ? 6 : 8),
                                  Text(
                                    'Загрузка...',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                                    ),
                                  ),
                                ] else ...[
                                  Icon(
                                    Icons.camera_alt,
                                    size: isSmallScreen ? 36 : (isTablet ? 56 : 48),
                                    color: Colors.grey.shade500,
                                  ),
                                  SizedBox(height: isSmallScreen ? 6 : 8),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Text(
                                      'Нажмите для добавления фото',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                    ),
                                  ),
                                  SizedBox(height: isSmallScreen ? 2 : 4),
                                  Text(
                                    '(необязательно)',
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Полезные советы
            _buildTipsCard(),
          ],
        ),
      ),
    );
  }

  /// Builds a section card with title and content
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 12 : (isTablet ? 20 : 16)),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon, 
                  color: Colors.orange.shade700,
                  size: isSmallScreen ? 18 : (isTablet ? 24 : 20),
                ),
                SizedBox(width: isSmallScreen ? 6 : 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isSmallScreen ? 12 : (isTablet ? 20 : 16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the tips card
  Widget _buildTipsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.tips_and_updates, color: Colors.green.shade700),
                const SizedBox(width: 8),
                Text(
                  'Полезные советы',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTipItem(
                  '📦',
                  'Используйте понятные названия',
                  'например: "Зимняя одежда", "Книги детские"',
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  '📝',
                  'Добавьте описание',
                  'чтобы быстро найти нужные вещи',
                ),
                const SizedBox(height: 12),
                                _buildTipItem(
                  '📸',
                  'Добавьте фото',
                  'чтобы быстро найти нужную коробку',
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  '🔢',
                  'Укажите вместимость',
                  'для контроля количества предметов',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a tip item
  Widget _buildTipItem(String emoji, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Checks if form is valid
  bool _isValidForm() {
    print('Form validation - name: ${_nameController.text.trim()}, storageId: $_selectedStorageId, initialized: $_isInitialized');
    return _nameController.text.trim().isNotEmpty && 
           _nameController.text.trim().length >= 2 &&
           _selectedStorageId != null && 
           _selectedStorageId!.isNotEmpty &&
           _isInitialized;
  }

  /// Clears the form
  void _clearForm() {
    _nameController.clear();
    _descriptionController.clear();
    _maxCapacityController.clear();
    _selectedImage = null;
    setState(() {});
  }

  /// Shows help dialog
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.orange),
            SizedBox(width: 8),
            Text('Помощь'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Как создать коробку:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('1. Выберите хранилище'),
            Text('2. Введите название коробки'),
            Text('3. Добавьте описание (по желанию)'),
            Text('4. Укажите вместимость (по желанию)'),
            Text('5. Нажмите кнопку сохранения'),
            SizedBox(height: 12),
            Text(
              'После создания вы сможете добавлять предметы в коробку.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  /// Shows error message
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'ОК',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  /// Shows success message
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'ОК',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  /// Handles image capture functionality
  Future<void> _captureImage() async {
    try {
      // Check camera permission
      final status = await Permission.camera.request();
      
      if (status.isDenied) {
        _showErrorMessage('Необходимо разрешение на использование камеры');
        return;
      }
      
      setState(() {
        _isImageLoading = true;
      });
      
      // Show image source selection dialog
      final source = await _showImageSourceDialog();
      if (source == null) {
        setState(() {
          _isImageLoading = false;
        });
        return;
      }
      
      // Capture image
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        print('📸 Image captured: ${image.path}');
      }
    } catch (e) {
      print('❌ Error capturing image: $e');
      _showErrorMessage('Ошибка при съемке фото: $e');
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  /// Shows dialog to select image source
  Future<ImageSource?> _showImageSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.camera_alt, color: Colors.blue),
              SizedBox(width: 8),
              Text('Выберите источник'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Камера'),
                subtitle: const Text('Сделать новое фото'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Галерея'),
                subtitle: const Text('Выбрать из галереи'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text('Отмена'),
            ),
          ],
        );
      },
    );
  }

  /// Removes selected image
  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  /// Saves image to application directory and returns the saved path
  Future<String?> _saveImageToAppDirectory(File imageFile) async {
    try {
      // Get the application documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(path.join(appDir.path, 'box_images'));
      
      // Create the images directory if it doesn't exist
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      
      // Generate a unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'box_${timestamp}$extension';
      final savedPath = path.join(imagesDir.path, fileName);
      
      // Copy the image to the new location
      await imageFile.copy(savedPath);
      
      print('💾 Image saved to: $savedPath');
      return savedPath;
    } catch (e) {
      print('❌ Error saving image: $e');
      return null;
    }
  }
  
  void _showStorageSelector() {
    if (_availableStorages.isEmpty) {
      _showErrorMessage('Нет доступных хранилищ');
      return;
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Выберите хранилище'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _availableStorages.length,
              itemBuilder: (context, index) {
                final storage = _availableStorages[index];
                return ListTile(
                  leading: Icon(Icons.warehouse, color: Colors.blue.shade700),
                  title: Text(storage.name),
                  subtitle: storage.description != null ? Text(storage.description!) : null,
                  onTap: () {
                    setState(() {
                      _selectedStorageId = storage.id;
                      _selectedStorageName = storage.name;
                    });
                    Navigator.of(context, rootNavigator: true).pop();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text('Отмена'),
            ),
          ],
        );
      },
    );
  }

  /// Creates new storage box
  Future<void> _createBox() async {
    print('Creating box with storage ID: $_selectedStorageId');
    if (!_formKey.currentState!.validate()) {
      print('Form validation failed');
      return;
    }

    if (_selectedStorageId == null || _selectedStorageId!.isEmpty) {
      print('No storage selected');
      _showErrorMessage('Пожалуйста, выберите хранилище');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('💾 Создаем коробку: ${_nameController.text.trim()} in storage: $_selectedStorageId');
      
      // Парсим максимальную вместимость
      int? maxCapacity;
      if (_maxCapacityController.text.isNotEmpty) {
        maxCapacity = int.tryParse(_maxCapacityController.text);
      }
      
      // Сохраняем изображение, если оно выбрано
      String? imagePath;
      if (_selectedImage != null) {
        print('📸 Сохраняем изображение...');
        imagePath = await _saveImageToAppDirectory(_selectedImage!);
        if (imagePath == null) {
          _showErrorMessage('Ошибка сохранения изображения');
          return;
        }
      }
      
      final request = CreateStorageBoxRequest(
        storageId: _selectedStorageId!,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        imagePath: imagePath,
        maxCapacity: maxCapacity,
      );
      
      print('Sending request to create box: ${request.toJson()}');
      final response = await _storageService.createStorageBox(request);
      print('Response from create box: ${response.success}, error: ${response.error}');
      
      if (response.success) {
        _showSuccessMessage('Коробка "${request.name}" успешно создана!');
        
        // Очищаем форму
        _clearForm();
        
        // Задержка чтобы пользователь увидел сообщение
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (mounted) {
          Navigator.of(context).pop(response.data); // Возвращаем созданную коробку
        }
      } else {
        _showErrorMessage(response.error ?? 'Ошибка создания коробки');
      }
    } catch (e) {
      print('Exception during box creation: $e');
      _showErrorMessage('Ошибка: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}