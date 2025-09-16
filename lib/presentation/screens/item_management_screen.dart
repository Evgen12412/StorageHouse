import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import 'dart:async';
import 'dart:io' show Platform; // Add Platform import
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';

class ItemManagementScreen extends StatefulWidget {
  final StorageBox box;

  const ItemManagementScreen({
    super.key,
    required this.box,
  });

  @override
  State<ItemManagementScreen> createState() => _ItemManagementScreenState();
}

class _ItemManagementScreenState extends State<ItemManagementScreen> {
  final StorageService _storageService = StorageService.instance;
  List<Item> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    // Ensure any ongoing operations are cancelled
    super.dispose();
  }

  Future<void> _loadItems() async {
    // Check if widget is still mounted before proceeding
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('Loading items for box: ${widget.box.id}');
      final response = await _storageService.getItemsByBox(widget.box.id);
      print('Get items response: ${response.success}, items count: ${response.data?.length}');
      
      // Check if widget is still mounted after async operation
      if (!mounted) return;
      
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
            print('  File exists: ${await file.exists()}, File size: ${await file.exists() ? (await file.length()) : 0} bytes');
          } else {
            print('  Item has no image path');
          }
        }
        
        setState(() {
          _items = response.data!;
          _isLoading = false;
        });
      } else {
        print('Failed to load items: ${response.error}');
        setState(() {
          _error = response.error ?? 'Неизвестная ошибка';
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      print('Error loading items: $e\nStack trace: $stack');
      // Check if widget is still mounted after async operation
      if (!mounted) return;
      
      setState(() {
        _error = 'Ошибка загрузки: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _addItem() async {
    // Показываем диалог для добавления нового предмета
    try {
      print('Showing add item dialog...');
      final newItem = await showDialog<Item>(
        context: context,
        builder: (context) => const _AddItemDialog(),
        useRootNavigator: true, // Use root navigator to avoid context issues
      );
      
      print('Dialog returned: ${newItem != null ? "Item" : "null"}');
      if (newItem != null) {
        print('Returned item details:');
        print('  - Name: ${newItem.name}');
        print('  - Description: ${newItem.description}');
        print('  - Image path: ${newItem.imagePath}');
        
        try {
          print('Creating item: ${newItem.name}');
          print('Item image path: ${newItem.imagePath}');
          
          // Enhanced itemData structure with explicit imagePath handling
          final itemData = <String, dynamic>{
            'box_id': widget.box.id,
            'title': newItem.name,
            'description': newItem.description,
            'quantity': 1, // По умолчанию 1 предмет
          };
          
          // Explicitly add imagePath if it exists
          if (newItem.imagePath != null && newItem.imagePath!.isNotEmpty) {
            itemData['image_path'] = newItem.imagePath;
            print('Adding image_path to itemData: ${newItem.imagePath}');
          } else {
            print('No image path to add to itemData');
          }
          
          print('Item data to send: $itemData');
          
          final response = await _storageService.createItem(itemData);
          
          print('Create item response: ${response.success}, error: ${response.error}');
          print('Item data sent to backend: $itemData');
          
          if (response.success && response.data != null) {
            print('Created item ID: ${response.data!.id}');
            print('Created item image path: ${response.data!.imagePath}');
            
            // Additional debug info for created item
            if (response.data!.imagePath != null) {
              final file = File(response.data!.imagePath!);
              final exists = await file.exists();
              final size = exists ? await file.length() : 0;
              print('Created item file exists: $exists, File size: $size bytes');
            } else {
              print('Created item has no image path');
            }
            
            // Обновляем список предметов
            print('Reloading items after creation...');
            await _loadItems();
            
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Предмет добавлен успешно'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Ошибка добавления предмета: ${response.error}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } catch (e, stack) {
          print('Error creating item: $e\nStack trace: $stack');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Ошибка: $e'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      } else {
        print('No item returned from dialog');
      }
    } catch (e, stack) {
      print('Error showing dialog: $e\nStack trace: $stack');
      // Handle dialog errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка открытия диалога: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteItem(Item item) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить предмет "${item.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Удалить'),
            ),
          ],
        ),
        useRootNavigator: true, // Use root navigator to avoid context issues
      );
      
      if (confirmed == true) {
        _deleteItem(item);
      }
    } catch (e) {
      // Handle dialog errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка открытия диалога: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteItem(Item item) async {
    try {
      final response = await _storageService.deleteItem(item.id);
      
      if (response.success && response.data == true) {
        // Обновляем список предметов
        _loadItems();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Предмет удален успешно'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка удаления предмета: ${response.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Предметы в "${widget.box.name}"'),
        centerTitle: true,
        backgroundColor: Colors.orange.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadItems,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            // Информационная карточка коробки
            _buildBoxInfoCard(),
            // Список предметов
            Expanded(
              child: _buildContent(),
            ),
          ],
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

  Widget _buildBoxInfoCard() {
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
          SizedBox(height: isSmallScreen ? 12 : 16),
          isSmallScreen
            ? Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Предметов',
                        '${_items.length}',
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
                    widget.box.maxCapacity != null && widget.box.maxCapacity! > 0 
                        ? '${widget.box.maxCapacity}' 
                        : '∞',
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
                    '${_items.length}',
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
                    widget.box.maxCapacity != null && widget.box.maxCapacity! > 0 
                        ? '${widget.box.maxCapacity}' 
                        : '∞',
                    Icons.space_dashboard,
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
            Text('Загрузка предметов...'),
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
              onPressed: _loadItems,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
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
              'Нет предметов',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Добавьте первый предмет в эту коробку',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Добавить предмет'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 8 : 16),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final screenWidth = MediaQuery.of(context).size.width;
        final isSmallScreen = screenWidth < 360;
        final isTablet = screenWidth > 600;
        
        return Container(
          margin: EdgeInsets.only(bottom: isSmallScreen ? 6 : 8),
          decoration: BoxDecoration(
            color: Colors.white,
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
                        fontSize: isSmallScreen ? 12 : (isTablet ? 15 : 13),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Text(
                  'Добавлен: ${_formatDate(item.createdAt)}',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : (isTablet ? 14 : 12),
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                Icons.delete, 
                color: Colors.red.shade400,
                size: isSmallScreen ? 20 : 24,
              ),
              onPressed: () => _confirmDeleteItem(item),
              tooltip: 'Удалить предмет',
            ),
            onTap: () => _showItemDetails(item),
          ),
        );
      },
    );
  }

  void _showItemDetails(Item item) {
    try {
      // Use root navigator to avoid context issues
      showDialog(
        context: context,
        builder: (context) => _ItemDetailsDialog(item: item),
        useRootNavigator: true,
      ).catchError((error) {
        // Handle dialog errors
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка открытия диалога: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      });
    } catch (e) {
      // Handle any other errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка открытия диалога: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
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
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return WillPopScope(
      onWillPop: () async {
        // Ensure proper cleanup when dialog is popped
        return true;
      },
      child: AlertDialog(
        title: Text(
          widget.item.name,
          style: TextStyle(
            fontSize: isSmallScreen ? 18 : (isTablet ? 24 : 20),
          ),
        ),
        content: SizedBox(
          width: screenWidth * 0.8, // Set explicit width to avoid IntrinsicWidth issues
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Enhanced debug information
                if (widget.item.imagePath != null) ...[
                  Text(
                    'Image Path: ${widget.item.imagePath}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 4 : 8),
                  // Add file existence check
                  if (File(widget.item.imagePath!).existsSync()) ...[
                    Text(
                      'File exists: Yes',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                        color: Colors.green,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'File exists: No',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                        color: Colors.red,
                      ),
                    ),
                  ],
                  SizedBox(height: isSmallScreen ? 4 : 8),
                ] else ...[
                  Text(
                    'Image Path: null',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : (isTablet ? 14 : 12),
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 4 : 8),
                ],
                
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
      ),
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
      
      // Check if image path exists
      if (widget.item.imagePath == null || widget.item.imagePath!.isEmpty) {
        print('Image path is null or empty');
        return _buildImagePlaceholder('Фото не добавлено');
      }
      
      // Use the image path directly without file:// prefix handling
      final file = File(widget.item.imagePath!);
      print('Checking if file exists: ${file.path}');
      
      // Check if file exists
      if (!file.existsSync()) {
        print('File does not exist: ${file.path}');
        return _buildImagePlaceholder('Файл изображения не найден');
      }
      
      print('File exists, loading image: ${file.path}');
      // Simple image loading - similar to how box images are handled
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

/// Диалог для добавления нового предмета с фото
class _AddItemDialog extends StatefulWidget {
  const _AddItemDialog();

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isImageLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    // Cancel any ongoing image operations if possible
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    return WillPopScope(
      onWillPop: () async {
        // Ensure proper cleanup when dialog is popped
        return true;
      },
      child: AlertDialog(
        title: const Text('Добавить предмет'),
        content: SizedBox(
          width: screenWidth * 0.8, // Set explicit width to avoid IntrinsicWidth issues
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Название *',
                      hintText: 'Например, Книга, Игрушка',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Название обязательно';
                      }

                      if (value.trim().length > 100) {
                        return 'Название не может быть длиннее 100 символов';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Описание (необязательно)',
                      hintText: 'Краткое описание предмета',
                    ),
                    maxLines: 3,
                    maxLength: 500,
                  ),
                  const SizedBox(height: 16),
                  // Photo section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Фото предмета',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : (isTablet ? 18 : 16),
                            color: Colors.orange.shade700,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 8 : 12),
                        if (_selectedImage != null) ...[
                          // Show selected image
                          Container(
                            width: double.infinity,
                            height: isSmallScreen ? 120 : (isTablet ? 180 : 150),
                            margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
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
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        onPressed: _removeImage,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 24,
                                          minHeight: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Фото выбрано',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                                ),
                              ),
                              SizedBox(width: isSmallScreen ? 4 : 8),
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 16,
                              ),
                            ],
                          ),
                        ] else ...[
                          // Show image picker button
                          GestureDetector(
                            onTap: _isImageLoading ? null : _captureImage,
                            child: Container(
                              width: double.infinity,
                              height: isSmallScreen ? 120 : (isTablet ? 180 : 150),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_isImageLoading) ...[
                                    const CircularProgressIndicator(),
                                    SizedBox(height: isSmallScreen ? 4 : 8),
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
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  /// Handles image capture functionality
  Future<void> _captureImage() async {
    try {
      setState(() {
        _isImageLoading = true;
      });
      
      // Request camera permission first
      final cameraStatus = await Permission.camera.request();
      if (cameraStatus.isPermanentlyDenied) {
        // Show dialog to guide user to settings
        if (mounted) {
          final goToSettings = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Требуется разрешение'),
              content: const Text('Для использования камеры необходимо предоставить разрешение. Перейти в настройки?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
                  child: const Text('Отмена'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
                  child: const Text('Настройки'),
                ),
              ],
            ),
            useRootNavigator: true, // Use root navigator to avoid context issues
          );
          
          if (goToSettings == true) {
            await openAppSettings();
          }
        }
        setState(() {
          _isImageLoading = false;
        });
        return;
      }
      
      // Show image source selection dialog
      final source = await _showImageSourceDialog();
      if (source == null) {
        setState(() {
          _isImageLoading = false;
        });
        return;
      }
      
      // Capture image with better error handling and timeout
      XFile? image;
      try {
        image = await _imagePicker.pickImage(
          source: source,
          maxWidth: 1080,
          maxHeight: 1080,
          imageQuality: 85,
        ).timeout(const Duration(seconds: 30));
      } catch (timeoutError) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Тайм-аут при попытке сделать фото. Попробуйте еще раз.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() {
          _isImageLoading = false;
        });
        return;
      }
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image!.path);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Фото успешно добавлено'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Image is null, which means user cancelled
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Фото не было выбрано'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('Ошибка при съемке фото: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при съемке фото: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  /// Shows dialog to select image source
  Future<ImageSource?> _showImageSourceDialog() async {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            // Ensure proper cleanup when dialog is popped
            return true;
          },
          child: AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.camera_alt, color: Colors.blue),
                SizedBox(width: 8),
                Text('Выберите источник'),
              ],
            ),
            content: SizedBox(
              width: screenWidth * 0.8, // Set explicit width to avoid IntrinsicWidth issues
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.camera_alt),
                    title: const Text('Камера'),
                    subtitle: const Text('Сделать новое фото'),
                    onTap: () => Navigator.of(context, rootNavigator: true).pop(ImageSource.camera),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Галерея'),
                    subtitle: const Text('Выбрать из галереи'),
                    onTap: () => Navigator.of(context, rootNavigator: true).pop(ImageSource.gallery),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                child: const Text('Отмена'),
              ),
            ],
          ),
        );
      },
      useRootNavigator: true, // Use root navigator to avoid context issues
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
      final imagesDir = Directory(path.join(appDir.path, 'item_images'));
      
      // Create the images directory if it doesn't exist
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      
      // Generate a unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'item_${timestamp}$extension';
      final savedPath = path.join(imagesDir.path, fileName);
      
      print('Saving image to: $savedPath');
      
      // Copy the image to the new location with timeout
      File copiedFile;
      try {
        copiedFile = await imageFile.copy(savedPath).timeout(
          const Duration(seconds: 30),
        );
      } catch (timeoutError) {
        print('Timeout error while saving image: $timeoutError');
        throw Exception('Тайм-аут при сохранении изображения');
      }
      
      // Verify the file was saved correctly
      if (!await copiedFile.exists()) {
        print('Failed to verify saved image file exists');
        return null;
      }
      
      final savedFileSize = await copiedFile.length();
      print('Saved image file size: $savedFileSize bytes');
      
      if (savedFileSize == 0) {
        print('Warning: Saved image file is empty');
      }
      
      // Return the path without file:// prefix for consistent handling
      print('Returning image path: $savedPath');
      return savedPath;
    } catch (e, stack) {
      print('Ошибка сохранения изображения: $e\nStack trace: $stack');
      rethrow; // Re-throw to be handled by caller
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      String? imagePath;
      
      // Save image if selected
      if (_selectedImage != null) {
        try {
          print('Saving image: ${_selectedImage!.path}');
          print('Selected image file size: ${await _selectedImage!.length()} bytes');
          imagePath = await _saveImageToAppDirectory(_selectedImage!).timeout(
            const Duration(seconds: 30),
          );
          print('Image saved to: $imagePath');
          
          if (imagePath == null) {
            print('Image path is null after saving');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ошибка сохранения изображения'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }
          
          // Verify saved image
          final savedFile = File(imagePath);
          if (await savedFile.exists()) {
            final savedFileSize = await savedFile.length();
            print('Saved image file size: $savedFileSize bytes');
            if (savedFileSize == 0) {
              print('Warning: Saved image file is empty');
            }
          } else {
            print('Warning: Saved image file does not exist');
          }
        } on TimeoutException catch (e) {
          print('Timeout while saving image: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Тайм-аут при сохранении изображения'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        } catch (e, stack) {
          print('Error saving image: $e\nStack trace: $stack');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Ошибка при сохранении изображения: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      } else {
        print('No image selected');
      }
      
      final item = Item(
        id: '', // Will be generated by backend
        boxId: '', // Will be set by backend
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: imagePath, // This is the imagePath without file:// prefix
        metadata: null,
      );
      
      print('Creating item with image path: $imagePath');
      if (imagePath != null) {
        print('Image path details:');
        print('  - Image path: $imagePath');
        final imageFile = File(imagePath);
        print('  - File exists: ${await imageFile.exists()}');
        if (await imageFile.exists()) {
          print('  - File size: ${await imageFile.length()} bytes');
        }
      }
      
      // Log the complete item details before returning
      print('Returning item from dialog:');
      print('  - Name: ${item.name}');
      print('  - Description: ${item.description}');
      print('  - Image path: ${item.imagePath}');
      
      // Fixed potential issue with Navigator.pop by ensuring proper context
      if (mounted) {
        Navigator.of(context).pop(item);
      }
    }
  }
}