import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gita/core/utils/responsive.dart';
import 'package:go_router/go_router.dart';

class NotFound extends StatelessWidget {
  const NotFound({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = compact(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          if (mobile)
            const Image(
              image: AssetImage("gita/krisna.png"),
              fit: BoxFit.contain,
            ),
          const SizedBox(
            height: 16.0,
          ),
          ListTile(
            title: Text(
              AppLocalizations.of(context)?.notFound ??
                  'Not Found/खोज नहीं मिली',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          const SizedBox(
            height: 16.0,
          ),
          OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back,
            ),
            label: const Text('Go Back/वापस जाएं'),
          ),
        ],
      ),
    );
  }
}
