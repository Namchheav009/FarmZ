import 'package:flutter/material.dart';

import '../../core/demo/demo_store.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'គណនីសាកល្បង',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 24),
      Card(
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.person_outline),
              title: Text('កែប្រែប្រវត្តិរូប'),
            ),
            const ListTile(
              leading: Icon(Icons.language),
              title: Text('ភាសា: ខ្មែរ'),
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: const Text('កំណត់ទិន្នន័យ DEMO ឡើងវិញ'),
              onTap: () {
                store.reset();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('បានកំណត់ទិន្នន័យឡើងវិញ')),
                );
              },
            ),
          ],
        ),
      ),
    ],
  );
}
