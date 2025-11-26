import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/password_entry.dart';
import '../providers/password_provider.dart';
import '../widgets/password_generator_dialog.dart';

class AddEditPasswordScreen extends StatefulWidget {
  final PasswordEntry? entry;

  const AddEditPasswordScreen({super.key, this.entry});

  @override
  State<AddEditPasswordScreen> createState() => _AddEditPasswordScreenState();
}

class _AddEditPasswordScreenState extends State<AddEditPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _notesController;
  String _category = 'Other';
  DateTime? _expiryDate;
  int? _expiryDurationDays;
  bool _obscurePassword = true;

  final List<String> _categories = [
    'Social',
    'Banking',
    'Shopping',
    'Work',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _usernameController = TextEditingController(
      text: widget.entry?.username ?? '',
    );
    _passwordController = TextEditingController(
      text: widget.entry?.password ?? '',
    );
    _notesController = TextEditingController(text: widget.entry?.notes ?? '');
    _category = widget.entry?.category ?? 'Other';
    _expiryDate = widget.entry?.expiryDate;
    _expiryDurationDays = widget.entry?.expiryDurationDays;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _savePassword() {
    if (_formKey.currentState!.validate()) {
      final entry = PasswordEntry(
        id: widget.entry?.id,
        title: _titleController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        category: _category,
        notes: _notesController.text,
        creationDate: widget.entry?.creationDate ?? DateTime.now(),
        expiryDate: _expiryDate,
        expiryDurationDays: _expiryDurationDays,
      );

      final provider = Provider.of<PasswordProvider>(context, listen: false);
      if (widget.entry == null) {
        provider.addPassword(entry);
      } else {
        provider.updatePassword(entry);
      }

      Navigator.pop(context);
    }
  }

  void _showPasswordGenerator() async {
    final generatedPassword = await showDialog<String>(
      context: context,
      builder: (context) => const PasswordGeneratorDialog(),
    );

    if (generatedPassword != null) {
      setState(() {
        _passwordController.text = generatedPassword;
      });
    }
  }

  void _setExpiry(int? days) {
    setState(() {
      _expiryDurationDays = days;
      if (days != null) {
        _expiryDate = DateTime.now().add(Duration(days: days));
      } else {
        _expiryDate = null;
      }
    });
  }

  Future<void> _pickCustomExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _expiryDurationDays = null; // Custom date
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Add Password' : 'Edit Password'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _savePassword),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title (e.g. Facebook)',
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username / Email',
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a username' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      obscureText: _obscurePassword,
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter a password' : null,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.casino),
                    tooltip: 'Generate Password',
                    onPressed: _showPasswordGenerator,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              const Text(
                'Password Expiry',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('None'),
                    selected: _expiryDate == null,
                    onSelected: (selected) => _setExpiry(null),
                  ),
                  ChoiceChip(
                    label: const Text('30 Days'),
                    selected: _expiryDurationDays == 30,
                    onSelected: (selected) => _setExpiry(30),
                  ),
                  ChoiceChip(
                    label: const Text('45 Days'),
                    selected: _expiryDurationDays == 45,
                    onSelected: (selected) => _setExpiry(45),
                  ),
                  ChoiceChip(
                    label: const Text('90 Days'),
                    selected: _expiryDurationDays == 90,
                    onSelected: (selected) => _setExpiry(90),
                  ),
                  ActionChip(
                    label: Text(
                      _expiryDurationDays == null && _expiryDate != null
                          ? 'Custom (${_expiryDate!.toString().split(' ')[0]})'
                          : 'Custom Date',
                    ),
                    onPressed: _pickCustomExpiryDate,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
