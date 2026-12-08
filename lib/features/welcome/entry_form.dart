import 'package:flutter/material.dart';

String? validateEmail(String? value) {
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a valid email address.';
}

String? validatePassword(String? value) =>
    (value ?? '').length >= 4 ? null : 'Use at least four characters.';

class EntryPage extends StatelessWidget {
  const EntryPage({
    super.key,
    required this.child,
    this.title,
    this.action,
    this.showBack = false,
  });
  final Widget child;
  final String? title;
  final Widget? action;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final paper = dark ? theme.colorScheme.surface : const Color(0xfffffdf9);
    final ink = dark ? theme.colorScheme.onSurface : const Color(0xff5d5044);
    final accent = dark ? theme.colorScheme.primary : const Color(0xffdf947a);
    final link = dark ? accent : const Color(0xffad553d);
    final rule = UnderlineInputBorder(
      borderSide: BorderSide(
        color: dark ? Colors.white24 : const Color(0xffdedbd5),
      ),
    );
    final fieldTheme = theme.inputDecorationTheme.copyWith(
      filled: false,
      floatingLabelBehavior: title == null
          ? FloatingLabelBehavior.auto
          : FloatingLabelBehavior.always,
      border: rule,
      enabledBorder: rule,
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: link, width: 1.5),
      ),
      errorBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: theme.colorScheme.error),
      ),
      labelStyle: TextStyle(
        color: dark ? Colors.white70 : const Color(0xff766f69),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
    );
    final entryTheme = theme.copyWith(
      scaffoldBackgroundColor: paper,
      inputDecorationTheme: fieldTheme,
      textTheme: theme.textTheme.apply(bodyColor: ink, displayColor: ink),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: link),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          backgroundColor: accent,
          foregroundColor: dark ? theme.colorScheme.onPrimary : Colors.white,
          elevation: 2,
          shadowColor: accent.withValues(alpha: .45),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: theme.textTheme.titleSmall,
        ),
      ),
    );
    return Theme(
      data: entryTheme,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: paper,
          foregroundColor: ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: showBack ? const BackButton() : null,
          titleSpacing: 0,
          title: title == null
              ? null
              : Text(
                  title!,
                  style: entryTheme.textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                  ),
                ),
          actions: [?action],
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  title == null ? 28 : 24,
                  title == null ? 24 : 28,
                  title == null ? 28 : 24,
                  24,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EntryHeading extends StatelessWidget {
  const EntryHeading(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 27),
        ),
        const SizedBox(height: 14),
        Text('Sign in to continue', style: theme.textTheme.titleSmall),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.label = 'Password',
    required this.controller,
    this.validator,
    this.toggle = false,
    this.action = TextInputAction.done,
    this.onDone,
  });
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool toggle;
  final TextInputAction action;
  final VoidCallback? onDone;
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: hidden,
    enableSuggestions: false,
    autocorrect: false,
    textInputAction: widget.action,
    onFieldSubmitted: widget.onDone == null ? null : (_) => widget.onDone!(),
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: widget.toggle
          ? IconButton(
              tooltip: hidden
                  ? 'Show ${widget.label.toLowerCase()}'
                  : 'Hide ${widget.label.toLowerCase()}',
              onPressed: () => setState(() => hidden = !hidden),
              icon: Icon(
                hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 19,
              ),
            )
          : null,
    ),
    validator: widget.validator ?? validatePassword,
  );
}
