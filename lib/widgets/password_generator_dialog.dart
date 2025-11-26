import 'dart:math';
import 'package:flutter/material.dart';

class PasswordGeneratorDialog extends StatefulWidget {
  const PasswordGeneratorDialog({super.key});

  @override
  State<PasswordGeneratorDialog> createState() =>
      _PasswordGeneratorDialogState();
}

class _PasswordGeneratorDialogState extends State<PasswordGeneratorDialog> {
  double _length = 12;
  bool _useUppercase = true;
  bool _useLowercase = true;
  bool _useNumbers = true;
  bool _useSpecial = true;
  String _generatedPassword = '';

  @override
  void initState() {
    super.initState();
    _generatePassword();
  }

  void _generatePassword() {
    const lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const special = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    String chars = '';
    if (_useLowercase) chars += lowercase;
    if (_useUppercase) chars += uppercase;
    if (_useNumbers) chars += numbers;
    if (_useSpecial) chars += special;

    if (chars.isEmpty) {
      setState(() {
        _generatedPassword = '';
      });
      return;
    }

    final random = Random();
    final password = List.generate(_length.toInt(), (index) {
      return chars[random.nextInt(chars.length)];
    }).join();

    setState(() {
      _generatedPassword = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Generate Password'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _generatedPassword,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Courier',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Length: '),
                Expanded(
                  child: Slider(
                    value: _length,
                    min: 6,
                    max: 32,
                    divisions: 26,
                    label: _length.toInt().toString(),
                    onChanged: (value) {
                      setState(() {
                        _length = value;
                      });
                      _generatePassword();
                    },
                  ),
                ),
                Text(_length.toInt().toString()),
              ],
            ),
            CheckboxListTile(
              title: const Text('Uppercase'),
              value: _useUppercase,
              onChanged: (value) {
                setState(() => _useUppercase = value!);
                _generatePassword();
              },
            ),
            CheckboxListTile(
              title: const Text('Lowercase'),
              value: _useLowercase,
              onChanged: (value) {
                setState(() => _useLowercase = value!);
                _generatePassword();
              },
            ),
            CheckboxListTile(
              title: const Text('Numbers'),
              value: _useNumbers,
              onChanged: (value) {
                setState(() => _useNumbers = value!);
                _generatePassword();
              },
            ),
            CheckboxListTile(
              title: const Text('Special Characters'),
              value: _useSpecial,
              onChanged: (value) {
                setState(() => _useSpecial = value!);
                _generatePassword();
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _generatedPassword.isNotEmpty
              ? () => Navigator.pop(context, _generatedPassword)
              : null,
          child: const Text('Use Password'),
        ),
      ],
    );
  }
}
