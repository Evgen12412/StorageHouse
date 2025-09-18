import 'package:flutter/material.dart';
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';



class FrameScreenCreateStorage extends StatefulWidget {
  const FrameScreenCreateStorage({super.key});

  @override
  State<FrameScreenCreateStorage> createState() => _FrameScreenCreateStorage();
}

class _FrameScreenCreateStorage extends State<FrameScreenCreateStorage> {
  final StorageService _storageService = StorageService.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  /// Initializes the storage service
  Future<void> _initializeService() async {
    try {
      final initialized = await _storageService.initialize();
      setState(() {
        _isInitialized = initialized;
        if (!initialized) {
          _error = 'Не удалось инициализировать сервис хранения';
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Ошибка инициализации: $e';
        _isInitialized = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Создать хранилище'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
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
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.white,
        surfaceTintColor: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Кнопка отмены
            IconButton(
              icon: Icon(Icons.close, color: Colors.red.shade600, size: 28),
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
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save, color: Colors.white, size: 28),
                onPressed: _isValidForm() && !_isLoading ? _createStorage : null,
                tooltip: 'Сохранить',
              ),
            ),
            
            // Кнопка очистки
            IconButton(
              icon: Icon(Icons.clear_all, color: Colors.orange.shade600, size: 28),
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
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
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
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_business,
              color: Colors.blue.shade700,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Новое хранилище',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Заполните информацию о вашем хранилище',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (!_isInitialized)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Оффлайн',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (_isInitialized)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Онлайн',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 12,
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
      padding: const EdgeInsets.all(16),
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
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Название хранилища *',
                    hintText: 'например, Гараж, Квартира, Дача',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.warehouse),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                    hintText: 'Краткое описание хранилища',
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
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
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
              color: Colors.orange.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.tips_and_updates, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text(
                  'Полезные советы',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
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
                  '🏠',
                  'Выбирайте понятные названия',
                  'например: "Гараж", "Квартира", "Подвал"',
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  '📝',
                  'Добавьте описание',
                  'чтобы легче найти нужные вещи',
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  '📦',
                  'Организуйте по категориям',
                  'создавайте специализированные хранилища',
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
    return _nameController.text.trim().isNotEmpty && 
           _nameController.text.trim().length >= 2 &&
           _isInitialized;
  }

  /// Clears the form
  void _clearForm() {
    _nameController.clear();
    _descriptionController.clear();
    setState(() {});
  }

  /// Shows help dialog
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('Помощь'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Как создать хранилище:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('1. Введите название хранилища'),
            Text('2. Добавьте описание (по желанию)'),
            Text('3. Нажмите кнопку сохранения'),
            SizedBox(height: 12),
            Text(
              'После создания вы сможете добавлять коробки и предметы.',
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

  /// Creates new storage
  Future<void> _createStorage() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('💾 Создаем хранилище: ${_nameController.text.trim()}');
      
      final request = CreateStorageRequest(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
      );

      print('🚀 Отправляем запрос на создание хранилища...');
      final response = await _storageService.createStorage(request);
      print('Response from createStorage: ${response.success}, error: ${response.error}, data: ${response.data}');
      
      if (response.success) {
        print('✅ Хранилище успешно создано: ${response.data!.name}, ID: ${response.data!.id}');
        _showSuccessMessage('Хранилище "${request.name}" успешно создано и сохранено в базе данных!');
        
        // Очищаем форму и возвращаемся назад
        _clearForm();
        
        // Задержка чтобы пользователь увидел сообщение
        await Future.delayed(const Duration(milliseconds: 1500));
        
        if (mounted) {
          print('Returning created storage to caller');
          Navigator.of(context).pop(response.data); // Возвращаем созданное хранилище
        }
      } else {
        print('❌ Ошибка создания хранилища: ${response.error}');
        _showErrorMessage(response.error ?? 'Ошибка создания хранилища');
      }
    } catch (e) {
      print('❌ Ошибка при создании хранилища: $e');
      _showErrorMessage('Ошибка: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}