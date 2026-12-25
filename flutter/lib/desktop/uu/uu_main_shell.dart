import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_hbb/models/ab_model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'uu_command_palette.dart';
import 'uu_device_workbench.dart';
import 'uu_peers_grid.dart';
import 'uu_tokens.dart';

enum _UuNavSection { device, allDevices, favorites, lan, addressBook, settings }

class _OpenCommandPaletteIntent extends Intent {
  const _OpenCommandPaletteIntent();
}

class _ToggleFullscreenIntent extends Intent {
  const _ToggleFullscreenIntent();
}

/// Main desktop shell implementing the UU-inspired minimal layout
/// while delegating all business logic to RustDesk's existing models & FFI.
class UuMainShell extends StatefulWidget {
  final DesktopTabController tabController;

  const UuMainShell({
    Key? key,
    required this.tabController,
  }) : super(key: key);

  @override
  State<UuMainShell> createState() => _UuMainShellState();
}

class _UuMainShellState extends State<UuMainShell> with WindowListener {
  StreamSubscription<DesktopTabState>? _tabSub;
  Timer? _statusTimer;
  Timer? _onlineTimer;
  final RxBool _svcStopped = false.obs;

  _UuNavSection _section = _UuNavSection.device;
  String? _selectedPeerId;
  SettingsTabKey _settingsTab = SettingsTabKey.general;
  bool _devicesExpanded = true;
  bool _manageExpanded = true;
  bool _pwdVisible = false;
  bool _isFullscreen = false;

  Peers get _recentModel => gFFI.recentPeersModel;
  Peers get _favModel => gFFI.favoritePeersModel;
  Peers get _lanModel => gFFI.lanPeersModel;
  Peers get _abModel => gFFI.abModel.peersModel;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    if (!Get.isRegistered<RxBool>(tag: 'stop-service')) {
      Get.put<RxBool>(_svcStopped, tag: 'stop-service');
    }
    _ensureComfortableWindowSize();
    _recentModel.addListener(_onPeersUpdated);
    _favModel.addListener(_onPeersUpdated);
    _lanModel.addListener(_onPeersUpdated);
    _abModel.addListener(_onPeersUpdated);

    // Load initial peer lists from Rust core.
    bind.mainLoadRecentPeers();
    bind.mainLoadFavPeers();
    bind.mainLoadLanPeers();

    // Poll local ID, temporary password, and rendezvous/service status (replaces
    // the timers previously hosted inside DesktopHomePage & OnlineStatusWidget).
    _statusTimer = periodic_immediate(const Duration(seconds: 1), () async {
      if (!mounted) return;
      await gFFI.serverModel.fetchID();
      await _updateSvcStatus();
    });

    // Periodically refresh online dots for sidebar & grid peers.
    _onlineTimer = periodic_immediate(const Duration(seconds: 15), () async {
      if (!mounted) return;
      final ids = <String>{
        ..._recentModel.peers.map((e) => e.id),
        ..._favModel.peers.map((e) => e.id),
      }.toList();
      if (ids.isNotEmpty) {
        bind.queryOnlines(ids: ids);
      }
    });

    // Bridge calls to DesktopTabPage.onAddSetting / DesktopSettingPage.switch2page
    // into the embedded UU settings view.
    _tabSub = widget.tabController.state.listen((state) {
      if (!mounted) return;
      final hasSetting = state.tabs.any((t) => t.key == kTabLabelSettingPage);
      if (hasSetting) {
        final settingTab = state.tabs
            .firstWhere((t) => t.key == kTabLabelSettingPage)
            .page;
        if (settingTab is DesktopSettingPage) {
          _settingsTab = settingTab.initialTabkey;
        }
        setState(() => _section = _UuNavSection.settings);
      }
    });
  }

  Future<void> _ensureComfortableWindowSize() async {
    try {
      await windowManager.setMinimumSize(const Size(920, 620));
      final size = await windowManager.getSize();
      if (size.width < 1000 || size.height < 660) {
        await windowManager.setSize(const Size(1080, 720));
        await windowManager.center();
      }
    } catch (_) {}
  }

  @override
  void onWindowClose() async {
    await windowManager.hide();
  }

  Future<void> _updateSvcStatus() async {
    try {
      _svcStopped.value =
          (await bind.mainGetOption(key: 'stop-service')) == 'Y';
      final raw = await bind.mainGetConnectStatus();
      final status = jsonDecode(raw) as Map<String, dynamic>;
      final statusNum = status['status_num'] as int? ?? 0;
      if (statusNum == 0) {
        stateGlobal.svcStatus.value = SvcStatus.connecting;
      } else if (statusNum == 1) {
        stateGlobal.svcStatus.value = SvcStatus.ready;
      } else {
        stateGlobal.svcStatus.value = SvcStatus.notReady;
      }
    } catch (_) {}
  }

  void _onPeersUpdated() {
    if (!mounted) return;
    if (_selectedPeerId == null && _recentModel.peers.isNotEmpty) {
      _selectedPeerId = _recentModel.peers.first.id;
    }
    setState(() {});
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    if (Get.isRegistered<RxBool>(tag: 'stop-service')) {
      Get.delete<RxBool>(tag: 'stop-service');
    }
    _statusTimer?.cancel();
    _onlineTimer?.cancel();
    _tabSub?.cancel();
    _recentModel.removeListener(_onPeersUpdated);
    _favModel.removeListener(_onPeersUpdated);
    _lanModel.removeListener(_onPeersUpdated);
    _abModel.removeListener(_onPeersUpdated);
    super.dispose();
  }

  List<Peer> get _allKnownPeers {
    final map = <String, Peer>{};
    for (final p in _recentModel.peers) {
      map[p.id] = p;
    }
    for (final p in _favModel.peers) {
      map.putIfAbsent(p.id, () => p);
    }
    for (final p in _lanModel.peers) {
      map.putIfAbsent(p.id, () => p);
    }
    for (final p in _abModel.peers) {
      map.putIfAbsent(p.id, () => p);
    }
    return map.values.toList();
  }

  Peer? get _selectedPeer {
    final all = _allKnownPeers;
    if (all.isEmpty) return null;
    if (_selectedPeerId != null) {
      for (final p in all) {
        if (p.id == _selectedPeerId) return p;
      }
    }
    return all.first;
  }

  Future<void> _toggleFullscreen() async {
    final next = !(await windowManager.isFullScreen());
    await windowManager.setFullScreen(next);
    if (mounted) setState(() => _isFullscreen = next);
  }

  void _openCommandPalette() {
    showUuCommandPalette(
      context,
      peers: _allKnownPeers,
      onSelectPeer: _openPeerDetail,
    );
  }

  void _openPeerDetail(Peer peer) {
    setState(() {
      _selectedPeerId = peer.id;
      _section = _UuNavSection.device;
    });
  }

  void _toggleTheme() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    MyTheme.changeDarkMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    final t = UuTokens.of(context);
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        SingleActivator(
          LogicalKeyboardKey.keyK,
          control: !isMacOS,
          meta: isMacOS,
        ): const _OpenCommandPaletteIntent(),
        const SingleActivator(LogicalKeyboardKey.f11):
            const _ToggleFullscreenIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _OpenCommandPaletteIntent: CallbackAction<_OpenCommandPaletteIntent>(
            onInvoke: (_) {
              _openCommandPalette();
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
                _buildTitleBar(t),
                Expanded(
                  child: Row(
                    children: [
                      _buildSidebar(t),
                      Expanded(child: _buildStage(t)),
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

  Widget _buildTitleBar(UuTokens t) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      color: t.titlebar,
      padding: EdgeInsets.only(left: isMacOS ? 76 : 16, right: 10),
      child: Row(
        children: [
          Expanded(
            child: DragToMoveArea(
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [t.primary, const Color(0xFF38BDF8)],
                      ),
                    ),
                    child: const Icon(Icons.bolt_rounded,
                        size: 15, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    appName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: 400, minWidth: 220),
                    child: Material(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        hoverColor: t.surfaceHover,
                        onTap: _openCommandPalette,
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: t.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded,
                                  size: 15, color: t.textMuted),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  translate('Enter Remote ID'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: t.textMuted,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: t.surfaceSub,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: t.border),
                                ),
                                child: Text(
                                  isMacOS ? '⌘K' : 'Ctrl K',
                                  style: TextStyle(
                                      fontSize: 10.5, color: t.textMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          _titleIconBtn(
            t,
            icon: _isFullscreen
                ? Icons.fullscreen_exit_rounded
                : Icons.fullscreen_rounded,
            tooltip: _isFullscreen
                ? translate('Exit Fullscreen')
                : '${translate('Fullscreen')} (F11)',
            onTap: _toggleFullscreen,
          ),
          _titleIconBtn(
            t,
            icon: isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: translate('Theme'),
            onTap: _toggleTheme,
          ),
          if (!bind.isDisableSettings())
            _titleIconBtn(
              t,
              icon: Icons.settings_outlined,
              tooltip: translate('Settings'),
              onTap: () => setState(() => _section = _UuNavSection.settings),
            ),
          if (!isMacOS) ...[
            Container(
              width: 1,
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: t.border,
            ),
            _winCtrlBtn(
              t,
              icon: Icons.remove_rounded,
              onTap: () => windowManager.minimize(),
            ),
            _winCtrlBtn(
              t,
              icon: Icons.crop_square_rounded,
              size: 14,
              onTap: () async {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              },
            ),
            _winCtrlBtn(
              t,
              icon: Icons.close_rounded,
              isClose: true,
              onTap: () async {
                if (await windowManager.isPreventClose()) {
                  await windowManager.hide();
                } else {
                  await windowManager.close();
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebar(UuTokens t) {
    final peers = _recentModel.peers.take(8).toList();
    return Container(
      width: 236,
      color: t.sidebar,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              children: [
                _groupHeader(
                  t,
                  icon: Icons.devices_rounded,
                  title: '我的设备',
                  expanded: _devicesExpanded,
                  onTap: () =>
                      setState(() => _devicesExpanded = !_devicesExpanded),
                ),
                if (_devicesExpanded) ...[
                  if (peers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: Text(
                        translate('Enter Remote ID'),
                        style: TextStyle(fontSize: 12, color: t.textMuted),
                      ),
                    ),
                  for (final peer in peers)
                    _navItem(
                      t,
                      icon: _platformIcon(peer.platform),
                      label: peer.alias.isNotEmpty
                          ? peer.alias
                          : (peer.hostname.isNotEmpty
                              ? peer.hostname
                              : peer.id),
                      selected: _section == _UuNavSection.device &&
                          _selectedPeer?.id == peer.id,
                      onlineDot: peer.online,
                      onTap: () => _openPeerDetail(peer),
                    ),
                ],
                const SizedBox(height: 10),
                _groupHeader(
                  t,
                  icon: Icons.folder_special_outlined,
                  title: '设备分类',
                  expanded: _manageExpanded,
                  onTap: () =>
                      setState(() => _manageExpanded = !_manageExpanded),
                ),
                if (_manageExpanded) ...[
                  _navItem(
                    t,
                    icon: Icons.grid_view_rounded,
                    iconColor: t.primary,
                    label: '全部',
                    selected: _section == _UuNavSection.allDevices,
                    onTap: () {
                      bind.mainLoadRecentPeers();
                      setState(() => _section = _UuNavSection.allDevices);
                    },
                  ),
                  _navItem(
                    t,
                    icon: Icons.bookmark_rounded,
                    iconColor: t.primary,
                    label: translate('Favorites'),
                    selected: _section == _UuNavSection.favorites,
                    onTap: () {
                      bind.mainLoadFavPeers();
                      setState(() => _section = _UuNavSection.favorites);
                    },
                  ),
                  if (gFFI.peerTabModel.isEnabled[2])
                    _navItem(
                      t,
                      icon: Icons.radar_rounded,
                      label: translate('Discovered'),
                      selected: _section == _UuNavSection.lan,
                      onTap: () {
                        bind.mainLoadLanPeers();
                        setState(() => _section = _UuNavSection.lan);
                      },
                    ),
                  if (gFFI.peerTabModel.isEnabled[3])
                    _navItem(
                      t,
                      icon: Icons.contacts_outlined,
                      label: translate('Address book'),
                      selected: _section == _UuNavSection.addressBook,
                      onTap: () {
                        gFFI.abModel.pullAb(force: null, quiet: true);
                        setState(() => _section = _UuNavSection.addressBook);
                      },
                    ),
                ],
              ],
            ),
          ),

          if (!bind.isOutgoingOnly()) _buildMyDeskCard(t),

          if (!bind.isDisableSettings())
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: t.divider)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: _navItem(
                t,
                icon: Icons.settings_outlined,
                label: translate('Settings'),
                selected: _section == _UuNavSection.settings,
                onTap: () => setState(() => _section = _UuNavSection.settings),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMyDeskCard(UuTokens t) {
    return ChangeNotifierProvider<ServerModel>.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(
        builder: (context, model, _) {
          final showOneTime = model.approveMode != 'click' &&
              model.verificationMethod != kUsePermanentPassword;
          final rawPwd = model.serverPasswd.text;
          final displayPwd = !showOneTime
              ? translate('Permanent password')
              : (_pwdVisible ? rawPwd : '••••••••');

          return Container(
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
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
                    Text(
                      translate('ID'),
                      style: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                    const Spacer(),
                    Obx(() {
                      final status = stateGlobal.svcStatus.value;
                      final ready = status == SvcStatus.ready;
                      final connecting = status == SvcStatus.connecting;
                      final dotColor = ready
                          ? t.success
                          : (connecting ? t.warning : t.danger);
                      final label = ready
                          ? '就绪'
                          : (connecting ? '连接中' : '离线');
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: dotColor,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        model.serverId.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: t.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    _miniIconBtn(
                      t,
                      icon: Icons.copy_rounded,
                      tooltip: translate('Copy'),
                      onTap: () {
                        Clipboard.setData(
                            ClipboardData(text: model.serverId.text));
                        showToast(translate('Copied'));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: t.borderLight)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.key_outlined, size: 13, color: t.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (showOneTime && rawPwd.isNotEmpty) {
                              Clipboard.setData(ClipboardData(text: rawPwd));
                              showToast(translate('Copied'));
                            }
                          },
                          child: Text(
                            displayPwd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: t.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (showOneTime) ...[
                        _miniIconBtn(
                          t,
                          icon: _pwdVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          tooltip: translate('One-time Password'),
                          onTap: () =>
                              setState(() => _pwdVisible = !_pwdVisible),
                        ),
                        _miniIconBtn(
                          t,
                          icon: Icons.refresh_rounded,
                          tooltip: translate('Refresh Password'),
                          onTap: () => bind.mainUpdateTemporaryPassword(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStage(UuTokens t) {
    Widget content;
    switch (_section) {
      case _UuNavSection.device:
        content = UuDeviceWorkbench(
          peer: _selectedPeer,
          onOpenCommandPalette: _openCommandPalette,
        );
        break;
      case _UuNavSection.allDevices:
        content = UuPeersGrid(
          title: translate('Recent sessions'),
          titleIcon: Icons.grid_view_rounded,
          peers: _recentModel.peers,
          onSelectPeer: _openPeerDetail,
          onRefresh: () => bind.mainLoadRecentPeers(),
        );
        break;
      case _UuNavSection.favorites:
        content = UuPeersGrid(
          title: translate('Favorites'),
          titleIcon: Icons.bookmark_rounded,
          peers: _favModel.peers,
          onSelectPeer: _openPeerDetail,
          onRefresh: () => bind.mainLoadFavPeers(),
        );
        break;
      case _UuNavSection.lan:
        content = UuPeersGrid(
          title: translate('Discovered'),
          titleIcon: Icons.radar_rounded,
          peers: _lanModel.peers,
          onSelectPeer: _openPeerDetail,
          onRefresh: () => bind.mainLoadLanPeers(),
        );
        break;
      case _UuNavSection.addressBook:
        content = UuPeersGrid(
          title: translate('Address book'),
          titleIcon: Icons.contacts_outlined,
          peers: _abModel.peers,
          onSelectPeer: _openPeerDetail,
          onRefresh: () => gFFI.abModel
              .pullAb(force: ForcePullAb.listAndCurrent, quiet: false),
        );
        break;
      case _UuNavSection.settings:
        content = DesktopSettingPage(
          key: ValueKey('uu_settings_${_settingsTab.name}'),
          initialTabkey: _settingsTab,
        );
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(12)),
        border: Border(
          top: BorderSide(color: t.borderLight),
          left: BorderSide(color: t.borderLight),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _groupHeader(
    UuTokens t, {
    required IconData icon,
    required String title,
    required bool expanded,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 14, color: t.textMuted),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: t.textMuted,
              ),
            ),
            const Spacer(),
            Icon(
              expanded
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.keyboard_arrow_right_rounded,
              size: 16,
              color: t.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    UuTokens t, {
    required IconData icon,
    Color? iconColor,
    required String label,
    required bool selected,
    bool? onlineDot,
    required VoidCallback onTap,
  }) {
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
                          right: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: iconColor ??
                            (selected ? t.primary : t.textMuted),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected ? t.text : t.textSecondary,
                          ),
                        ),
                      ),
                      if (onlineDot != null)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onlineDot ? t.success : t.textDisabled,
                          ),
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

  Widget _titleIconBtn(
    UuTokens t, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        hoverColor: t.sidebarHover,
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 16, color: t.textSecondary),
        ),
      ),
    );
  }

  Widget _winCtrlBtn(
    UuTokens t, {
    required IconData icon,
    double size = 15,
    bool isClose = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      hoverColor: isClose ? t.danger : t.sidebarHover,
      onTap: onTap,
      child: SizedBox(
        width: 32,
        height: 28,
        child: Icon(icon, size: size, color: t.textSecondary),
      ),
    );
  }

  Widget _miniIconBtn(
    UuTokens t, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        hoverColor: t.surfaceHover,
        onTap: onTap,
        child: SizedBox(
          width: 24,
          height: 24,
          child: Icon(icon, size: 14, color: t.textMuted),
        ),
      ),
    );
  }

  IconData _platformIcon(String platform) {
    final p = platform.toLowerCase();
    if (p.contains('win')) return Icons.window_rounded;
    if (p.contains('mac')) return Icons.laptop_mac_rounded;
    if (p.contains('linux')) return Icons.terminal_rounded;
    if (p.contains('android') || p.contains('ios')) {
      return Icons.smartphone_rounded;
    }
    return Icons.computer_rounded;
  }
}
