import 'package:flutter/material.dart';

import '../../manual_mode/presentation/manual_mode_screen.dart';

class AccessoriesScreen extends StatelessWidget {
  const AccessoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accessories & Peripherals')),
      body: const SlotListView(slots: accessorySlots),
    );
  }
}
