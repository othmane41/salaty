import 'package:flutter/material.dart';

class SalahModeScreen extends StatelessWidget {
  const SalahModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Salah'),
      ),
      body: const Center(
        child: Text('En développement'),
      ),
    );
  }
}
