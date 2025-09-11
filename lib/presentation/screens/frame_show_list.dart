import 'package:flutter/material.dart';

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

class FrameShowList extends StatelessWidget {
  const FrameShowList({super.key});

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои хранилища'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            // Карточка с показателями
            const StatsCard(),
            // Добавлен Expanded для корректной работы скролла
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemBuilder: (BuildContext context, int index) => EntryItem(data[index]),
                itemCount: data.length,
              ),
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
                // Действие при нажатии на добавление
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Карточка с показателями
class StatsCard extends StatelessWidget {
  const StatsCard({super.key});

  @override
  Widget build(BuildContext context) {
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
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          StatItem(
            value: '4',
            label: 'Хранилища',
            icon: Icons.warehouse,
            color: Colors.blue,
          ),
          StatItem(
            value: '34',
            label: 'Коробки',
            icon: Icons.inventory_2,
            color: Colors.orange,
          ),
          StatItem(
            value: '185',
            label: 'Предметов',
            icon: Icons.category,
            color: Colors.green,
          ),
          StatItem(
            value: '64%',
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


// Одна запись в древовидном списке
class Entry {
  const Entry(
    this.title, 
    this.icon, 
    this.type, 
    [this.children = const <Entry>[], 
    this.itemCount = 0,
    this.description = '']
  );
  
  final String title;
  final IconData icon;
  final String type; // 'storage', 'box', 'item'
  final List<Entry> children;
  final int itemCount;
  final String description;
}

// Данные для отображения (хранилища, коробки, предметы)
const List<Entry> data = <Entry>[
  Entry(
    'Гараж', 
    Icons.warehouse, 
    'storage',
    <Entry>[
      Entry(
        'Инструменты', 
        Icons.build, 
        'box',
        <Entry>[
          Entry('Молоток', Icons.handyman, 'item', [], 1, 'Для ремонтных работ'),
          Entry('Отвертки', Icons.settings, 'item', [], 3, 'Набор отверток'),
          Entry('Дрель', Icons.electric_bolt, 'item', [], 1, 'Электрическая дрель'),
        ],
        3
      ),
      Entry(
        'Спортивный инвентарь', 
        Icons.sports_basketball, 
        'box',
        <Entry>[
          Entry('Мячи', Icons.sports_soccer, 'item', [], 2, 'Футбольный и баскетбольный'),
          Entry('Гантели', Icons.fitness_center, 'item', [], 2, '2 кг и 5 кг'),
        ],
        2
      ),
    ],
    2
  ),
  Entry(
    'Квартира', 
    Icons.home, 
    'storage',
    <Entry>[
      Entry(
        'Одежда', 
        Icons.checkroom, 
        'box',
        <Entry>[
          Entry('Зимняя одежда', Icons.ac_unit, 'item', [], 5, 'Шубы, пуховики'),
          Entry('Летняя одежда', Icons.wb_sunny, 'item', [], 8, 'Футболки, шорты'),
        ],
        2
      ),
      Entry(
        'Кухонная утварь', 
        Icons.kitchen, 
        'box',
        <Entry>[
          Entry('Кастрюли', Icons.soup_kitchen, 'item', [], 3, 'Разного размера'),
          Entry('Сковородки', Icons.cookie, 'item', [], 2, 'Чугунная и тефлоновая'),
        ],
        2
      ),
      Entry(
        'Книги', 
        Icons.menu_book, 
        'box',
        <Entry>[
          Entry('Художественная литература', Icons.auto_stories, 'item', [], 12, 'Романы, рассказы'),
          Entry('Научная литература', Icons.science, 'item', [], 7, 'Учебники, справочники'),
        ],
        2
      ),
    ],
    3
  ),
  Entry(
    'Дача', 
    Icons.villa, 
    'storage',
    <Entry>[
      Entry(
        'Садовый инвентарь', 
        Icons.yard, 
        'box',
        <Entry>[
          Entry('Лопаты', Icons.grass, 'item', [], 2, 'Совковая и штыковая'),
          Entry('Грабли', Icons.agriculture, 'item', [], 1, 'Стандартные грабли'),
        ],
        2
      ),
    ],
    1
  ),
];

// Виджет для отображения одной записи
class EntryItem extends StatelessWidget {
  const EntryItem(this.entry);

  final Entry entry;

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
          leading: Icon(root.icon, color: _getColorByType(root.type)),
          title: Text(
            root.title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: _getColorByType(root.type),
            ),
          ),
          subtitle: root.description.isNotEmpty 
            ? Text(
                root.description,
                style: TextStyle(color: Colors.grey.shade600),
              )
            : null,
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
            print('Выбран предмет: ${root.title}');
          },
        ),
      );
    }
    
    // Элемент с детьми (хранилище или коробка)
    return Container(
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
      child: ExpansionTile(
        key: PageStorageKey<Entry>(root),
        leading: Icon(root.icon, color: _getColorByType(root.type)),
        title: Text(
          root.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: _getColorByType(root.type),
          ),
        ),
        subtitle: root.description.isNotEmpty 
          ? Text(
              root.description,
              style: TextStyle(color: Colors.grey.shade600),
            )
          : null,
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
        children: root.children.map(_buildTiles).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildTiles(entry);
  }
}