import 'package:flutter/material.dart';
import 'entry_form.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key, this.initialEmail = ''});
  final String initialEmail;
  @override
  State<RegisterView> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterView> {
  final form = GlobalKey<FormState>();
  late final email = TextEditingController(text: widget.initialEmail);
  final password = TextEditingController(),
      confirmation = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  void submit() {
    if (form.currentState!.validate()) {
      Navigator.pop(context, email.text.trim());
    }
  }

  void showAccountInfo() => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('About this profile'),
      content: const Text(
        'You can try the account screens on this device. Your cook name is saved locally. Use a sample password for this preview.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(
      context,
    ).width.clamp(320.0, 460.0).toDouble();
    return EntryPage(
      title: 'Register',
      showBack: true,
      action: IconButton(
        tooltip: 'About this profile',
        onPressed: showAccountInfo,
        icon: Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: width * .075),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: validateEmail,
            ),
            SizedBox(height: width * .13),
            PasswordField(
              controller: password,
              toggle: true,
              action: TextInputAction.next,
            ),
            SizedBox(height: width * .13),
            PasswordField(
              label: 'Confirm password',
              controller: confirmation,
              toggle: true,
              validator: (value) =>
                  value != null && value.isNotEmpty && value == password.text
                  ? null
                  : 'Passwords must match.',
            ),
            const SizedBox(height: 26),
            FormField<bool>(
              initialValue: false,
              validator: (value) =>
                  value == true ? null : 'Accept the terms to continue.',
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    value: field.value,
                    onChanged: field.didChange,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    checkboxShape: const CircleBorder(),
                    title: const Text('Accept terms & conditions'),
                  ),
                  if (field.hasError)
                    Text(
                      field.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            FilledButton(onPressed: submit, child: const Text('Signup')),
          ],
        ),
      ),
    );
  }
}
