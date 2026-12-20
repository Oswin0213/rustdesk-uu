import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' hide Dialog;
import 'package:flutter_hbb/models/peer_model.dart';

import 'uu_tokens.dart';

/// Shows the Spotlight-style quick connect & device search dialog (Ctrl+K).
Future<void> showUuCommandPalette(
  BuildContext context, {
  required List<Peer> peers,
  required ValueChanged<Peer> onSelectPeer,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.42),
    builder: (_) => _UuCommandPaletteDialog(
      peers: peers,
      onSelectPeer: onSelectPeer,
    ),
  );
}

class _UuCommandPaletteDialog extends StatefulWidget {
  final List<Peer> peers;
  final ValueChanged<Peer> onSelectPeer;

  const _UuCommandPaletteDialog({
    required this.peers,
    required this.onSelectPeer,
  });

  @override
  State<_UuCommandPaletteDialog> createState() =>
      _UuCommandPaletteDialogState();
}

class _UuCommandPaletteDialogState extends State<_UuCommandPaletteDialog> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  List<Peer> get _filteredPeers {
    final q = _query.toLowerCase();
    if (q.isEmpty) return widget.peers.take(6).toList();
    return widget.peers
        .where((p) =>
            p.id.toLowerCase().contains(q) ||
            p.alias.toLowerCase().contains(q) ||
            p.hostname.toLowerCase().contains(q) ||
            p.username.toLowerCase().contains(q))
        .take(8)
        .toList();
  }

  void _connectDirect({
    bool isTerminal = false,
    bool isFileTransfer = false,
    bool isTcpTunneling = false,
  }) {
    final target = _query.replaceAll(' ', '');
    if (target.isEmpty) return;
    Navigator.of(context).pop();
    connect(
      context,
      target,
      isTerminal: isTerminal,
      isFileTransfer: isFileTransfer,
      isTcpTunneling: isTcpTunneling,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    final peers = _filteredPeers;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      alignment: const Alignment(0, -0.45),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 440),
        child: Container(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.24),
                blurRadius: 36,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: t.border)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 18, color: t.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) {
                          if (_query.isNotEmpty) {
                            _connectDirect();
                          } else if (peers.isNotEmpty) {
                            Navigator.of(context).pop();
                            widget.onSelectPeer(peers.first);
                          }
                        },
                        style: TextStyle(fontSize: 14.5, color: t.text),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: translate('Enter Remote ID'),
                          hintStyle: TextStyle(color: t.textMuted),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: t.surfaceSub,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: t.border),
                      ),
                      child: Text(
                        'ESC',
                        style: TextStyle(fontSize: 10.5, color: t.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(8),
                  children: [
                    if (_query.isNotEmpty) ...[
                      _sectionLabel(t, translate('Connect')),
                      _cmdRow(
                        t,
                        icon: Icons.desktop_windows_rounded,
                        title: '${translate('Connect')}  $_query',
                        trailing: 'Enter',
                        onTap: () => _connectDirect(),
                      ),
                      _cmdRow(
                        t,
                        icon: Icons.terminal_rounded,
                        title: '${translate('Terminal')}  $_query',
                        trailing: translate('Terminal'),
                        onTap: () => _connectDirect(isTerminal: true),
                      ),
                      _cmdRow(
                        t,
                        icon: Icons.folder_open_rounded,
                        title: '${translate('Transfer file')}  $_query',
                        trailing: translate('File'),
                        onTap: () => _connectDirect(isFileTransfer: true),
                      ),
                      _cmdRow(
                        t,
                        icon: Icons.swap_horiz_rounded,
                        title: '${translate('TCP tunneling')}  $_query',
                        trailing: 'TCP',
                        onTap: () => _connectDirect(isTcpTunneling: true),
                      ),
                      const SizedBox(height: 6),
                    ],
                    if (peers.isNotEmpty) ...[
                      _sectionLabel(t, translate('Recent sessions')),
                      for (final peer in peers)
                        _cmdRow(
                          t,
                          icon: _peerOsIcon(peer.platform),
                          title: peer.alias.isNotEmpty
                              ? peer.alias
                              : (peer.hostname.isNotEmpty
                                  ? peer.hostname
                                  : peer.id),
                          subtitle: '${peer.id} · ${peer.platform}',
                          online: peer.online,
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onSelectPeer(peer);
                          },
                        ),
                    ] else if (_query.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        child: Center(
                          child: Text(
                            translate('Enter Remote ID'),
                            style: TextStyle(fontSize: 12.5, color: t.textMuted),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(UuTokens t, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: t.textMuted,
        ),
      ),
    );
  }

  Widget _cmdRow(
    UuTokens t, {
    required IconData icon,
    required String title,
    String? subtitle,
    String? trailing,
    bool? online,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: t.primarySoft,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Icon(icon, size: 16, color: t.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: t.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
              if (online != null)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online ? t.success : t.textDisabled,
                  ),
                ),
              if (trailing != null)
                Text(
                  trailing,
                  style: TextStyle(fontSize: 11.5, color: t.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _peerOsIcon(String platform) {
  final p = platform.toLowerCase();
  if (p.contains('win')) return Icons.window_rounded;
  if (p.contains('mac')) return Icons.laptop_mac_rounded;
  if (p.contains('linux')) return Icons.terminal_rounded;
  if (p.contains('android') || p.contains('ios')) {
    return Icons.smartphone_rounded;
  }
  return Icons.computer_rounded;
}
