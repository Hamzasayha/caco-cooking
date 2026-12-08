import 'package:flutter/material.dart';
import 'entry_view.dart';

class WelcomeView extends StatefulWidget {
  const WelcomeView({super.key});
  @override
  State<WelcomeView> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeView> {
  final pages = PageController();
  int index = 0;
  static const slides = [
    (
      'Welcome to Caco Cooking!',
      'Discover a new recipe for your kitchen.',
      Color(0xffedb78f),
      '52771',
    ),
    (
      'Thousands of recipes',
      'Browse recipes and find something you would love to cook.',
      Color(0xfff3dea8),
      '52959',
    ),
    (
      'Make your own recipe',
      'Write down your ingredients and directions.',
      Color(0xfffbd577),
      '52819',
    ),
    (
      'Easy & Fun process',
      'Follow each recipe one step at a time.',
      Color(0xffe78696),
      '52855',
    ),
    (
      'Get Cooking!',
      'Bring the ingredients together and start cooking.',
      Color(0xffe7ac47),
      '52977',
    ),
    (
      'Connect & Share',
      'Keep your favourite dishes together in your cookbook.',
      Color(0xffdc8768),
      '52772',
    ),
    (
      'Videos',
      'Explore the guide and follow the cooking directions.',
      Color(0xffdda174),
      '52771',
    ),
  ];
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void enter() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const EntryView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), dark = theme.brightness == Brightness.dark;
    final tint = slides[index].$3;
    return Scaffold(
      backgroundColor: dark
          ? Color.lerp(tint, const Color(0xff211917), .58)
          : tint,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: enter,
                style: TextButton.styleFrom(
                  foregroundColor: dark ? Colors.white : Colors.black87,
                ),
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: pages,
                itemCount: slides.length,
                onPageChanged: (v) => setState(() => index = v),
                itemBuilder: (_, i) => LayoutBuilder(
                  builder: (context, box) {
                    final w = (box.maxWidth * .85).clamp(0, 390).toDouble();
                    return Center(
                      child: SizedBox(
                        width: w,
                        height: (w * 1.35).clamp(0, box.maxHeight).toDouble(),
                        child: Material(
                          elevation: 6,
                          shadowColor: Colors.black38,
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(9),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Expanded(
                                flex: 44,
                                child: SizedBox.expand(
                                  child: Image.asset(
                                    'assets/recipes/${slides[i].$4}.jpg',
                                    fit: BoxFit.cover,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 56,
                                child: Center(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          slides[i].$1,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(fontSize: 24),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          slides[i].$2,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        if (i == 0)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 12,
                                            ),
                                            child: Icon(
                                              Icons.room_service_outlined,
                                              color: theme.colorScheme.primary,
                                              size: 39,
                                            ),
                                          ),
                                        if (i == slides.length - 1)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 14,
                                            ),
                                            child: FilledButton(
                                              onPressed: enter,
                                              child: const Text('Log in'),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              height: 74,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    Semantics(
                      button: true,
                      label: 'Page ${i + 1}',
                      child: InkWell(
                        onTap: () => pages.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 16,
                          ),
                          child: CircleAvatar(
                            radius: 3.3,
                            backgroundColor: i == index
                                ? (dark ? Colors.white : Colors.black54)
                                : (dark ? Colors.white30 : Colors.white70),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
