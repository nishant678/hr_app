import 'package:flutter/material.dart';
import 'package:hr_app/model/user/user_profile_model.dart';
import 'package:hr_app/repository/profile_api/profile_api_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.repository,
  });

  final UserProfileModel profile;
  final ProfileApiRepository repository;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, String>{};
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (_saving || form == null || !form.validate()) return;
    form.save();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await widget.repository.updateProfile(_fields);
      if (mounted) Navigator.of(context).pop(updated);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              'First name',
              'firstName',
              profile.firstName,
              100,
              required: true,
            ),
            _field('Last name', 'lastName', profile.lastName, 100),
            _field(
              'Phone number',
              'phone',
              profile.phone,
              40,
              keyboard: TextInputType.phone,
            ),
            _field(
              'Current address',
              'currentAddress',
              profile.currentAddress,
              2000,
              lines: 2,
            ),
            _field(
              'Permanent address',
              'permanentAddress',
              profile.permanentAddress,
              2000,
              lines: 2,
            ),
            if (_error case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving…' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    String key,
    String? value,
    int limit, {
    bool required = false,
    TextInputType? keyboard,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: value,
        readOnly: _saving,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType:
            keyboard ??
            (lines > 1 ? TextInputType.multiline : TextInputType.text),
        maxLines: lines,
        maxLength: limit,
        validator: (text) => required && (text == null || text.trim().isEmpty)
            ? 'Enter your first name.'
            : null,
        onSaved: (text) => _fields[key] = text?.trim() ?? '',
      ),
    );
  }
}
