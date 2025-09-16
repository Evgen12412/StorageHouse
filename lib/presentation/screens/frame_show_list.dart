import 'package:flutter/material.dart';
import '../../models/storage_models.dart';
import '../../services/storage_service.dart';
import 'frame_screen_create_storage.dart';
import 'storage_detail_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кладовка',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const FrameShowList(),
    );
  }
}

class FrameShowList extends StatefulWidget {
  const FrameShowList({super.key});

  @override
  State<FrameShowList> createState() => _FrameShowListState();
}

class _FrameShowListState extends State<FrameShowList> {
  final StorageService _storageService = StorageService.instance;
  List<Entry> _entries = [];
  StorageStats? _stats;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeAndLoadData();
  }

  /// Initializes the storage service and loads data
  Future<void> _initializeAndLoadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Initialize storage service
      final initialized = await _storageService.initialize();
      if (!initialized) {
        setState(() {
          _error = 'Не удалось инициализировать сервис хранения. Попробуйте перезапустить приложение.';
          _isLoading = false;
        });
        return;
      }

      // Load data in parallel
      try {
        final results = await Future.wait([
          _storageService.getStorageEntries(),
          _storageService.getStorageStats(),
        ], eagerError: true);

        final entriesResponse = results[0] as ApiResponse<List<Entry>>;
        final statsResponse = results[1] as ApiResponse<StorageStats>;
        
        if (entriesResponse.success && statsResponse.success) {
          setState(() {
            _entries = entriesResponse.data!;
            _stats = statsResponse.data!;
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = entriesResponse.error ?? statsResponse.error ?? 'Неизвестная ошибка при загрузке данных';
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Ошибка загрузки данных: $e';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка инициализации: $e';
        _isLoading = false;
      });
    }
  }

  /// Refreshes data from backend
  Future<void> _refreshData() async {
    await _initializeAndLoadData();
  }

  /// Shows error message
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'Повторить',
          textColor: Colors.white,
          onPressed: _refreshData,
        ),
      ),
    );
  }

  /// Confirms and deletes a storage
  Future<void> _confirmAndDeleteStorage(Entry storage) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить хранилище "${storage.title}"?\n\nВсе коробки и предметы в этом хранилище также будут удалены.'),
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

    if (confirmed == true) {
      try {
        // Actually delete the storage using the backend service
        final response = await _storageService.deleteStorage(storage.id);
        
        if (response.success && response.data == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Хранилище "${storage.title}" удалено'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Refresh the list
          await _refreshData();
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
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои хранилища'), // Updated for Russian UI
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshData,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            // Карточка с показателями
            _stats != null
                ? StatsCard(stats: _stats!)
                : const StatsCard(), // Fallback to static
            // Основное содержимое
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      // Добавлен нижний AppBar
      bottomNavigationBar: BottomAppBar(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.white,
        surfaceTintColor: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Кнопка слева - Главная
            IconButton(
              icon: Icon(Icons.home, color: Colors.blue.shade700, size: 28),
              onPressed: () {
                print('Нажата кнопка Главная');
                // Действие при нажатии на главную
              },
            ),
            
            // Кнопка по центру - Поиск
            Container(
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade700.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.search, color: Colors.white, size: 28),
                onPressed: () {
                  print('Нажата кнопка Поиск');
                  // Действие при нажатии на поиск
                },
              ),
            ),
            
            // Кнопка справа - Добавить предмет
            IconButton(
              icon: Icon(Icons.add, color: Colors.blue.shade700, size: 28),
              onPressed: () {
                print('Нажата кнопка Добавить предмет');
                _showAddStorageDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the main content area
  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Загрузка данных...'),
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
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_entries.isEmpty) {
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
              'Нет хранилищ',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Создайте первое хранилище, нажав кнопку +',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddStorageDialog,
              icon: const Icon(Icons.add),
              label: const Text('Создать хранилище'),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemBuilder: (BuildContext context, int index) => EntryItem(
          _entries[index],
          onStorageTap: () async {
            print('🎯 Нажали на карточку хранилища: ${_entries[index].title}');
            if (_entries[index].type == 'storage') {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => StorageDetailScreen(storage: _entries[index]),
                ),
              );
              
              // Обновляем данные после возврата с детального экрана
              print('🔄 Возврат с экрана деталей хранилища, обновляем данные...');
              await _refreshData();
            }
          },
          onDeleteStorage: _confirmAndDeleteStorage,
        ),
        itemCount: _entries.length,
      ),
    );
  }

  /// Shows screen to add new storage
  void _showAddStorageDialog() async {
    try {
      print('🎆 Открываем экран создания хранилища');
      
      final result = await Navigator.of(context).push<Storage>(
        MaterialPageRoute(
          builder: (context) => const FrameScreenCreateStorage(),
        ),
      );
      
      // If a storage was created, refresh the list
      if (result != null) {
        print('✅ Хранилище создано: ${result.name}');
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Хранилище "${result.name}" добавлено в базу данных!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        
        // Refresh the list to show the new storage
        await _refreshData();
      }
    } catch (e) {
      // Handle navigation errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка навигации: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    // Cleanup if needed
    super.dispose();
  }
}

// Карточка с показателями
class StatsCard extends StatelessWidget {
  final StorageStats? stats;
  
  const StatsCard({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    // Используем реальные данные или статичные по умолчанию
    final storageCount = stats?.totalStorages.toString() ?? '0';
    final boxCount = stats?.totalBoxes.toString() ?? '0';
    final itemCount = stats?.totalItems.toString() ?? '0';
    final freeSpace = stats?.freeSpacePercentage ?? '100%';
    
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
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          StatItem(
            value: storageCount,
            label: 'Хранилища',
            icon: Icons.warehouse,
            color: Colors.blue,
          ),
          StatItem(
            value: boxCount,
            label: 'Коробки',
            icon: Icons.inventory_2,
            color: Colors.orange,
          ),
          StatItem(
            value: itemCount,
            label: 'Предметов',
            icon: Icons.category,
            color: Colors.green,
          ),
          StatItem(
            value: freeSpace,
            label: 'Свободно',
            icon: Icons.space_dashboard,
            color: Colors.purple,
          ),
        ],
      ),
    );
  }
}

// Элемент статистики
class StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const StatItem({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}


// Виджет для отображения одной записи
class EntryItem extends StatefulWidget {
  const EntryItem(this.entry, {super.key, this.onStorageTap, this.onDeleteStorage});

  final Entry entry;
  final VoidCallback? onStorageTap;
  final Function(Entry)? onDeleteStorage;

  @override
  State<EntryItem> createState() => _EntryItemState();
}

class _EntryItemState extends State<EntryItem> {
  // Определяем иконку в зависимости от типа
  IconData _getIconByType(String type) {
    switch (type) {
      case 'storage':
        return Icons.warehouse;
      case 'box':
        return Icons.inventory_2;
      case 'item':
        return Icons.category;
      default:
        return Icons.folder;
    }
  }

  // Определяем цвет в зависимости от типа
  Color _getColorByType(String type) {
    switch (type) {
      case 'storage':
        return Colors.blue.shade700;
      case 'box':
        return Colors.orange.shade700;
      case 'item':
        return Colors.green.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  // Определяем цвет фона в зависимости от типа
  Color _getBackgroundColorByType(String type) {
    switch (type) {
      case 'storage':
        return Colors.blue.shade50;
      case 'box':
        return Colors.orange.shade50;
      case 'item':
        return Colors.green.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  Widget _buildTiles(Entry root) {
    if (root.children.isEmpty) {
      // Элемент без детей (предмет)
      return Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: _getBackgroundColorByType(root.type),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Icon(_getIconByType(root.type), color: _getColorByType(root.type)),
          title: Text(
            root.title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: _getColorByType(root.type),
            ),
          ),
          subtitle: root.description != null && root.description!.isNotEmpty 
            ? Text(
                root.description!,
                style: TextStyle(color: Colors.grey.shade600),
              )
            : (root.createdAt != null 
                ? Text(
                    'Создано: ${_formatDate(root.createdAt!)}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  )
                : null),
          trailing: root.itemCount > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getColorByType(root.type).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${root.itemCount}',
                  style: TextStyle(
                    color: _getColorByType(root.type),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
          onTap: () {
            // Действие при нажатии на предмет
            print('Выбран ${root.type}: ${root.title}');
          },
        ),
      );
    }
    
    // Элемент с детьми (хранилище или коробка)
    Widget content = Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _getBackgroundColorByType(root.type),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // ExpansionTile для всех типов с дочерними элементами (включая хранилища)
          if (root.children.isNotEmpty)
            ExpansionTile(
              key: ValueKey<String>('${root.id}_${root.type}_${UniqueKey()}'), // Ensure unique key
              initiallyExpanded: root.type == 'storage',  // Автоматически раскрывать хранилища
              leading: Icon(_getIconByType(root.type), color: _getColorByType(root.type)),
              title: Text(
                root.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _getColorByType(root.type),
                  fontSize: root.type == 'storage' ? 16 : 14,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Add this to prevent layout issues
                children: [
                  if (root.description != null && root.description!.isNotEmpty)
                    Text(
                      root.description!,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  if (root.createdAt != null)
                    Text(
                      'Создано: ${_formatDate(root.createdAt!)}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  if (root.fillPercentage != null)
                    Text(
                      'Заполнено: ${root.fillPercentage!.toStringAsFixed(1)}%',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (root.itemCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getColorByType(root.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${root.itemCount}',
                        style: TextStyle(
                          color: _getColorByType(root.type),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  // Показать кнопку навигации только для хранилищ
                  if (root.type == 'storage')
                    GestureDetector(
                      onTap: widget.onStorageTap,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blue.shade600,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
              children: root.children.map((child) => _buildTiles(child)).toList(), // Ensure proper child mapping
            ),
        ],
      ),
    );
    
    // Добавляем swipe-to-delete только для хранилищ
    if (root.type == 'storage' && widget.onDeleteStorage != null) {
      content = Dismissible(
        key: ValueKey('${root.id}_${root.type}'),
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
          return await _confirmDeleteStorageDialog(root);
        },
        onDismissed: (direction) {
          if (widget.onDeleteStorage != null) {
            widget.onDeleteStorage!(root);
          }
        },
        child: content,
      );
    }
    
    return content;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Future<bool> _confirmDeleteStorageDialog(Entry storage) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить хранилище "${storage.title}"?\n\nВсе коробки и предметы в этом хранилище также будут удалены.'),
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

  @override
  Widget build(BuildContext context) {
    return _buildTiles(widget.entry);
  }
}