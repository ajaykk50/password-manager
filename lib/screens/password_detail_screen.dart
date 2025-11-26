import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/password_entry.dart';
import '../providers/password_provider.dart';
import 'add_edit_password_screen.dart';

class PasswordDetailScreen extends StatefulWidget {
  final PasswordEntry entry;

  const PasswordDetailScreen({super.key, required this.entry});

  @override
  State<PasswordDetailScreen> createState() => _PasswordDetailScreenState();
}

class _PasswordDetailScreenState extends State<PasswordDetailScreen> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    // Re-fetch entry from provider to get updates
    final provider = Provider.of<PasswordProvider>(context);
    final entry = provider.passwords.firstWhere(
      (e) => e.id == widget.entry.id,
      orElse: () => widget
          .entry, // Fallback if deleted (shouldn't happen usually as we pop)
    );

    if (!provider.passwords.contains(entry)) {
      // If entry was deleted, pop back
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditPasswordScreen(entry: entry),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Password'),
                  content: const Text(
                    'Are you sure you want to delete this password?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await provider.deletePassword(entry.id);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(context, 'Username', entry.username, true),
            const SizedBox(height: 16),
            _buildPasswordRow(context, entry.password),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Category', entry.category, false),
            const SizedBox(height: 16),
            if (entry.notes != null && entry.notes!.isNotEmpty) ...[
              _buildDetailRow(context, 'Notes', entry.notes!, false),
              const SizedBox(height: 16),
            ],
            _buildDetailRow(
              context,
              'Created',
              entry.creationDate.toString().split(' ')[0],
              false,
            ),
            const SizedBox(height: 16),
            if (entry.expiryDate != null)
              _buildDetailRow(
                context,
                'Expires',
                entry.expiryDate.toString().split(' ')[0],
                false,
                isError: entry.isExpired,
                isWarning: entry.isExpiringSoon,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    bool copyable, {
    bool isError = false,
    bool isWarning = false,
  }) {
    Color? textColor;
    if (isError) {
      textColor = Colors.red;
    } else if (isWarning) {
      textColor = Colors.orange;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: TextStyle(fontSize: 18, color: textColor),
              ),
            ),
            if (copyable)
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied to clipboard')),
                  );
                },
              ),
          ],
        ),
        const Divider(),
      ],
    );
  }

  Widget _buildPasswordRow(BuildContext context, String password) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Password',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                _obscurePassword ? '••••••••' : password,
                style: const TextStyle(fontSize: 18, fontFamily: 'Courier'),
              ),
            ),
            IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: password));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password copied to clipboard')),
                );
              },
            ),
          ],
        ),
        const Divider(),
      ],
    );
  }
}
