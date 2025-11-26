import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/password_provider.dart';
import '../widgets/password_tile.dart';
import 'add_edit_password_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SecurePass')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search passwords...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                Provider.of<PasswordProvider>(
                  context,
                  listen: false,
                ).search(value);
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const _FilterChip(label: 'All', category: null),
                const SizedBox(width: 8),
                const _FilterChip(label: 'Social', category: 'Social'),
                const SizedBox(width: 8),
                const _FilterChip(label: 'Banking', category: 'Banking'),
                const SizedBox(width: 8),
                const _FilterChip(label: 'Shopping', category: 'Shopping'),
                const SizedBox(width: 8),
                const _FilterChip(label: 'Work', category: 'Work'),
                const SizedBox(width: 8),
                const _FilterChip(label: 'Other', category: 'Other'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<PasswordProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.passwords.isEmpty) {
                  return const Center(child: Text('No passwords found'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: provider.passwords.length,
                  itemBuilder: (context, index) {
                    return PasswordTile(entry: provider.passwords[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPasswordScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String? category;

  const _FilterChip({required this.label, required this.category});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PasswordProvider>(context);
    // Simplified logic for UI demo

    return ActionChip(
      label: Text(label),
      onPressed: () {
        provider.filterByCategory(category);
      },
    );
  }
}
