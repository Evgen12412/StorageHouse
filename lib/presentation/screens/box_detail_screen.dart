import 'package:flutter/material.dart';
import 'dart:io';
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';
import 'item_management_screen.dart';

class BoxDetailScreen extends StatefulWidget {
  final StorageBox box;

  const BoxDetailScreen({
    super.key,
    required this.box,
  });

  @override
  State<BoxDetailScreen> createState() => _BoxDetailScreenState();
}

class _BoxDetailScreenState extends State<BoxDetailScreen> {
  final StorageService _storageService = StorageService.instance;
  List<Item> _items = [];
  bool _isLoadingItems = true;
  String? _itemsError;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoadingItems = true;
      _itemsError = null;
    });

    try {
      print('Loading items for box: ${widget.box.id}');
      final response = await _storageService.getItemsByBox(widget.box.id);
      print('Get items response: ${response.success}, items count: ${response.data?.length}');
      
      if (response.success && response.data != null) {
        // Log item details for debugging
        for (final item in response.data!) {
          print('Loaded item: ${item.name}, ID: ${item.id}, Image path: ${item.imagePath}');
          // Additional debug info
          if (item.imagePath != null) {
            // Normalize path if it starts with file://
            String normalizedPath = item.imagePath!;
            if (normalizedPath.startsWith('file://')) {
              normalizedPath = normalizedPath.substring(7);
            }
            final file = File(normalizedPath);
            print('  Normalized path: $normalizedPath');
            print('  File exists: ${file.existsSync()}, File size: ${file.existsSync() ? file.lengthSync() : 0} bytes');
          } else {
            print('  Item has no image path');
          }
        }
        
        setState(() {
          _items = response.data!;
          _isLoadingItems = false;
        });
      } else {
        print('Failed to load items: ${response.error}');
        setState(() {
          _itemsError = response.error ?? 'Неизвестная ошибка';
          _isLoadingItems = false;
        });
      }
    } catch (e, stack) {
      print('Error loading items: $e\nStack trace: $stack');
      setState(() {
        _itemsError = 'Ошибка загрузки: $e';
        _isLoadingItems = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.box.name),
        centerTitle: true,
        backgroundColor: Colors.orange.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editBox,
            tooltip: 'Редактировать',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadItems,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Карточка с информацией о коробке
              _buildInfoCard(),
              // Список предметов в коробке
              _buildItemsSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        backgroundColor: Colors.orange.shade700,
        child: const Icon(Icons.add),
        tooltip: 'Добавить предмет',
      ),
    );
  }

  /// Builds the info card at the top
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
                  color: Colors.orange.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inventory_2,
                  color: Colors.orange.shade700,
                  size: isSmallScreen ? 24 : (isTablet ? 36 : 32),
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.box.name,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : (isTablet ? 24 : 20),
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.box.description != null && widget.box.description!.isNotEmpty)
                      Text(
                        widget.box.description!,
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
          
          // Фото коробки
          SizedBox(height: isSmallScreen ? 12 : 16),
          Text(
            'Фото коробки:',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
              fontWeight: FontWeight.w600,
              color: Colors.orange.shade700,
            ),
          ),
          SizedBox(height: isSmallScreen ? 6 : 8),
          if (widget.box.imagePath != null && widget.box.imagePath!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              height: isSmallScreen ? 150 : (isTablet ? 250 : 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildBoxImage(),
              ),
            ),
          ] else ...[
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.image_not_supported,
                    color: Colors.grey.shade400,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  SizedBox(width: isSmallScreen ? 8 : 12),
                  Expanded(
                    child: Text(
                      'Фото коробки не добавлено',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          SizedBox(height: isSmallScreen ? 12 : 16),
          isSmallScreen
            ? Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Предметов',
                        '${widget.box.itemsCount}',
                        Icons.category,
                        Colors.blue,
                      ),
                      _buildStatItem(
                        'Заполнено',
                        '${widget.box.fillPercentage.toStringAsFixed(1)}%',
                        Icons.pie_chart,
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStatItem(
                    'Вместимость',
                    widget.box.maxCapacity != null && widget.box.maxCapacity! > 0 ? '${widget.box.maxCapacity}' : '∞',
                    Icons.space_dashboard,
                    Colors.purple,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    'Предметов',
                    '${widget.box.itemsCount}',
                    Icons.category,
                    Colors.blue,
                  ),
                  _buildStatItem(
                    'Заполнено',
                    '${widget.box.fillPercentage.toStringAsFixed(1)}%',
                    Icons.pie_chart,
                    Colors.green,
                  ),
                  _buildStatItem(
                    'Вместимость',
                    widget.box.maxCapacity != null && widget.box.maxCapacity! > 0 ? '${widget.box.maxCapacity}' : '∞',
                    Icons.space_dashboard,
                    Colors.purple,
                  ),
                ],
              ),
          
          SizedBox(height: isSmallScreen ? 12 : 16),
        ],
      ),
    );
  }

  /// Builds the box image widget
  Widget _buildBoxImage() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    final imageHeight = isSmallScreen ? 150.0 : (isTablet ? 250.0 : 200.0);
    
    try {
      if (widget.box.imagePath == null || widget.box.imagePath!.isEmpty) {
        return _buildImagePlaceholder('Фото коробки не добавлено');
      }
      
      final file = File(widget.box.imagePath!);
      
      if (!file.existsSync()) {
        return _buildImagePlaceholder('Файл изображения не найден');
      }
      
      return Image.file(
        file,
        width: double.infinity,
        height: imageHeight,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagePlaceholder('Ошибка загрузки фото');
        },
      );
    } catch (e) {
      return _buildImagePlaceholder('Ошибка отображения фото');
    }
  }

  /// Builds image placeholder
  Widget _buildImagePlaceholder(String message) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    final imageHeight = isSmallScreen ? 150.0 : (isTablet ? 250.0 : 200.0);
    
    return Container(
      width: double.infinity,
      height: imageHeight,
      color: Colors.grey.shade200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported,
            size: isSmallScreen ? 36 : (isTablet ? 56 : 48),
            color: Colors.grey.shade400,
          ),
          SizedBox(height: isSmallScreen ? 6 : 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              message,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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

  /// Builds the items section
  Widget _buildItemsSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 8 : 16),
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
          // Header
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 12 : (isTablet ? 20 : 16)),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.inventory,
                  color: Colors.orange.shade700,
                  size: isSmallScreen ? 20 : (isTablet ? 28 : 24),
                ),
                SizedBox(width: isSmallScreen ? 8 : 12),
                Text(
                  'Предметы в коробке',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : (isTablet ? 22 : 18),
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_items.length} предметов',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          _buildItemsContent(),
        ],
      ),
    );
  }

  /// Builds the items content
  Widget _buildItemsContent() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    if (_isLoadingItems) {
      return Container(
        padding: EdgeInsets.all(isSmallScreen ? 20 : (isTablet ? 40 : 30)),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Загрузка предметов...'),
          ],
        ),
      );
    }

    if (_itemsError != null) {
      return Container(
        padding: EdgeInsets.all(isSmallScreen ? 20 : (isTablet ? 40 : 30)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isSmallScreen ? 40 : (isTablet ? 64 : 48),
              color: Colors.red.shade400,
            ),
            SizedBox(height: isSmallScreen ? 8 : 16),
            Text(
              'Ошибка загрузки',
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : (isTablet ? 20 : 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Text(
              _itemsError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: isSmallScreen ? 12 : 20),
            ElevatedButton.icon(
              onPressed: _loadItems,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return Container(
        padding: EdgeInsets.all(isSmallScreen ? 20 : (isTablet ? 40 : 30)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: isSmallScreen ? 40 : (isTablet ? 64 : 48),
              color: Colors.grey.shade400,
            ),
            SizedBox(height: isSmallScreen ? 8 : 16),
            Text(
              'Нет предметов',
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : (isTablet ? 20 : 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Text(
              'Добавьте первый предмет в эту коробку',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    // Fixed the layout issue by removing problematic constraints
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return _buildItemCard(item);
      },
    );
  }

  /// Builds an individual item card
  Widget _buildItemCard(Item item) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return Dismissible(
      key: ValueKey(item.id),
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
        return await _confirmDeleteItemDialog(item);
      },
      onDismissed: (direction) {
        _deleteItem(item);
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 8 : (isTablet ? 16 : 12),
          vertical: isSmallScreen ? 4 : (isTablet ? 8 : 6),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 8 : (isTablet ? 16 : 12),
            vertical: isSmallScreen ? 4 : (isTablet ? 12 : 8),
          ),
          leading: Icon(
            Icons.category, 
            color: Colors.orange.shade700,
            size: isSmallScreen ? 20 : (isTablet ? 28 : 24),
          ),
          title: Text(
            item.name,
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
              if (item.description?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    item.description!,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isSmallScreen ? 11 : (isTablet ? 14 : 12),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Text(
                'Добавлен: ${_formatDate(item.createdAt)}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 10 : (isTablet ? 13 : 11),
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              Icons.info_outline, 
              color: Colors.blue.shade400,
              size: isSmallScreen ? 20 : 24,
            ),
            onPressed: () => _showItemDetails(item),
            tooltip: 'Детали предмета',
          ),
          onTap: () => _showItemDetails(item),
        ),
      ),
    );
  }

  Future<bool> _confirmDeleteItemDialog(Item item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить предмет "${item.name}"?'),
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

  void _deleteItem(Item item) async {
    try {
      final response = await _storageService.deleteItem(item.id);
      
      if (response.success && response.data == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Предмет "${item.name}" удален'),
            backgroundColor: Colors.green,
          ),
        );
        // Refresh the items list
        _loadItems();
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

  /// Shows item details dialog
  void _showItemDetails(Item item) {
    // Use root navigator to avoid context issues
    showDialog(
      context: context,
      builder: (context) => _ItemDetailsDialog(item: item),
      useRootNavigator: true,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  void _editBox() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Функция редактирования коробки будет реализована позже'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _manageItems() {
    // Navigate to item management screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ItemManagementScreen(box: widget.box),
      ),
    ).then((_) => _loadItems()); // Refresh items when returning
  }

  void _addItem() {
    // Navigate to item management screen for adding items
    _manageItems();
  }
}

/// Dialog for showing item details with photo
class _ItemDetailsDialog extends StatefulWidget {
  final Item item;

  const _ItemDetailsDialog({required this.item});

  @override
  State<_ItemDetailsDialog> createState() => _ItemDetailsDialogState();
}

class _ItemDetailsDialogState extends State<_ItemDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return AlertDialog(
      title: Text(
        widget.item.name,
        style: TextStyle(
          fontSize: isSmallScreen ? 18 : (isTablet ? 24 : 20),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item photo
            if (widget.item.imagePath != null && widget.item.imagePath!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                height: isSmallScreen ? 150 : (isTablet ? 250 : 200),
                margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildItemImage(),
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                height: isSmallScreen ? 80 : (isTablet ? 120 : 100),
                margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_not_supported,
                      color: Colors.grey.shade400,
                      size: isSmallScreen ? 24 : (isTablet ? 36 : 32),
                    ),
                    SizedBox(height: isSmallScreen ? 4 : 8),
                    Text(
                      'Фото не добавлено',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Description
            if (widget.item.description?.isNotEmpty == true) ...[
              Text(
                widget.item.description!,
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
                ),
              ),
              SizedBox(height: isSmallScreen ? 12 : 16),
            ],
            
            // Metadata
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Информация',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
                      color: Colors.orange.shade700,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 6 : 8),
                  Text(
                    'Добавлен: ${_formatDate(widget.item.createdAt)}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 4 : 6),
                  Text(
                    'Обновлен: ${_formatDate(widget.item.updatedAt)}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(
            'Закрыть',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the item image widget
  Widget _buildItemImage() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    final imageHeight = isSmallScreen ? 150.0 : (isTablet ? 250.0 : 200.0);
    
    try {
      print('Building image for item: ${widget.item.name}');
      print('Item image path: ${widget.item.imagePath}');
      
      if (widget.item.imagePath == null || widget.item.imagePath!.isEmpty) {
        print('Image path is null or empty');
        return _buildImagePlaceholder('Нет фото предмета');
      }
      
      // Use the image path directly without file:// prefix handling
      final file = File(widget.item.imagePath!);
      print('Checking if file exists: ${file.path}');
      
      if (!file.existsSync()) {
        print('File does not exist: ${file.path}');
        return _buildImagePlaceholder('Файл изображения не найден');
      }
      
      print('File exists, loading image: ${file.path}');
      return Image.file(
        file,
        width: double.infinity,
        height: imageHeight,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print('Error loading image: $error');
          return _buildImagePlaceholder('Ошибка загрузки фото');
        },
      );
    } catch (e, stack) {
      print('Exception building image: $e\nStack trace: $stack');
      return _buildImagePlaceholder('Ошибка отображения фото');
    }
  }

  /// Builds image placeholder
  Widget _buildImagePlaceholder(String message) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    final imageHeight = isSmallScreen ? 150.0 : (isTablet ? 250.0 : 200.0);
    
    return Container(
      width: double.infinity,
      height: imageHeight,
      color: Colors.grey.shade200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported,
            size: isSmallScreen ? 36 : (isTablet ? 56 : 48),
            color: Colors.grey.shade400,
          ),
          SizedBox(height: isSmallScreen ? 6 : 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              message,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}