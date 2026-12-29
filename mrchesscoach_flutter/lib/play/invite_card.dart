import 'dart:ui' as ui;

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';
import '../widgets/surface.dart';
import 'match_controller.dart';

/// The invitation: a code to scan, and the link to send.
class InviteCard extends StatefulWidget {
  const InviteCard({super.key, required this.match, required this.onWithdraw});

  final MatchView match;
  final VoidCallback onWithdraw;

  @override
  State<InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<InviteCard> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.match.inviteUrl ?? ''));
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Play chess with me: ${widget.match.inviteUrl}',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(ui.Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      await _copy();
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final low = MediaQuery.sizeOf(context).height < 560;
    final code = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.goldDeep, width: 1.5),
      ),
      child: QrImageView(
        data: match.inviteUrl ?? '',
        size: low ? 130 : 176,
        padding: EdgeInsets.zero,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Palette.ink,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Palette.ink,
        ),
      ),
    );
    final link = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          (match.inviteCode ?? '').toUpperCase(),
          style: Typo.plain(
            24,
            color: Palette.ink,
          ).copyWith(letterSpacing: 4),
        ),
        Text(
          'We start when your friend opens the link.',
          textAlign: TextAlign.center,
          style: Typo.body(14.5, color: Palette.inkMuted),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Builder(
                builder: (context) => GameButton(
                  label: 'Share',
                  icon: FluentIcons.share_24_filled,
                  onPressed: () => _share(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GameButton(
                label: _copied ? 'Copied' : 'Copy link',
                color: ButtonColor.dark,
                onPressed: _copy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: widget.onWithdraw,
          child: Text(
            'Withdraw the invitation',
            style: Typo.body(
              13.5,
              color: Palette.inkMuted,
            ).copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: low ? 560 : 380),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Panel.dialog(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Invite a friend',
                      style: Typo.title(28, color: Palette.ink),
                    ),
                    Text(
                      '${match.tempo.explained}'
                      '${match.rated ? ', rated' : ''}',
                      style: Typo.body(14, color: Palette.inkMuted),
                    ),
                    SizedBox(height: low ? 8 : 14),
                    if (low)
                      Row(
                        children: [
                          code,
                          const SizedBox(width: 16),
                          Expanded(child: link),
                        ],
                      )
                    else ...[
                      code,
                      const SizedBox(height: 12),
                      link,
                    ],
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 8,
              right: 8,
              child: OnPaper(child: CloseStone()),
            ),
          ],
        ),
      ),
    );
  }
}
