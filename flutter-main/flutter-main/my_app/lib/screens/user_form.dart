
import 'package:flutter/material.dart';

class UserForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final String email;
  final bool isAdmin;
  final bool isEditing;

  final FormFieldSetter<String> onEmailChanged;
  final void Function(bool) onIsAdminChanged;

  final VoidCallback onSave;
  final VoidCallback onCancel;

  const UserForm({
    super.key,
    required this.formKey,
    required this.email,
    required this.isAdmin,
    required this.isEditing,
    required this.onEmailChanged,
    required this.onIsAdminChanged,
    required this.onSave,
    required this.onCancel,
  });

  @override
  _UserFormState createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  late TextEditingController _emailController;
  late bool _isAdmin;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _isAdmin = widget.isAdmin;
  }

  @override
  void didUpdateWidget(covariant UserForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.email != widget.email) {
      _emailController.text = widget.email;
    }
    if (oldWidget.isAdmin != widget.isAdmin) {
      _isAdmin = widget.isAdmin;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing ? 'Edit User' : 'Add User',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val)) {
                return 'Invalid email';
              }
              return null;
            },
            onSaved: (val) => widget.onEmailChanged(val ?? ''),
          ),
          SwitchListTile(
            title: const Text('Is Admin'),
            value: _isAdmin,
            onChanged: (val) {
              setState(() {
                _isAdmin = val;
              });
              widget.onIsAdminChanged(val);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: widget.onSave,
                child: Text(widget.isEditing ? 'Update' : 'Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

