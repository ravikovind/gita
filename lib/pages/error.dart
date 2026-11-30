import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/route/routes.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

class ErrorPage extends StatelessWidget {
  final String message;

  const ErrorPage({
    super.key,
    this.message = 'Something went wrong!',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Error Icon
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        padding: const EdgeInsets.all(32.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context)
                              .colorScheme
                              .errorContainer
                              .withValues(alpha: 0.3),
                        ),
                        child: Icon(
                          LucideIcons.info,
                          size: 80,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Error Title
                Text(
                  'Oops!',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),

                const SizedBox(height: 16),

                // Error Message
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),

                const SizedBox(height: 32),

                // Action Buttons
                Column(
                  children: [
                    const SizedBox(height: 12),

                    // Go Home Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                        icon: const Icon(LucideIcons.house),
                        label: Text(
                          'Go to Home',
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Report Problem Button
                    TextButton.icon(
                      onPressed: () => context.pushNamed(kContactUsRoute),
                      icon: const Icon(LucideIcons.bug, size: 18),
                      label: Text(
                        AppLocalizations.of(context)?.contactUs ?? 'Contact Us',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
