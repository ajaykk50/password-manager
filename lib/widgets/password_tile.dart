import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/password_entry.dart';
import '../screens/password_detail_screen.dart';

class PasswordTile extends StatelessWidget {
  final PasswordEntry entry;

  const PasswordTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final isExpired = entry.isExpired;
    final isExpiringSoon = entry.isExpiringSoon;

    Color statusColor = Colors.green;
    if (isExpired) {
      statusColor = Colors.red;
    } else if (isExpiringSoon) {
      statusColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PasswordDetailScreen(entry: entry),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
          child: Icon(
            _getIconForCategory(entry.category),
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(
          entry.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.username),
            if (isExpired)
              Text(
                'Expired',
                style: TextStyle(color: statusColor, fontSize: 12),
              )
            else if (isExpiringSoon)
              Text(
                'Expiring soon',
                style: TextStyle(color: statusColor, fontSize: 12),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: entry.password));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Password copied to clipboard')),
            );
          },
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Social':
        return Icons.people;
      case 'Banking':
        return Icons.account_balance;
      case 'Shopping':
        return Icons.shopping_cart;
      case 'Work':
        return Icons.work;
      default:
        return Icons.lock;
    }
  }
}
