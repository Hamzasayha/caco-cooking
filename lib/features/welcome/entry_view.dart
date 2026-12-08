import 'package:flutter/material.dart';

import '../../ui/kitchen_ui.dart';
import '../kitchen/kitchen_view.dart';
import 'entry_form.dart';
import 'forgot_password_view.dart';
import 'register_view.dart';

class EntryView extends StatefulWidget {
  const EntryView({super.key});
  @override
  State<EntryView> createState() => _EntryState();
}

class _EntryState extends State<EntryView> {
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void enterKitchen([String address = '']) {
    final name = address.trim().split('@').first.trim();
    if (name.isNotEmpty) KitchenScope.of(context).changeName(name);
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => const KitchenView()),
      (_) => false,
    );
  }

  void login() => enterKitchen(email.text);

  Future<void> register() async {
    final address = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterView(initialEmail: email.text.trim()),
      ),
    );
    if (address != null && mounted) enterKitchen(address);
  }

  Future<void> recover() async {
    final address = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ForgotPasswordView(initialEmail: email.text.trim()),
      ),
    );
    if (address != null && mounted) {
      email.text = address;
      password.clear();
    }
  }

  @override
  Widget build(BuildContext context) => EntryPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EntryHeading('Welcome to\nCaco Cooking!'),
        const SizedBox(height: 28),
        TextFormField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 6),
        PasswordField(controller: password, onDone: login),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: recover,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 2),
            ),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 6),
        FilledButton(onPressed: login, child: const Text('Login')),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('New to Caco Cooking?'),
            TextButton(onPressed: register, child: const Text('Sign up')),
          ],
        ),
        Center(
          child: TextButton(
            onPressed: () => enterKitchen(),
            child: const Text('Continue as guest'),
          ),
        ),
      ],
    ),
  );
}
