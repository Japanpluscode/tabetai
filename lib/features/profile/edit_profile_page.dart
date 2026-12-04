import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/avatars.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Edit name, email and avatar. The phone number is read-only (blueprint B8).
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});
  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _avatar = '';
  bool _loaded = false;
  bool _busy = false;
  final _form = GlobalKey<FormState>();

  void _fill(AppUser u) {
    if (_loaded) return;
    _loaded = true;
    _name.text = u.name;
    _email.text = u.email;
    _avatar = u.avatar;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).updateProfile(name: _name.text.trim(), email: _email.text.trim(), avatar: _avatar);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profileSaved)));
      context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider).valueOrNull;
    if (user == null) return Scaffold(appBar: AppBar(title: Text(l.editProfile)), body: const Center(child: CircularProgressIndicator()));
    _fill(user);
    return Scaffold(
      appBar: AppBar(title: Text(l.editProfile)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Center(child: UserAvatar(avatar: _avatar, radius: 44)),
          const SizedBox(height: 14),
          Text(l.avatarTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 12, children: [
            for (final k in avatarKeys)
              GestureDetector(
                key: Key('avatar_$k'),
                onTap: () => setState(() => _avatar = k),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: _avatar == k ? T.orange : T.orange.withValues(alpha: .12),
                  child: Text(avatarEmoji(k)!, style: const TextStyle(fontSize: 28)),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          TextFormField(
            key: const Key('nameField'),
            controller: _name,
            decoration: InputDecoration(labelText: l.nameLabel, border: const OutlineInputBorder()),
            validator: (v) => (v ?? '').trim().isEmpty ? l.nameRequired : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('emailField'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l.emailLabel, border: const OutlineInputBorder()),
            validator: (v) {
              final t = (v ?? '').trim();
              return t.isEmpty || _emailRe.hasMatch(t) ? null : l.emailInvalid;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: user.phone,
            enabled: false,
            decoration: InputDecoration(labelText: l.phoneLabel, helperText: l.phoneReadOnly, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          ElevatedButton(key: const Key('saveProfile'), onPressed: _busy ? null : _save, child: Text(l.save)),
        ]),
      ),
    );
  }
}
