import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

import 'uu_remote_power.dart';
import 'uu_tokens.dart';

/// Clean, strictly-aligned UU-style device workbench.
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top header: left info + single right-aligned primary CTA
          Row(
            children: [
              Expanded(
                child: Row(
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          child: Text(
                            peer.id,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: t.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _primaryButton(
                t,
                icon: Icons.desktop_windows_rounded,
                label: '连接',
                onTap: () => _launch(peer),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hero preview card + 5 concise actions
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
                      height: 224,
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
                                              : Icons
                                                  .wifi_tethering_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          peer.online ? '远程控制' : '设备离线',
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
                                color: Colors.black.withOpacity(0.38),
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

                // Concise 5-item action bar (zero duplication)
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border(top: BorderSide(color: t.borderLight)),
                  ),
                  child: Row(
                    children: [
                      _heroAction(
                        t,
                        icon: Icons.folder_open_rounded,
                        label: '文件',
                        onTap: () => _launch(peer, isFileTransfer: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.terminal_rounded,
                        label: '终端',
                        onTap: () => _launch(peer, isTerminal: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.swap_horiz_rounded,
                        label: '端口',
                        onTap: () => _launch(peer, isTcpTunneling: true),
                      ),
                      _vDivider(t),
                      _heroAction(
                        t,
                        icon: Icons.videocam_outlined,
                        label: '摄像头',
                        onTap: () => _launch(peer, isViewCamera: true),
                      ),
                      _vDivider(t),
                      _powerMenuAction(t, peer),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Equal-height 2-column bottom cards (Info + Options, no duplicated buttons)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildDeviceInfoCard(t, peer, osLabel)),
                const SizedBox(width: 16),
                Expanded(child: _buildOptionsCard(t, peer)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoCard(UuTokens t, Peer peer, String osLabel) {
    final hostDisplay = peer.username.isNotEmpty
        ? (peer.hostname.isNotEmpty
            ? '${peer.username} · ${peer.hostname}'
            : peer.username)
        : (peer.hostname.isNotEmpty ? peer.hostname : '-');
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
                '设备',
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
          _infoRow(t, Icons.person_outline_rounded, '主机', hostDisplay),
          const SizedBox(height: 8),
          _infoRow(t, Icons.computer_rounded, '系统', osLabel),
        ],
      ),
    );
  }

  Widget _buildOptionsCard(UuTokens t, Peer peer) {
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
              Icon(Icons.tune_rounded, size: 15, color: t.primary),
              const SizedBox(width: 6),
              Text(
                '选项',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                Icon(Icons.route_rounded, size: 14, color: t.textMuted),
                const SizedBox(width: 8),
                Text(
                  '强制中继',
                  style: TextStyle(fontSize: 12.5, color: t.text),
                ),
                const Spacer(),
                Transform.scale(
                  scale: 0.78,
                  child: Switch(
                    value: _forceRelay,
                    activeColor: t.primary,
                    onChanged: (v) => setState(() => _forceRelay = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _actionRow(
            t,
            icon: Icons.wifi_tethering_rounded,
            label: '网络唤醒 (WOL)',
            trailing: '发送',
            onTap: () {
              bind.mainWol(id: peer.id);
              showToast('已发送唤醒 · ${peer.id}');
            },
          ),
          const SizedBox(height: 8),
          _actionRow(
            t,
            icon: Icons.copy_rounded,
            label: '复制设备 ID',
            trailing: '复制',
            onTap: () {
              Clipboard.setData(ClipboardData(text: peer.id));
              showToast(translate('Copied'));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWorkbench(UuTokens t) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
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
                '暂无设备',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: t.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '按 Ctrl+K 输入对方 ID 快速连接',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: t.textMuted),
              ),
              const SizedBox(height: 18),
              _primaryButton(
                t,
                icon: Icons.search_rounded,
                label: '快速连接',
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: online ? t.successBg : t.sidebarActive,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? t.success : t.textMuted,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            online ? '在线' : '离线',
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                Icon(icon, size: 15, color: t.textSecondary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(fontSize: 13, color: t.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _powerMenuAction(UuTokens t, Peer peer) {
    return Expanded(
      child: PopupMenuButton<String>(
        tooltip: '电源',
        offset: const Offset(0, -145),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onSelected: (value) {
          if (value == 'shutdown') {
            confirmAndRunRemotePowerAction(
              context,
              peer: peer,
              action: UuPowerAction.shutdown,
              forceRelay: _forceRelay,
            );
          } else if (value == 'reboot') {
            confirmAndRunRemotePowerAction(
              context,
              peer: peer,
              action: UuPowerAction.reboot,
              forceRelay: _forceRelay,
            );
          } else if (value == 'wol') {
            bind.mainWol(id: peer.id);
            showToast('已发送唤醒 · ${peer.id}');
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem<String>(
            value: 'shutdown',
            child: Row(
              children: [
                Icon(Icons.power_settings_new_rounded,
                    size: 16, color: t.danger),
                const SizedBox(width: 8),
                const Text('直接关机'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'reboot',
            child: Row(
              children: [
                Icon(Icons.restart_alt_rounded, size: 16, color: t.warning),
                const SizedBox(width: 8),
                const Text('直接重启'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: 'wol',
            child: Row(
              children: [
                Icon(Icons.wifi_tethering_rounded, size: 16, color: t.primary),
                const SizedBox(width: 8),
                const Text('网络唤醒 (WOL)'),
              ],
            ),
          ),
        ],
        child: SizedBox(
          height: 50,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.power_settings_new_rounded,
                    size: 15, color: t.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '电源',
                  style: TextStyle(fontSize: 13, color: t.textSecondary),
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
        height: 18,
        color: t.divider,
      );

  Widget _infoRow(UuTokens t, IconData icon, String label, String value) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: t.textMuted),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 12.5, color: t.textMuted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.right,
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

  Widget _actionRow(
    UuTokens t, {
    required IconData icon,
    required String label,
    required String trailing,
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
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 14, color: t.textMuted),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 12.5, color: t.text)),
              const Spacer(),
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: t.primary,
                ),
              ),
            ],
          ),
        ),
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
    final IconData osIcon;
    if (p.contains('mac')) {
      colors = const [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF7C3AED)];
      osIcon = Icons.laptop_mac_rounded;
    } else if (p.contains('linux')) {
      colors = const [Color(0xFF0F172A), Color(0xFF0F766E), Color(0xFF0284C7)];
      osIcon = Icons.terminal_rounded;
    } else {
      colors = const [Color(0xFF93C5FD), Color(0xFF3B82F6), Color(0xFF1D4ED8)];
      osIcon = Icons.window_rounded;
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
            right: -50,
            top: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.14),
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -60,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          // Subtle centered frosted OS emblem
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.24)),
              ),
              child: Icon(osIcon, size: 28, color: Colors.white.withOpacity(0.9)),
            ),
          ),
          // Subtle simulated desktop taskbar silhouette at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28,
            child: Container(
              color: Colors.black.withOpacity(0.16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(i == 0 ? 0.55 : 0.25),
                        borderRadius: BorderRadius.circular(3.5),
                      ),
                    ),
                ],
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
