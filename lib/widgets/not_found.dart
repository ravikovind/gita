import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/utils/responsive.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

class NotFound extends StatelessWidget {
  const NotFound({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = compact(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          children: [
            if (mobile)
              Image(
                image: const AssetImage("gita/krishna.png"),
                fit: BoxFit.contain,
                height: MediaQuery.of(context).size.height * 0.25,
              ),
            const SizedBox(
              height: 16.0,
            ),
            ListTile(
              title: Text(
                AppLocalizations.of(context)?.notFound ??
                    'Not Found/खोज नहीं मिली',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(
              height: 16.0,
            ),
            OutlinedButton.icon(
              onPressed: () => context.pushReplacementNamed('/'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(200, 48.0),
              ),
              icon: const Icon(
                LucideIcons.arrow_left,
              ),
              label: const Text('Go Back/वापस जाएं'),
            ),
          ],
        ),
      ),
    );
  }
}
