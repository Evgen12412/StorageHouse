import 'package:flutter/material.dart';
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';
import 'frame_add_box.dart';
import 'box_detail_screen.dart';

class StorageDetailScreen extends StatefulWidget {
  final Entry storage;

  const StorageDetailScreen({
    super.key,
    required this.storage,
  });

  @override
  State<StorageDetailScreen> createState() => _StorageDetailScreenState();
}

class _StorageDetailScreenState extends State<StorageDetailScreen> {
  final StorageService _storageService = StorageService.instance;
  List<StorageBox> _boxes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStorageDetails();
  }

  Future<void> _loadStorageDetails() async {
    print('Loading storage details for: ${widget.storage.title}, ID: ${widget.storage.id}');
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _storageService.getBoxesByStorage(widget.storage.id);
      print('Boxes response: ${response.success}, count: ${response.data?.length}');
      
      if (response.success && response.data != null) {
        setState(() {
          _boxes = response.data!;
          _isLoading = false;
        });
        print('Updated boxes list with ${_boxes.length} boxes');
      } else {
        print('Failed to load boxes: ${response.error}');
        setState(() {
          _error = response.error ?? 'Неизвестная ошибка';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Exception loading storage details: $e');
      setState(() {
        _error = 'Ошибка загрузки: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _addBox() async {
    print('Adding box to storage: ${widget.storage.title}, ID: ${widget.storage.id}');
    // Навигация к экрану создания коробки с передачей ID хранилища
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FrameAddBox(storageId: widget.storage.id),
      ),
    );
    
    // Обновляем список коробок после возврата
    if (result != null) {
      print('Box created successfully, refreshing box list');
      _loadStorageDetails();
    } else {
      print('No box was created or user cancelled');
    }
  }

  Future<void> _editStorage() async {
    // Навигация к экрану редактирования хранилища
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Функция редактирования хранилища будет реализована позже'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.storage.title),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editStorage,
            tooltip: 'Редактировать',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadStorageDetails,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            // Информационная карточка
            _buildInfoCard(),
            // Список коробок
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBox,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.add),
        tooltip: 'Добавить коробку',
      ),
    );
  }

  Widget _buildInfoCard() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 8 : 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warehouse,
                  color: Colors.blue.shade700,
                  size: isSmallScreen ? 24 : (isTablet ? 36 : 32),
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.storage.title,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : (isTablet ? 24 : 20),
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.storage.description != null && widget.storage.description!.isNotEmpty)
                      Text(
                        widget.storage.description!,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 12 : 16),
          isSmallScreen
            ? Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Коробки',
                        '${widget.storage.itemCount}',
                        Icons.inventory_2,
                        Colors.orange,
                      ),
                      _buildStatItem(
                        'Заполнено',
                        '${widget.storage.fillPercentage?.toStringAsFixed(1) ?? '0'}%',
                        Icons.pie_chart,
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStatItem(
                    'Создано',
                    widget.storage.createdAt != null 
                        ? _formatDate(widget.storage.createdAt!)
                        : 'Неизвестно',
                    Icons.calendar_today,
                    Colors.purple,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    'Коробки',
                    '${widget.storage.itemCount}',
                    Icons.inventory_2,
                    Colors.orange,
                  ),
                  _buildStatItem(
                    'Заполнено',
                    '${widget.storage.fillPercentage?.toStringAsFixed(1) ?? '0'}%',
                    Icons.pie_chart,
                    Colors.green,
                  ),
                  _buildStatItem(
                    'Создано',
                    widget.storage.createdAt != null 
                        ? _formatDate(widget.storage.createdAt!)
                        : 'Неизвестно',
                    Icons.calendar_today,
                    Colors.purple,
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(isSmallScreen ? 6 : (isTablet ? 10 : 8)),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon, 
            color: color, 
            size: isSmallScreen ? 16 : (isTablet ? 24 : 20),
          ),
        ),
        SizedBox(height: isSmallScreen ? 6 : 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
            fontWeight: FontWeight.bold,
            color: color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
            color: Colors.grey.shade600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Загрузка коробок...'),
          ],
        ),
      );
    }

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
              onPressed: _loadStorageDetails,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_boxes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Нет коробок',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Добавьте первую коробку в это хранилище',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addBox,
              icon: const Icon(Icons.add),
              label: const Text('Добавить коробку'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 8 : 16),
      itemCount: _boxes.length,
      itemBuilder: (context, index) {
        final box = _boxes[index];
        final screenWidth = MediaQuery.of(context).size.width;
        final isSmallScreen = screenWidth < 360;
        final isTablet = screenWidth > 600;
        
        return Dismissible(
          key: ValueKey(box.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.delete,
              color: Colors.white,
            ),
          ),
          confirmDismiss: (direction) async {
            return await _confirmDeleteBoxDialog(box);
          },
          onDismissed: (direction) {
            _deleteBox(box);
          },
          child: Container(
            margin: EdgeInsets.only(bottom: isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 8 : (isTablet ? 20 : 16),
                vertical: isSmallScreen ? 4 : (isTablet ? 12 : 8),
              ),
              leading: Icon(
                Icons.inventory_2, 
                color: Colors.orange.shade700,
                size: isSmallScreen ? 20 : (isTablet ? 28 : 24),
              ),
              title: Text(
                box.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.orange.shade700,
                  fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (box.description != null && box.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        box.description!,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: isSmallScreen ? 12 : (isTablet ? 15 : 13),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Wrap(
                    spacing: isSmallScreen ? 8 : 16,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Предметов: ${box.itemsCount}',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 11 : (isTablet ? 14 : 12),
                        ),
                      ),
                      Text(
                        'Заполнено: ${box.fillPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 11 : (isTablet ? 14 : 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) => _handleBoxAction(value, box),
                iconSize: isSmallScreen ? 20 : 24,
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'view',
                    child: ListTile(
                      leading: Icon(
                        Icons.visibility,
                        size: isSmallScreen ? 18 : 20,
                      ),
                      title: Text(
                        'Посмотреть',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 14,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(
                        Icons.edit,
                        size: isSmallScreen ? 18 : 20,
                      ),
                      title: Text(
                        'Редактировать',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 14,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(
                        Icons.delete, 
                        color: Colors.red,
                        size: isSmallScreen ? 18 : 20,
                      ),
                      title: Text(
                        'Удалить', 
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: isSmallScreen ? 13 : 14,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              onTap: () => _handleBoxAction('view', box),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDeleteBoxDialog(StorageBox box) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить коробку "${box.name}"?\n\nВсе предметы в этой коробке также будут удалены.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  void _handleBoxAction(String action, StorageBox box) {
    switch (action) {
      case 'view':
        // Открываем экран деталей коробки
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BoxDetailScreen(box: box),
          ),
        );
        break;
      case 'edit':
        _editBox(box);
        break;
      case 'delete':
        _confirmDeleteBox(box);
        break;
    }
  }
  
  void _editBox(StorageBox box) {
    // Пока просто сообщение - можно реализовать экран редактирования позже
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Редактировать коробку: ${box.name}'),
        backgroundColor: Colors.blue,
      ),
    );
  }
  
  void _confirmDeleteBox(StorageBox box) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить коробку "${box.name}"?\n\nВсе предметы в этой коробке также будут удалены.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
                _deleteBox(box);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
  }
  
  void _deleteBox(StorageBox box) async {
    try {
      final response = await _storageService.deleteStorageBox(box.id);
      
      if (response.success && response.data == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Коробка "${box.name}" удалена'),
            backgroundColor: Colors.green,
          ),
        );
        // Обновляем список
        _loadStorageDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка удаления: ${response.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}