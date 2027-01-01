import 'package:material_ui/material_ui.dart';

/// Fixed-size (1080x1350) branded card rendered off-screen and captured
/// via [RepaintBoundary] to produce a shareable PNG. Size/aspect ratio
/// matches Instagram post/story and WhatsApp status dimensions.
class VerseShareCard extends StatelessWidget {
  const VerseShareCard({
    super.key,
    required this.reference,
    required this.sanskrit,
    required this.translation,
    required this.footer,
  });

  /// e.g. "Chapter 2 · Verse 47"
  final String reference;
  final String sanskrit;
  final String translation;

  /// e.g. "Gita AI"
  final String footer;

  static const Size size = Size(1080, 1350);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primaryContainer,
              colorScheme.surface,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              bottom: -40,
              child: Opacity(
                opacity: 0.08,
                child: Image.asset(
                  'gita/krishna.png',
                  width: 520,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(72, 72, 72, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'gita/logo.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        reference,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(flex: 2),
                  Text(
                    sanskrit,
                    textAlign: TextAlign.center,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: 64,
                    height: 3,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    translation,
                    textAlign: TextAlign.center,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(flex: 3),
                  Text(
                    footer,
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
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
