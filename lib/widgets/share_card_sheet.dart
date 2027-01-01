import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:gita/core/utils/image_share.dart';
import 'package:gita/widgets/verse_share_card.dart';

/// Bottom sheet previewing a [VerseShareCard] and sharing it as a PNG.
class ShareCardSheet extends StatefulWidget {
  const ShareCardSheet({
    super.key,
    required this.reference,
    required this.sanskrit,
    required this.translation,
    required this.footer,
    required this.fileName,
    this.shareText,
    this.isHindi = false,
  });

  final String reference;
  final String sanskrit;
  final String translation;
  final String footer;
  final String fileName;
  final bool isHindi;

  /// Optional caption/link included alongside the image where supported.
  final String? shareText;

  static Future<void> show(
    BuildContext context, {
    required String reference,
    required String sanskrit,
    required String translation,
    required String footer,
    required String fileName,
    String? shareText,
    bool isHindi = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ShareCardSheet(
        reference: reference,
        sanskrit: sanskrit,
        translation: translation,
        footer: footer,
        fileName: fileName,
        shareText: shareText,
        isHindi: isHindi,
      ),
    );
  }

  @override
  State<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<ShareCardSheet> {
  final _boundaryKey = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final bytes = await captureRepaintBoundaryAsPng(_boundaryKey);
      final savedPath = await shareImageBytes(
        bytes,
        fileName: widget.fileName,
        text: widget.shareText,
      );
      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to $savedPath')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create image: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cardSize = VerseShareCard.size;
                final maxHeight = MediaQuery.of(context).size.height * 0.6;
                final scale = [
                  constraints.maxWidth / cardSize.width,
                  maxHeight / cardSize.height,
                ].reduce((a, b) => a < b ? a : b);
                return SizedBox(
                  width: cardSize.width * scale,
                  height: cardSize.height * scale,
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: VerseShareCard(
                        reference: widget.reference,
                        sanskrit: widget.sanskrit,
                        translation: widget.translation,
                        footer: widget.footer,
                        isHindi: widget.isHindi,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16.0),
            ElevatedButton.icon(
              onPressed: _busy ? null : _share,
              icon: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.share),
              label: Text(_busy ? 'Preparing image...' : 'Share image'),
            ),
          ],
        ),
      ),
    );
  }
}
