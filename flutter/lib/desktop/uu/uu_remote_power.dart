import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' hide Dialog;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/terminal_model.dart';

import 'uu_tokens.dart';

enum UuPowerAction { shutdown, reboot }

/// Prompts for confirmation, then opens a headless RustDesk terminal session
/// in the background (reusing saved credentials), dispatches the OS power
/// command, and tears the session down cleanly.
/// Works with stock RustDesk controlled hosts — no server-side change needed.
Future<void> confirmAndRunRemotePowerAction(
  BuildContext context, {
  required Peer peer,
  required UuPowerAction action,
  required bool forceRelay,
}) async {
  final t = UuTokens.of(context);
  final isShutdown = action == UuPowerAction.shutdown;
  final title = isShutdown ? '确认远程关机' : '确认远程重启';
  final verb = isShutdown ? '关机' : '重启';
  final displayName = peer.alias.isNotEmpty
      ? peer.alias
      : (peer.hostname.isNotEmpty ? peer.hostname : peer.id);

  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.42),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isShutdown ? t.dangerBg : t.warningBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      isShutdown
                          ? Icons.power_settings_new_rounded
                          : Icons.restart_alt_rounded,
                      size: 18,
                      color: isShutdown ? t.danger : t.warning,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '将向「$displayName」(${peer.id}) 静默发送$verb指令。需该设备在线且已记住密码，未保存的工作将会丢失。',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: t.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text('取消', style: TextStyle(color: t.textSecondary)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isShutdown ? t.danger : t.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('立即$verb'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  if (confirmed != true) return;

  showToast('正在向 $displayName 发送$verb指令...');
  final ok = await _sendSilentPowerCommand(
    peer: peer,
    action: action,
    forceRelay: forceRelay,
  );
  if (ok) {
    showToast('已向 $displayName 发送$verb指令');
  } else {
    showToast('静默$verb超时，请确认设备在线且已记住密码');
  }
}

Future<bool> _sendSilentPowerCommand({
  required Peer peer,
  required UuPowerAction action,
  required bool forceRelay,
}) async {
  const int termId = 99;
  final ffi = FFI(null);
  final model = TerminalModel(ffi, termId);
  ffi.registerTerminalModel(termId, model);

  try {
    ffi.start(
      peer.id,
      password: peer.password.isNotEmpty ? peer.password : null,
      forceRelay: forceRelay || peer.forceAlwaysRelay,
      isTerminal: true,
    );

    final deadline = DateTime.now().add(const Duration(seconds: 12));
    while (!model.terminalOpened && DateTime.now().isBefore(deadline)) {
      if (ffi.closed) return false;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (!model.terminalOpened) return false;

    // Brief wait for remote shell prompt readiness.
    await Future.delayed(const Duration(milliseconds: 450));

    final isWin = peer.platform.toLowerCase().contains('win') ||
        peer.platform.isEmpty;
    final String cmd;
    if (isWin) {
      cmd = action == UuPowerAction.shutdown
          ? 'shutdown /s /t 0'
          : 'shutdown /r /t 0';
    } else {
      cmd = action == UuPowerAction.shutdown
          ? 'systemctl poweroff || sudo -n shutdown -h now'
          : 'systemctl reboot || sudo -n shutdown -r now';
    }

    await bind.sessionSendTerminalInput(
      sessionId: ffi.sessionId,
      terminalId: termId,
      data: '$cmd\r',
    );
    await Future.delayed(const Duration(milliseconds: 1200));
    return true;
  } catch (e) {
    debugPrint('[UuRemotePower] failed: $e');
    return false;
  } finally {
    try {
      ffi.unregisterTerminalModel(termId);
    } catch (_) {}
    model.dispose();
    try {
      await ffi.close();
    } catch (_) {}
  }
}
