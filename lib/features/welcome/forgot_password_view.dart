import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'entry_form.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key, this.initialEmail = ''});
  final String initialEmail;
  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPasswordView> {
  final form = GlobalKey<FormState>();
  late final email = TextEditingController(text: widget.initialEmail);
  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const _VerifyCodeView()),
    );
    if (verified == true && mounted) Navigator.pop(context, email.text.trim());
  }

  @override
  Widget build(BuildContext context) => EntryPage(
    showBack: true,
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EntryHeading('Forgot password?'),
          const SizedBox(height: 28),
          TextFormField(
            controller: email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => submit(),
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validateEmail,
          ),
          const SizedBox(height: 38),
          FilledButton(onPressed: submit, child: const Text('Submit')),
        ],
      ),
    ),
  );
}

class _VerifyCodeView extends StatefulWidget {
  const _VerifyCodeView();
  @override
  State<_VerifyCodeView> createState() => _VerifyState();
}

class _VerifyState extends State<_VerifyCodeView> {
  final form = GlobalKey<FormState>();
  void verify() {
    if (form.currentState!.validate()) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => EntryPage(
    title: 'Verify your code',
    showBack: true,
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Enter 1234 to try password recovery on this device.'),
          const SizedBox(height: 16),
          TextFormField(
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Preview code'),
            validator: (s) => s == '1234' ? null : 'Enter the preview code.',
            onFieldSubmitted: (_) => verify(),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: verify, child: const Text('Back to login')),
        ],
      ),
    ),
  );
}
