import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/primal_colors.dart';
import '../../theme/primal_typography.dart';

/// Modal dialog presenting offline Daily Puzzle Skyline and Replay codes.
class ShareDialog extends StatefulWidget {
  final String shareText;
  final String replayCode;
  final int maxChain;

  const ShareDialog({
    super.key,
    required this.shareText,
    required this.replayCode,
    required this.maxChain,
  });

  @override
  State<ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<ShareDialog> {
  bool _copied = false;

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: widget.shareText));
    setState(() => _copied = true);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: PrimalColors.accent.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.share_rounded,
                    color: PrimalColors.accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('OFFLINE SHARE',
                      style: PrimalTypography.displayMedium),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Skyline visual box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PrimalColors.backgroundBase,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PrimalColors.surfaceCardBorder),
              ),
              child: SelectableText(
                widget.shareText,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: PrimalColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Replay Code Pill
            if (widget.replayCode.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: PrimalColors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('REPLAY: ', style: PrimalTypography.caption),
                    Expanded(
                      child: Text(
                        widget.replayCode,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: PrimalColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Copy Action Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _copied ? PrimalColors.success : PrimalColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _copyToClipboard,
              icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded,
                  size: 18),
              label: Text(
                _copied ? 'COPIED TO CLIPBOARD!' : 'COPY SHARE TEXT',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CLOSE',
                  style: TextStyle(color: PrimalColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
