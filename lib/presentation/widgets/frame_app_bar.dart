import 'package:flutter/material.dart';

class FrameAppBar extends StatelessWidget  {
  const FrameAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
       title: const Text("Кладовка"),
        centerTitle: true,
        actions: [
          IconButton(
           icon: const Icon(Icons.more_vert),
           onPressed: () {

           },
           ),
        ],
    );

  }
}