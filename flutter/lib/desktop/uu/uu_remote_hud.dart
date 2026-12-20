import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';

import 'uu_tokens.dart';

/// Compact bottom-right floating HUD for remote desktop sessions.
/// Provides one-click companion actions (Terminal / File Transfer) without
/// crowding the top edge of the remote desktop.
class UuRemoteHud extends StatefulWidget {
  final String peerId;

  const UuRemoteHud({
    Key? key,
    required this.peerId,
  }) : super(key: key);

  @override
  State<UuRemoteHud> createState() => _UuRemoteHudState();
}

class _UuRemoteHudState extends State<UuRemoteHud> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    return Positioned(
      right: 16,
      bottom: 18,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: _collapsed ? 8 : 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: const Color(0xC811151E),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withOpacity(0.14)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.success,
                  ),
                ),
                if (!_collapsed) ...[
                  const SizedBox(width: 7),
                  Text(
                    widget.peerId,
                    style: const TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  _sep(),
                  Obx(() {
                    final isFull = stateGlobal.fullscreen.isTrue;
                    return _hudBtn(
                      icon: isFull
                          ? Icons.fullscreen_exit_rounded
                          : Icons.fullscreen_rounded,
                      tooltip: isFull
                          ? translate('Exit Fullscreen')
                          : translate('Fullscreen'),
                      onTap: () => stateGlobal.setFullscreen(!isFull),
                    );
                  }),
                  const SizedBox(width: 2),
                  _hudBtn(
                    icon: Icons.terminal_rounded,
                    tooltip: translate('Terminal'),
                    onTap: () =>
                        connect(context, widget.peerId, isTerminal: true),
                  ),
                  const SizedBox(width: 2),
                  _hudBtn(
                    icon: Icons.folder_open_rounded,
                    tooltip: translate('Transfer file'),
                    onTap: () =>
                        connect(context, widget.peerId, isFileTransfer: true),
                  ),
                ],
                const SizedBox(width: 2),
                _hudBtn(
                  icon: _collapsed
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  tooltip: _collapsed ? 'Expand HUD' : 'Collapse HUD',
                  onTap: () => setState(() => _collapsed = !_collapsed),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sep() => Container(
        width: 1,
        height: 12,
        margin: const EdgeInsets.symmetric(horizontal: 7),
        color: Colors.white.withOpacity(0.16),
      );

  Widget _hudBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 14, color: const Color(0xFFDCE3EE)),
        ),
      ),
    );
  }
}
