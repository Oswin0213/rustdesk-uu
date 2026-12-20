import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/peer_model.dart';

import 'uu_tokens.dart';

/// Clean UU-style responsive peer card grid that replaces the legacy
/// colorful square tiles while keeping 100% of real peer actions.
class UuPeersGrid extends StatefulWidget {
  final String title;
  final IconData titleIcon;
  final List<Peer> peers;
  final ValueChanged<Peer> onSelectPeer;
  final VoidCallback onRefresh;

  const UuPeersGrid({
    Key? key,
    required this.title,
    required this.titleIcon,
    required this.peers,
    required this.onSelectPeer,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<UuPeersGrid> createState() => _UuPeersGridState();
}

class _UuPeersGridState extends State<UuPeersGrid> {
  final _searchCtrl = TextEditingController();
  bool _onlyOnline = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Peer> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return widget.peers.where((p) {
      if (_onlyOnline && !p.online) return false;
      if (q.isEmpty) return true;
      return p.id.toLowerCase().contains(q) ||
          p.alias.toLowerCase().contains(q) ||
          p.hostname.toLowerCase().contains(q) ||
          p.username.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    final items = _filtered;

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.titleIcon, size: 20, color: t.primary),
              const SizedBox(width: 8),
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: t.surfaceSub,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.border),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: t.textMuted,
                  ),
                ),
              ),
              const Spacer(),
              // Online filter pill
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => setState(() => _onlyOnline = !_onlyOnline),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: _onlyOnline ? t.successBg : t.surfaceSub,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _onlyOnline ? t.success : t.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 7,
                        color: _onlyOnline ? t.success : t.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        translate('Online'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              _onlyOnline ? FontWeight.w600 : FontWeight.w400,
                          color: _onlyOnline ? t.success : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Search box
              SizedBox(
                width: 200,
                height: 32,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(fontSize: 12.5, color: t.text),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: t.surfaceSub,
                    prefixIcon:
                        Icon(Icons.search_rounded, size: 15, color: t.textMuted),
                    hintText: translate('Search'),
                    hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                    contentPadding: const EdgeInsets.symmetric(vertical: 7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: t.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: t.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: t.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: translate('Refresh'),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: widget.onRefresh,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: t.surfaceSub,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: t.border),
                    ),
                    child: Icon(Icons.refresh_rounded,
                        size: 16, color: t.textSecondary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      translate('Empty'),
                      style: TextStyle(fontSize: 13, color: t.textMuted),
                    ),
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 280,
                      mainAxisExtent: 172,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _UuPeerTile(
                      peer: items[i],
                      onOpenDetail: () => widget.onSelectPeer(items[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _UuPeerTile extends StatefulWidget {
  final Peer peer;
  final VoidCallback onOpenDetail;

  const _UuPeerTile({
    required this.peer,
    required this.onOpenDetail,
  });

  @override
  State<_UuPeerTile> createState() => _UuPeerTileState();
}

class _UuPeerTileState extends State<_UuPeerTile> {
  bool _hovered = false;

  String get _title {
    final p = widget.peer;
    if (p.alias.isNotEmpty) return p.alias;
    if (p.hostname.isNotEmpty) return p.hostname;
    return p.id;
  }

  List<Color> _wallpaperColors(String platform) {
    final p = platform.toLowerCase();
    if (p.contains('mac')) {
      return const [Color(0xFF1E1B4B), Color(0xFF4F46E5)];
    }
    if (p.contains('linux')) {
      return const [Color(0xFF0F172A), Color(0xFF0F766E)];
    }
    return const [Color(0xFF60A5FA), Color(0xFF2563EB)];
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    final peer = widget.peer;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onOpenDetail,
        onDoubleTap: () => connect(context, peer.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? t.primary : t.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_hovered ? 0.08 : 0.03),
                blurRadius: _hovered ? 14 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _wallpaperColors(peer.platform),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          peer.platform.toLowerCase().contains('mac')
                              ? Icons.laptop_mac_rounded
                              : peer.platform.toLowerCase().contains('linux')
                                  ? Icons.terminal_rounded
                                  : Icons.window_rounded,
                          size: 32,
                          color: Colors.white.withOpacity(0.82),
                        ),
                      ),
                    ),
                    // Subtle hover quick actions
                    AnimatedOpacity(
                      opacity: _hovered ? 1 : 0,
                      duration: const Duration(milliseconds: 140),
                      child: Container(
                        color: Colors.black.withOpacity(0.42),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _hoverPill(
                                icon: Icons.desktop_windows_rounded,
                                label: translate('Connect'),
                                primary: true,
                                color: t.primary,
                                onTap: () => connect(context, peer.id),
                              ),
                              const SizedBox(width: 6),
                              _hoverIcon(
                                icon: Icons.terminal_rounded,
                                tooltip: translate('Terminal'),
                                onTap: () => connect(context, peer.id,
                                    isTerminal: true),
                              ),
                              const SizedBox(width: 4),
                              _hoverIcon(
                                icon: Icons.folder_open_rounded,
                                tooltip: translate('Transfer file'),
                                onTap: () => connect(context, peer.id,
                                    isFileTransfer: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Top-right status dot
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: peer.online ? t.success : t.textDisabled,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.9), width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                color: t.surface,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: t.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${peer.id}${peer.username.isNotEmpty ? ' · ${peer.username}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: t.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: t.textMuted,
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

  Widget _hoverPill({
    required IconData icon,
    required String label,
    required bool primary,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: primary ? color : Colors.white.withOpacity(0.92),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hoverIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withOpacity(0.9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Icon(icon, size: 14, color: const Color(0xFF141820)),
          ),
        ),
      ),
    );
  }
}
