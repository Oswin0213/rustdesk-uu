import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';

import 'uu_tokens.dart';

class _TermSnippet {
  final String title;
  final String cmd;
  const _TermSnippet(this.title, this.cmd);
}

/// UU-styled chrome around the native RustDesk terminal surface:
/// - Environment badge (highlights PROD hosts in red)
/// - Quick actions (clear, open files/desktop on same host, toggle drawer)
/// - Collapsible right-side quick command snippets drawer
class UuTerminalChrome extends StatefulWidget {
  final String peerId;
  final ValueChanged<String> onSendCommand;
  final Widget terminalBody;

  const UuTerminalChrome({
    Key? key,
    required this.peerId,
    required this.onSendCommand,
    required this.terminalBody,
  }) : super(key: key);

  @override
  State<UuTerminalChrome> createState() => _UuTerminalChromeState();
}

class _UuTerminalChromeState extends State<UuTerminalChrome> {
  bool _showDrawer = false;
  final List<_TermSnippet> _snippets = [
    const _TermSnippet('List directory', 'ls -la'),
    const _TermSnippet('Disk usage', 'df -h'),
    const _TermSnippet('System uptime', 'uptime'),
    const _TermSnippet('Git status', 'git status -sb'),
    const _TermSnippet('Network interfaces', 'ip a || ipconfig'),
  ];

  bool get _isProdHost {
    final alias =
        bind.mainGetPeerOptionSync(id: widget.peerId, key: 'alias').toLowerCase();
    return alias.contains('prod') || widget.peerId.toLowerCase().contains('prod');
  }

  String get _hostLabel {
    final alias = bind.mainGetPeerOptionSync(id: widget.peerId, key: 'alias');
    return alias.isNotEmpty ? '$alias (${widget.peerId})' : widget.peerId;
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    final isProd = _isProdHost;

    return Container(
      color: t.termBg,
      child: Column(
        children: [
          if (isProd)
            Container(
              height: 2.5,
              width: double.infinity,
              color: t.danger,
            ),
          // Compact sub-toolbar
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.termSurface,
              border: Border(bottom: BorderSide(color: t.termBorder)),
            ),
            child: Row(
              children: [
                if (isProd) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.danger.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'PROD',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: t.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.success,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    _hostLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: t.termText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                _toolBtn(
                  t,
                  icon: Icons.cleaning_services_outlined,
                  label: translate('Clear'),
                  onTap: () => widget.onSendCommand('clear'),
                ),
                const SizedBox(width: 6),
                _toolBtn(
                  t,
                  icon: Icons.folder_open_rounded,
                  label: translate('File'),
                  onTap: () =>
                      connect(context, widget.peerId, isFileTransfer: true),
                ),
                const SizedBox(width: 6),
                _toolBtn(
                  t,
                  icon: Icons.desktop_windows_rounded,
                  label: translate('Remote Desktop'),
                  onTap: () => connect(context, widget.peerId),
                ),
                const SizedBox(width: 6),
                Obx(() {
                  final isFull = stateGlobal.fullscreen.isTrue;
                  return _toolBtn(
                    t,
                    icon: isFull
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    label: isFull
                        ? translate('Exit Fullscreen')
                        : translate('Fullscreen'),
                    onTap: () => stateGlobal.setFullscreen(!isFull),
                  );
                }),
                const SizedBox(width: 6),
                _toolBtn(
                  t,
                  icon: Icons.bolt_rounded,
                  label: 'Snippets',
                  active: _showDrawer,
                  onTap: () => setState(() => _showDrawer = !_showDrawer),
                ),
              ],
            ),
          ),

          // Terminal surface + collapsible quick snippets drawer
          Expanded(
            child: Row(
              children: [
                Expanded(child: widget.terminalBody),
                if (_showDrawer) _buildSnippetsDrawer(t),
              ],
            ),
          ),

          // Minimal status bar
          Container(
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.termSurface,
              border: Border(top: BorderSide(color: t.termBorder)),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 12, color: t.termMuted),
                const SizedBox(width: 5),
                Text(
                  'UTF-8 · Encrypted P2P',
                  style: TextStyle(fontSize: 11, color: t.termMuted),
                ),
                const Spacer(),
                Icon(Icons.mouse_outlined, size: 12, color: t.termMuted),
                const SizedBox(width: 5),
                Text(
                  'Right-click: Copy / Paste',
                  style: TextStyle(fontSize: 11, color: t.termMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSnippetsDrawer(UuTokens t) {
    return Container(
      width: 236,
      decoration: BoxDecoration(
        color: t.termSurface,
        border: Border(left: BorderSide(color: t.termBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, size: 13, color: t.primary),
                const SizedBox(width: 5),
                Text(
                  'QUICK SNIPPETS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: t.termMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
              itemCount: _snippets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (_, i) {
                final s = _snippets[i];
                return Material(
                  color: t.termBg,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: t.primary.withOpacity(0.14),
                    onTap: () => widget.onSendCommand(s.cmd),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: t.termBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.termText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.cmd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: t.termMuted,
                              fontFamily: 'monospace',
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
        ],
      ),
    );
  }

  Widget _toolBtn(
    UuTokens t, {
    required IconData icon,
    required String label,
    bool active = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active ? t.primary.withOpacity(0.22) : t.termBg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        hoverColor: t.primary.withOpacity(0.16),
        onTap: onTap,
        child: Container(
          height: 25,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? t.primary : t.termBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: active ? t.primaryHover : t.termText,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: active ? t.primaryHover : t.termText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
