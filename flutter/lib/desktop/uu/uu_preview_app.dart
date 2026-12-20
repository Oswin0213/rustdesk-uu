import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import 'uu_tokens.dart';

/// Standalone Flutter preview entry that does not require `generated_bridge.dart`.
/// Run on Windows (when stock RustDesk is closed):
///   flutter run -d windows -t lib/desktop/uu/uu_preview_app.dart
/// Or run in Chrome anytime:
///   flutter run -d chrome -t lib/desktop/uu/uu_preview_app.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1080, 700),
      minimumSize: Size(860, 580),
      center: true,
      title: 'RustDesk · UU Modern UI Preview',
      titleBarStyle: TitleBarStyle.hidden,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }
  runApp(const _UuPreviewApp());
}

class _PreviewPeer {
  final String id;
  final String name;
  final String os;
  final String env;
  final bool online;
  final String latency;
  final String resolution;
  const _PreviewPeer({
    required this.id,
    required this.name,
    required this.os,
    required this.env,
    required this.online,
    required this.latency,
    required this.resolution,
  });
}

const _demoPeers = <_PreviewPeer>[
  _PreviewPeer(
    id: '123 587 5922',
    name: 'WINS-NN',
    os: 'Windows 11 Workstation',
    env: 'DEV',
    online: true,
    latency: '12ms',
    resolution: '2560×1440',
  ),
  _PreviewPeer(
    id: '889 412 031',
    name: 'MacBook Pro',
    os: 'macOS Sequoia 15.2',
    env: 'DEV',
    online: true,
    latency: '18ms',
    resolution: '3024×1964',
  ),
  _PreviewPeer(
    id: '504 221 910',
    name: 'ubuntu-prod',
    os: 'Ubuntu 24.04 LTS',
    env: 'PROD',
    online: true,
    latency: '14ms',
    resolution: '1920×1080',
  ),
  _PreviewPeer(
    id: '375 889 104',
    name: 'OSWIN',
    os: 'Windows 11 Pro',
    env: 'HOME',
    online: false,
    latency: '离线',
    resolution: '1920×1080',
  ),
];

class _UuPreviewApp extends StatefulWidget {
  const _UuPreviewApp();

  @override
  State<_UuPreviewApp> createState() => _UuPreviewAppState();
}

class _UuPreviewAppState extends State<_UuPreviewApp> {
  ThemeMode _mode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RustDesk · UU UI',
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: false,
        brightness: Brightness.light,
        fontFamily: 'Microsoft YaHei UI',
        extensions: const [UuTokens.light],
      ),
      darkTheme: ThemeData(
        useMaterial3: false,
        brightness: Brightness.dark,
        fontFamily: 'Microsoft YaHei UI',
        extensions: const [UuTokens.dark],
      ),
      home: _PreviewShell(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: () => setState(() {
          _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }),
      ),
    );
  }
}

enum _ViewMode { main, remote, terminal }

class _OpenCmdIntent extends Intent {
  const _OpenCmdIntent();
}

class _ToggleFullscreenIntent extends Intent {
  const _ToggleFullscreenIntent();
}

class _PreviewShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const _PreviewShell({required this.isDark, required this.onToggleTheme});

  @override
  State<_PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<_PreviewShell> {
  _ViewMode _view = _ViewMode.main;
  int _peerIdx = 0;
  bool _pwdVisible = false;
  bool _heroHover = false;
  bool _tunnel1 = true;
  bool _tunnel2 = false;
  bool _termDrawer = true;
  bool _dockStealth = false;
  bool _isFullscreen = false;

  Future<void> _toggleFullscreen() async {
    final next = !_isFullscreen;
    if (!kIsWeb) {
      await windowManager.setFullScreen(next);
    }
    if (mounted) setState(() => _isFullscreen = next);
  }
  final List<String> _termLines = [
    'RustDesk Native Terminal (Encrypted P2P · 14ms)',
    'Connected to WINS-NN [PowerShell 7.4]',
    'PS C:\\Users\\Admin> status',
    '● Online  Host: WINS-NN  CPU: 18%  RAM: 42%  Net: P2P 12ms',
  ];
  final _termCtrl = TextEditingController();

  _PreviewPeer get _peer => _demoPeers[_peerIdx];

  @override
  void dispose() {
    _termCtrl.dispose();
    super.dispose();
  }

  void _openCmdPalette() {
    final t = UuTokens.of(context);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.42),
      builder: (ctx) {
        String q = '';
        return StatefulBuilder(
          builder: (ctx, setS) {
            final filtered = _demoPeers
                .where((p) =>
                    q.isEmpty ||
                    p.name.toLowerCase().contains(q.toLowerCase()) ||
                    p.id.contains(q))
                .toList();
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              alignment: const Alignment(0, -0.45),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: t.border)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                size: 18, color: t.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                autofocus: true,
                                onChanged: (v) => setS(() => q = v.trim()),
                                onSubmitted: (_) {
                                  Navigator.pop(ctx);
                                  setState(() => _view = _ViewMode.remote);
                                },
                                style: TextStyle(fontSize: 14, color: t.text),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: '输入对方设备码连接，或搜索设备...',
                                  hintStyle: TextStyle(color: t.textMuted),
                                ),
                              ),
                            ),
                            Text('ESC',
                                style:
                                    TextStyle(fontSize: 11, color: t.textMuted)),
                          ],
                        ),
                      ),
                      ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        children: [
                          for (var i = 0; i < filtered.length; i++)
                            ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              leading: Icon(Icons.desktop_windows_rounded,
                                  size: 16, color: t.primary),
                              title: Text(filtered[i].name,
                                  style:
                                      TextStyle(fontSize: 13, color: t.text)),
                              subtitle: Text(
                                  '${filtered[i].id} · ${filtered[i].os}',
                                  style: TextStyle(
                                      fontSize: 11.5, color: t.textMuted)),
                              trailing: Text(filtered[i].latency,
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: filtered[i].online
                                          ? t.success
                                          : t.textMuted)),
                              onTap: () {
                                Navigator.pop(ctx);
                                setState(() {
                                  _peerIdx = _demoPeers.indexOf(filtered[i]);
                                  _view = _ViewMode.main;
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _OpenCmdIntent(),
        SingleActivator(LogicalKeyboardKey.f11): _ToggleFullscreenIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _OpenCmdIntent: CallbackAction<_OpenCmdIntent>(
            onInvoke: (_) {
              _openCmdPalette();
              return null;
            },
          ),
          _ToggleFullscreenIntent: CallbackAction<_ToggleFullscreenIntent>(
            onInvoke: (_) {
              _toggleFullscreen();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: t.titlebar,
            body: Column(
              children: [
                if (!(_isFullscreen && _view == _ViewMode.remote))
                  _buildTitleBar(t),
                Expanded(
                  child: _view == _ViewMode.main
                      ? Row(
                          children: [
                            _buildSidebar(t),
                            Expanded(child: _buildStage(t)),
                          ],
                        )
                      : _view == _ViewMode.remote
                          ? _buildRemotePreview(t)
                          : _buildTerminalPreview(t),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleBar(UuTokens t) {
    return Container(
      height: 48,
      color: t.titlebar,
      padding: const EdgeInsets.only(left: 16, right: 10),
      child: DragToMoveArea(
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: LinearGradient(
                    colors: [t.primary, const Color(0xFF38BDF8)]),
              ),
              child: const Icon(Icons.bolt_rounded,
                  size: 15, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text('RustDesk',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: t.text)),
            const SizedBox(width: 14),
            _modeChip(t, Icons.home_outlined, '主窗口', _ViewMode.main),
            const SizedBox(width: 4),
            _modeChip(
                t, Icons.desktop_windows_outlined, '控制界面', _ViewMode.remote),
            const SizedBox(width: 4),
            _modeChip(t, Icons.terminal_rounded, '终端界面', _ViewMode.terminal),
            const Spacer(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: _openCmdPalette,
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: t.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, size: 14, color: t.textMuted),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text('输入设备码或搜索...',
                            overflow: TextOverflow.ellipsis,
                            style:
                                TextStyle(fontSize: 12, color: t.textMuted)),
                      ),
                      Text('Ctrl K',
                          style: TextStyle(fontSize: 10.5, color: t.textMuted)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              iconSize: 17,
              tooltip: _isFullscreen ? '退出全屏 (F11)' : '全屏 (F11)',
              color: _isFullscreen ? t.primary : t.textSecondary,
              icon: Icon(_isFullscreen
                  ? Icons.fullscreen_exit_rounded
                  : Icons.fullscreen_rounded),
              onPressed: _toggleFullscreen,
            ),
            IconButton(
              iconSize: 17,
              tooltip: '切换深浅色',
              color: t.textSecondary,
              icon: Icon(widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined),
              onPressed: widget.onToggleTheme,
            ),
            if (!kIsWeb) ...[
              IconButton(
                iconSize: 16,
                color: t.textSecondary,
                icon: const Icon(Icons.remove_rounded),
                onPressed: () => windowManager.minimize(),
              ),
              IconButton(
                iconSize: 14,
                color: t.textSecondary,
                icon: const Icon(Icons.crop_square_rounded),
                onPressed: () async {
                  if (await windowManager.isMaximized()) {
                    await windowManager.unmaximize();
                  } else {
                    await windowManager.maximize();
                  }
                },
              ),
              IconButton(
                iconSize: 16,
                color: t.textSecondary,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => windowManager.close(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _modeChip(
      UuTokens t, IconData icon, String label, _ViewMode mode) {
    final on = _view == mode;
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: () => setState(() => _view = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: on ? t.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: on ? t.primary : t.textSecondary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                color: on ? t.primary : t.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(UuTokens t) {
    return Container(
      width: 234,
      color: t.sidebar,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.devices_rounded,
                          size: 14, color: t.textMuted),
                      const SizedBox(width: 6),
                      Text('我的设备',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.textMuted)),
                    ],
                  ),
                ),
                for (var i = 0; i < _demoPeers.length; i++)
                  _sidebarItem(t, _demoPeers[i], i == _peerIdx, () {
                    setState(() => _peerIdx = i);
                  }),
              ],
            ),
          ),
          // My Desk compact card
          Container(
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: t.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.badge_outlined, size: 13, color: t.textMuted),
                    const SizedBox(width: 5),
                    Text('本机设备码',
                        style: TextStyle(fontSize: 11, color: t.textMuted)),
                    const Spacer(),
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: t.success)),
                    const SizedBox(width: 5),
                    Text('自建就绪',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: t.success)),
                  ],
                ),
                const SizedBox(height: 5),
                Text('123 456 789',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.text,
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.key_outlined, size: 13, color: t.textMuted),
                    const SizedBox(width: 5),
                    Text(_pwdVisible ? 'a8Kd92xQ' : '••••••••',
                        style: TextStyle(
                            fontSize: 12,
                            color: t.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()])),
                    const Spacer(),
                    InkWell(
                      onTap: () => setState(() => _pwdVisible = !_pwdVisible),
                      child: Icon(
                          _pwdVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 15,
                          color: t.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(
      UuTokens t, _PreviewPeer p, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: selected ? t.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: t.sidebarHover,
          onTap: onTap,
          child: SizedBox(
            height: 36,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (selected)
                  Positioned(
                    left: 0,
                    top: 8,
                    bottom: 8,
                    child: Container(
                      width: 3,
                      decoration: BoxDecoration(
                        color: t.primary,
                        borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(3)),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        p.os.contains('mac')
                            ? Icons.laptop_mac_rounded
                            : p.os.contains('Ubuntu')
                                ? Icons.terminal_rounded
                                : Icons.window_rounded,
                        size: 16,
                        color: selected ? t.primary : t.textMuted,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(p.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected ? t.text : t.textSecondary)),
                      ),
                      if (p.env == 'PROD')
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                              color: t.dangerBg,
                              borderRadius: BorderRadius.circular(4)),
                          child: Text('PROD',
                              style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: t.danger)),
                        ),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.online ? t.success : t.textDisabled),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStage(UuTokens t) {
    final p = _peer;
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(12)),
        border: Border(
          top: BorderSide(color: t.borderLight),
          left: BorderSide(color: t.borderLight),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.online ? t.successBg : t.sidebarActive,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(p.online ? '在线' : '离线',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.online ? t.success : t.textMuted)),
                ),
                const SizedBox(width: 10),
                Text(p.name,
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: t.text)),
                const SizedBox(width: 10),
                Text('${p.id} · ${p.os}',
                    style: TextStyle(fontSize: 12.5, color: t.textMuted)),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _view = _ViewMode.terminal),
                  icon: const Icon(Icons.terminal_rounded, size: 15),
                  label: const Text('终端'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textSecondary,
                    side: BorderSide(color: t.border),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _view = _ViewMode.remote),
                  icon: const Icon(Icons.desktop_windows_rounded, size: 15),
                  label: const Text('连接桌面'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  MouseRegion(
                    onEnter: (_) => setState(() => _heroHover = true),
                    onExit: (_) => setState(() => _heroHover = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => _view = _ViewMode.remote),
                      child: SizedBox(
                        height: 230,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: p.os.contains('mac')
                                      ? const [
                                          Color(0xFF1E1B4B),
                                          Color(0xFF4F46E5),
                                          Color(0xFFEC4899)
                                        ]
                                      : p.os.contains('Ubuntu')
                                          ? const [
                                              Color(0xFF0F172A),
                                              Color(0xFF0F766E),
                                              Color(0xFF0284C7)
                                            ]
                                          : const [
                                              Color(0xFFDCE8F8),
                                              Color(0xFF3B82F6),
                                              Color(0xFF1D4ED8)
                                            ],
                                ),
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: (_heroHover || !p.online) ? 1 : 0,
                              duration: const Duration(milliseconds: 160),
                              child: Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                        sigmaX: 10, sigmaY: 10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 22, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: p.online
                                            ? t.primary.withOpacity(0.92)
                                            : const Color(0x9E0F172A),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        p.online
                                            ? '立即远程控制 · P2P 直连'
                                            : '设备离线 · 发送局域网唤醒',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600),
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
                                    '${p.latency} · ${p.resolution}',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 11.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: 50,
                    color: t.surface,
                    child: Row(
                      children: [
                        _act(t, Icons.folder_open_rounded, '文件传输', () {}),
                        _act(t, Icons.terminal_rounded, '原生终端',
                            () => setState(() => _view = _ViewMode.terminal)),
                        _act(t, Icons.swap_horiz_rounded, '端口转发', () {}),
                        _act(t, Icons.power_settings_new_rounded, '电源 / WOL',
                            () {}),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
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
                            Icon(Icons.bolt_rounded,
                                size: 15, color: t.primary),
                            const SizedBox(width: 6),
                            Text('一键会话预设',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: t.text)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _chipBtn(t, Icons.bolt_rounded, '极速桌面 60fps',
                                () => setState(() => _view = _ViewMode.remote)),
                            _chipBtn(
                                t,
                                Icons.terminal_rounded,
                                '无桌面终端',
                                () =>
                                    setState(() => _view = _ViewMode.terminal)),
                            _chipBtn(t, Icons.visibility_off_outlined, '隐私屏控制',
                                () => setState(() => _view = _ViewMode.remote)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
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
                            Icon(Icons.swap_horiz_rounded,
                                size: 15, color: t.primary),
                            const SizedBox(width: 6),
                            Text('端口转发规则 (TCP Tunnel)',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: t.text)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Material(
                          type: MaterialType.transparency,
                          child: Column(
                            children: [
                              SwitchListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('PostgreSQL (:5432)',
                                    style: TextStyle(
                                        fontSize: 12.5, color: t.text)),
                                value: _tunnel1,
                                activeColor: t.primary,
                                onChanged: (v) => setState(() => _tunnel1 = v),
                              ),
                              SwitchListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('Dev Server (:3000)',
                                    style: TextStyle(
                                        fontSize: 12.5, color: t.text)),
                                value: _tunnel2,
                                activeColor: t.primary,
                                onChanged: (v) => setState(() => _tunnel2 = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemotePreview(UuTokens t) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF17233C), Color(0xFF233B5C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Text(
              '远程控制画面区域 · ${_peer.name} (P2P ${_peer.latency})\n点击顶部收起按钮体验「防误触微条」',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.8),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _dockStealth
                ? InkWell(
                    onTap: () => setState(() => _dockStealth = false),
                    child: Container(
                      width: 96,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xD012161F),
                          borderRadius: BorderRadius.circular(999),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.14)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              iconSize: 16,
                              tooltip: '收起为防误触微条',
                              color: Colors.white70,
                              icon: const Icon(Icons.keyboard_arrow_up_rounded),
                              onPressed: () =>
                                  setState(() => _dockStealth = true),
                            ),
                            const Icon(Icons.hd_outlined,
                                size: 15, color: Color(0xFF93C5FD)),
                            const SizedBox(width: 4),
                            const Text('超清 60fps',
                                style: TextStyle(
                                    color: Color(0xFF93C5FD), fontSize: 12)),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: _toggleFullscreen,
                              icon: Icon(
                                _isFullscreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                              label: Text(_isFullscreen ? '退出全屏' : '全屏',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  setState(() => _view = _ViewMode.terminal),
                              icon: const Icon(Icons.terminal_rounded,
                                  size: 14, color: Colors.white),
                              label: const Text('终端',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  setState(() => _view = _ViewMode.main),
                              icon: const Icon(Icons.call_end_rounded,
                                  size: 14, color: Color(0xFFF87171)),
                              label: const Text('断开',
                                  style: TextStyle(
                                      color: Color(0xFFF87171), fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 18,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                        shape: BoxShape.circle, color: t.success)),
                const SizedBox(width: 7),
                Text('直连 · ${_peer.latency} · 60fps · H.265',
                    style: const TextStyle(color: Colors.white, fontSize: 11.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTerminalPreview(UuTokens t) {
    final isProd = _peer.env == 'PROD';
    return Container(
      color: t.termBg,
      child: Column(
        children: [
          if (isProd) Container(height: 2.5, color: t.danger),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.termSurface,
              border: Border(bottom: BorderSide(color: t.termBorder)),
            ),
            child: Row(
              children: [
                if (isProd)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.danger.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('PROD',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: t.danger)),
                  ),
                Text('${_peer.name} · ${_peer.id}',
                    style: TextStyle(fontSize: 12, color: t.termText)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _termLines.clear()),
                  icon: Icon(Icons.cleaning_services_outlined,
                      size: 13, color: t.termText),
                  label: Text('清屏',
                      style: TextStyle(fontSize: 12, color: t.termText)),
                ),
                TextButton.icon(
                  onPressed: _toggleFullscreen,
                  icon: Icon(
                      _isFullscreen
                          ? Icons.fullscreen_exit_rounded
                          : Icons.fullscreen_rounded,
                      size: 14,
                      color: t.termText),
                  label: Text(_isFullscreen ? '退出全屏' : '全屏',
                      style: TextStyle(fontSize: 12, color: t.termText)),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _termDrawer = !_termDrawer),
                  icon: Icon(Icons.bolt_rounded, size: 14, color: t.primary),
                  label: Text('快捷指令',
                      style: TextStyle(fontSize: 12, color: t.primary)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView(
                            children: [
                              for (final line in _termLines)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(line,
                                      style: TextStyle(
                                          fontFamily: 'Consolas',
                                          fontSize: 13,
                                          color: t.termText)),
                                ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text('PS C:\\Users\\Admin> ',
                                style: TextStyle(
                                    fontFamily: 'Consolas',
                                    color: t.primary,
                                    fontWeight: FontWeight.w600)),
                            Expanded(
                              child: TextField(
                                controller: _termCtrl,
                                style: TextStyle(
                                    fontFamily: 'Consolas',
                                    fontSize: 13,
                                    color: t.termText),
                                decoration: const InputDecoration(
                                    isDense: true, border: InputBorder.none),
                                onSubmitted: (v) {
                                  if (v.trim().isEmpty) return;
                                  setState(() {
                                    _termLines.add('PS C:\\Users\\Admin> $v');
                                    _termLines.add('✓ Executed: $v');
                                    _termCtrl.clear();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_termDrawer)
                  Container(
                    width: 230,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: t.termSurface,
                      border: Border(left: BorderSide(color: t.termBorder)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('QUICK SNIPPETS',
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: t.termMuted)),
                        const SizedBox(height: 8),
                        for (final cmd in const [
                          'ls -la',
                          'git status -sb',
                          'df -h',
                          'sc query rustdesk'
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InkWell(
                              onTap: () => setState(() {
                                _termLines.add('PS C:\\Users\\Admin> $cmd');
                                _termLines.add('✓ Executed: $cmd');
                              }),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: t.termBg,
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(color: t.termBorder),
                                ),
                                child: Text(cmd,
                                    style: TextStyle(
                                        fontFamily: 'Consolas',
                                        fontSize: 12,
                                        color: t.termText)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _act(UuTokens t, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: t.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, color: t.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _chipBtn(UuTokens t, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: t.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: t.primary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12.5, color: t.text)),
          ],
        ),
      ),
    );
  }
}
