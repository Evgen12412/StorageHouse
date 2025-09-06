import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {

  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Заголовок Drawer
          DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFFE0F7FA)),
            child: Text(
              'Меню',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          // Пункты меню
          ListTile(
            leading: Icon(Icons.home),
            title: Text('Главная'),
            onTap: () {
              // Закрываем Drawer
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text('Настройки'),
            onTap: () {
              // Закрываем Drawer
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.info),
            title: Text('О приложении'),
            onTap: () {
              // Закрываем Drawer
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.exit_to_app),
            title: Text('Выход'),
            onTap: () {
              // Закрываем Drawer
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}