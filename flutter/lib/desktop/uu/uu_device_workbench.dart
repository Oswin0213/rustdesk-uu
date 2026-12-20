import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/peer_model.dart';

import 'uu_tokens.dart';

/// Device-centric workbench inspired by UU Remote, adapted for RustDesk workflows.
class UuDeviceWorkbench extends StatefulWidget {
  final Peer? peer;
  final VoidCallback onOpenCommandPalette;

  const UuDeviceWorkbench({
    Key? key,
    required this.peer,
    required this.onOpenCommandPalette,
  }) : super(key: key);

  @override
  State<UuDeviceWorkbench> createState() => _UuDeviceWorkbenchState();
}

class _UuDeviceWorkbenchState extends State<UuDeviceWorkbench> {
  bool _heroHovered = false;
  bool _forceRelay = false;

  @override
  void didUpdateWidget(covariant UuDeviceWorkbench oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.peer?.id != widget.peer?.id) {
      _forceRelay = widget.peer?.forceAlwaysRelay ?? false;
    }
  }

  String _displayName(Peer peer) {
    if (peer.alias.isNotEmpty) return peer.alias;
    if (peer.hostname.isNotEmpty) return peer.hostname;
    return peer.id;
  }

  void _launch(
    Peer peer, {
    bool isFileTransfer = false,
    bool isTerminal = false,
    bool isTcpTunneling = false,
    bool isViewCamera = false,
  }) {
    connect(
      context,
      peer.id,
      isFileTransfer: isFileTransfer,
      isTerminal: isTerminal,
      isTcpTunneling: isTcpTunneling,
      isViewCamera: isViewCamera,
      forceRelay: _forceRelay || peer.forceAlwaysRelay,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    final peer = widget.peer;
    if (peer == null) {
      return _buildEmptyWorkbench(t);
    }

    final title = _displayName(peer);
    final osLabel = peer.platform.isNotEmpty ? peer.platform : 'Desktop';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: status pill + device title + primary actions
          Row(
            children: [
              _statusPill(t, peer.online),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: t.text,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: translate('Copy'),
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: peer.id));
                    showToast(translate('Copied'));
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Text(
                      '${peer.id} · $osLabel',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: t.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              _ghostButton(
                t,
                icon: Icons.terminal_rounded,
                label: translate('Terminal'),
                onTap: () => _launch(peer, isTerminal: true),
              ),
              const SizedBox(width: 8),
              _primaryButton(
                t,
                icon: Icons.desktop_windows_rounded,
                label: translate('Connect'),
                onTap: () => _launch(peer),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hero preview card + seamless bottom action bar
          Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                      Theme.of(context).brightness == Brightness.dark
                          ? 0.24
                          : 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                MouseRegion(
                  onEnter: (_) => setState(() => _heroHovered = true),
                  onExit: (_) => setState(() => _heroHovered = false),
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _launch(peer),
                    child: SizedBox(
                      height: 232,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedScale(
                            scale: _heroHovered ? 1.02 : 1.0,
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            child: _PlatformWallpaper(
                              platform: peer.platform,
                              offline: !peer.online,
                            ),
                          ),
                          AnimatedOpacity(
                            opacity: (_heroHovered || !peer.online) ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 160),
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: BackdropFilter(
                                  filter:
                                      ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 22, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: peer.online
                                          ? t.primary.withOpacity(0.92)
                                          : const Color(0x9E0F172A),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                          color:
                                              Colors.white.withOpacity(0.25)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          peer.online
                                              ? Icons.play_arrow_rounded
                                              : Icons.power_settings_new_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          peer.online
                                              ? translate('Connect')
                                              : '${translate('Offline')} · ${translate('Connect')}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${peer.username.isNotEmpty ? '${peer.username}@' : ''}${peer.hostname.isNotEmpty ? peer.hostname : peer.id}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Seamless bottom action bar
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border(top: BorderSide(color: t.borderLight)),
                  ),
                  child: Row(
                    children: [
                      _heroAction(
                        t,
                        icon: Icons.folder_open_rounded,
                        label: translate('Transfer file'),
                        onTap: () => _launch(peer, isFileTransfer: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.terminal_rounded,
                        label: translate('Terminal'),
                        onTap: () => _launch(peer, isTerminal: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.swap_horiz_rounded,
                        label: translate('TCP tunneling'),
                        onTap: () => _launch(peer, isTcpTunneling: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.videocam_outlined,
                        label: translate('View camera'),
                        onTap: () => _launch(peer, isViewCamera: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Lower 2-column workbench: Presets + Device context
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 680;
              final presets = _buildPresetsPanel(t, peer);
              final contextPanel = _buildContextPanel(t, peer);
              if (narrow) {
                return Column(
                  children: [
                    presets,
                    const SizedBox(height: 14),
                    contextPanel,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: presets),
                  const SizedBox(width: 16),
                  Expanded(flex: 10, child: contextPanel),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsPanel(UuTokens t, Peer peer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surfaceSub,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 15, color: t.primary),
              const SizedBox(width: 6),
              Text(
                translate('Remote Desktop'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.7,
            children: [
              _presetTile(
                t,
                icon: Icons.bolt_rounded,
                iconBg: t.primarySoft,
                iconColor: t.primary,
                title: translate('Connect'),
                subtitle: 'Remote Desktop',
                onTap: () => _launch(peer),
              ),
              _presetTile(
                t,
                icon: Icons.terminal_rounded,
                iconBg: t.successBg,
                iconColor: t.success,
                title: translate('Terminal'),
                subtitle: 'Native Shell',
                onTap: () => _launch(peer, isTerminal: true),
              ),
              _presetTile(
                t,
                icon: Icons.folder_copy_outlined,
                iconBg: t.warningBg,
                iconColor: t.warning,
                title: translate('Transfer file'),
                subtitle: 'Direct File Sync',
                onTap: () => _launch(peer, isFileTransfer: true),
              ),
              _presetTile(
                t,
                icon: Icons.lan_outlined,
                iconBg: t.purpleBg,
                iconColor: t.purple,
                title: translate('TCP tunneling'),
                subtitle: 'Port Forwarding',
                onTap: () => _launch(peer, isTcpTunneling: true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContextPanel(UuTokens t, Peer peer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surfaceSub,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: t.primary),
              const SizedBox(width: 6),
              Text(
                translate('ID'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(t, Icons.tag_rounded, 'ID', peer.id),
          const SizedBox(height: 8),
          _infoRow(
              t,
              Icons.person_outline_rounded,
              translate('Username'),
              peer.username.isNotEmpty
                  ? '${peer.username} (${peer.hostname})'
                  : (peer.hostname.isNotEmpty ? peer.hostname : '-')),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate('Connect via relay'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: t.text,
                        ),
                      ),
                      Text(
                        'Force relay route for this session',
                        style: TextStyle(fontSize: 11, color: t.textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _forceRelay,
                  activeColor: t.primary,
                  onChanged: (v) => setState(() => _forceRelay = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWorkbench(UuTokens t) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: t.surfaceSub,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: t.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.desktop_windows_rounded,
                    color: t.primary, size: 24),
              ),
              const SizedBox(height: 14),
              Text(
                translate('Control Remote Desktop'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                translate('Enter Remote ID'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: t.textMuted),
              ),
              const SizedBox(height: 18),
              _primaryButton(
                t,
                icon: Icons.search_rounded,
                label: '${translate('Connect')} (Ctrl+K)',
                onTap: widget.onOpenCommandPalette,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusPill(UuTokens t, bool online) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: online ? t.successBg : t.sidebarActive,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            online ? Icons.check_circle_rounded : Icons.do_not_disturb_on_rounded,
            size: 12,
            color: online ? t.success : t.textMuted,
          ),
          const SizedBox(width: 5),
          Text(
            online ? translate('Online') : translate('Offline'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: online ? t.success : t.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(
    UuTokens t, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: t.primary,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: t.primaryHover,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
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

  Widget _ghostButton(
    UuTokens t, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: t.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: t.surfaceHover,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: t.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12.5, color: t.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroAction(
    UuTokens t, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          hoverColor: t.surfaceSub,
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: t.textSecondary),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vDivider(UuTokens t) => Container(
        width: 1,
        height: 20,
        color: t.divider,
      );

  Widget _presetTile(
    UuTokens t, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: t.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: t.surfaceHover,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.border),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: t.text,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: t.textMuted),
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

  Widget _infoRow(UuTokens t, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: t.textMuted),
          const SizedBox(width: 7),
          Text(label, style: TextStyle(fontSize: 12, color: t.textMuted)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: t.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformWallpaper extends StatelessWidget {
  final String platform;
  final bool offline;

  const _PlatformWallpaper({required this.platform, required this.offline});

  @override
  Widget build(BuildContext context) {
    final p = platform.toLowerCase();
    final List<Color> colors;
    if (p.contains('mac')) {
      colors = const [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFFEC4899)];
    } else if (p.contains('linux')) {
      colors = const [Color(0xFF0F172A), Color(0xFF0F766E), Color(0xFF0284C7)];
    } else {
      colors = const [Color(0xFFDCE8F8), Color(0xFF3B82F6), Color(0xFF1D4ED8)];
    }

    final widget = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -50,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.14),
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.09),
              ),
            ),
          ),
        ],
      ),
    );

    if (!offline) return widget;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.72, 0.22, 0.06, 0, 0,
        0.22, 0.72, 0.06, 0, 0,
        0.22, 0.22, 0.56, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: widget,
    );
  }
}
