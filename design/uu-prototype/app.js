// RustDesk 现代桌面原型 v3 交互脚本（纯前端原型，不含业务逻辑）

const DEVICES = {
  'wins-nn': {
    name: 'WINS-NN',
    id: '123 587 5922',
    os: 'Windows 11 Workstation',
    env: 'DEV',
    online: true,
    wallpaper: 'win11',
    chip: 'P2P 直连 · 12ms · 2560×1440',
    cta: '立即远程控制 · P2P 直连',
  },
  macbook: {
    name: 'MacBook Pro',
    id: '889 412 031',
    os: 'macOS Sequoia 15.2',
    env: 'DEV',
    online: true,
    wallpaper: 'macos',
    chip: 'P2P 直连 · 18ms · 3024×1964',
    cta: '立即远程控制 · P2P 直连',
  },
  ubuntu: {
    name: 'ubuntu-prod',
    id: '504 221 910',
    os: 'Ubuntu 24.04 LTS',
    env: 'PROD',
    online: true,
    wallpaper: 'linux',
    chip: '生产主机 · 推荐原生终端接入 · 14ms',
    cta: '进入生产桌面（谨慎操作）',
  },
  oswin: {
    name: 'OSWIN',
    id: '375 889 104',
    os: 'Windows 11 Pro',
    env: 'HOME',
    online: false,
    wallpaper: 'win11',
    chip: '上次在线 2 小时前 · 1920×1080',
    cta: '设备离线 · 发送局域网唤醒 (WOL)',
  },
};

// ===== 1. 窗口级切换 =====
const showWindow = (name) => {
  document.querySelectorAll('.win-wrap').forEach((w) => {
    w.classList.toggle('show', w.id === `win-${name}`);
  });
  document.querySelectorAll('.proto-bar [data-win]').forEach((b) => {
    b.classList.toggle('on', b.dataset.win === name);
  });
  closeCmd();
  if (name === 'terminal') {
    setTimeout(() => document.getElementById('term-input')?.focus(), 50);
  }
};

// ===== 2. Command Palette (Ctrl+K) =====
const cmdBackdrop = document.getElementById('cmd-backdrop');
const cmdInput = document.getElementById('cmd-input');
const openCmd = () => {
  showWindow('main');
  cmdBackdrop.classList.add('show');
  setTimeout(() => cmdInput?.focus(), 30);
};
const closeCmd = () => cmdBackdrop?.classList.remove('show');

document.getElementById('open-cmd')?.addEventListener('click', openCmd);
document.getElementById('open-cmd-2')?.addEventListener('click', openCmd);
cmdBackdrop?.addEventListener('click', (e) => {
  if (e.target === cmdBackdrop) closeCmd();
});
cmdInput?.addEventListener('input', () => {
  const v = cmdInput.value.trim();
  document.getElementById('cmd-preview-id').textContent = v || '123 587 5922';
});
document.addEventListener('keydown', (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
    e.preventDefault();
    cmdBackdrop.classList.contains('show') ? closeCmd() : openCmd();
  } else if (e.key === 'Escape') {
    closeCmd();
  }
});

// ===== 3. 全局事件委托 =====
document.addEventListener('click', (e) => {
  const sw = e.target.closest('[data-toggle-switch]');
  if (sw) {
    sw.classList.toggle('off');
    return;
  }

  const winTrigger = e.target.closest('[data-win]');
  if (winTrigger) {
    e.stopPropagation();
    showWindow(winTrigger.dataset.win);
    return;
  }

  const groupHeader = e.target.closest('[data-toggle-group]');
  if (groupHeader) {
    groupHeader.parentElement.classList.toggle('collapsed');
    return;
  }

  const devTrigger = e.target.closest('[data-device]');
  if (devTrigger) {
    selectDevice(devTrigger.dataset.device);
    closeCmd();
    return;
  }

  const pageTrigger = e.target.closest('[data-page]');
  if (pageTrigger) {
    showPage(pageTrigger.dataset.page);
    return;
  }

  const popTrigger = e.target.closest('[data-pop]');
  if (popTrigger) {
    const id = popTrigger.dataset.pop;
    document.querySelectorAll('.dock-popover').forEach((p) => {
      p.classList.toggle('show', p.id === id && !p.classList.contains('show'));
    });
    return;
  }

  if (!e.target.closest('.float-dock-wrap')) {
    document.querySelectorAll('.dock-popover').forEach((p) => p.classList.remove('show'));
  }
});

// ===== 4. 主窗口页面 & 设备切换 =====
const showPage = (pageId) => {
  document.querySelectorAll('#win-main .page').forEach((p) => {
    p.classList.toggle('show', p.id === `page-${pageId}`);
  });
  document.querySelectorAll('#win-main .nav-item').forEach((item) => {
    item.classList.toggle('on', item.dataset.page === pageId);
  });
};

const selectDevice = (key) => {
  const d = DEVICES[key];
  if (!d) return;
  showPage('device');
  document.querySelectorAll('#win-main .nav-item').forEach((item) => {
    item.classList.toggle('on', item.dataset.device === key);
  });

  const badge = document.getElementById('dev-badge');
  badge.textContent = d.online ? '在线' : '离线';
  badge.className = `status-badge ${d.online ? 'online' : 'offline'}`;
  document.getElementById('dev-name').textContent = d.name;

  const envEl = document.getElementById('dev-env');
  envEl.textContent = d.env;
  envEl.className = `env-badge ${d.env === 'PROD' ? 'prod' : 'dev'}`;

  document.getElementById('dev-meta').textContent = `${d.id} · ${d.os}`;
  const preview = document.getElementById('hero-preview');
  preview.classList.toggle('is-offline', !d.online);
  document.getElementById('hero-wallpaper').className = `wallpaper ${d.wallpaper}`;
  document.getElementById('hero-chip').textContent = d.chip;
  const cta = document.getElementById('hero-cta');
  cta.classList.toggle('offline-btn', !d.online);
  document.getElementById('hero-cta-text').textContent = d.cta;
};

// ===== 5. 深浅主题 & 本机微型名片交互 =====
document.getElementById('theme-toggle').addEventListener('click', () => {
  document.documentElement.classList.toggle('dark');
});

let pwdVisible = false;
let currentPwd = 'a8Kd92xQ';
const pwdEl = document.getElementById('temp-pwd');
document.getElementById('toggle-pwd')?.addEventListener('click', () => {
  pwdVisible = !pwdVisible;
  pwdEl.textContent = pwdVisible ? currentPwd : '••••••••';
});
document.getElementById('refresh-pwd')?.addEventListener('click', () => {
  currentPwd = Math.random().toString(36).slice(2, 10);
  pwdVisible = true;
  pwdEl.textContent = currentPwd;
});

// ===== 6. 远程控制界面：防误触微条 + 吸附位置 + HUD =====
const dockWrap = document.getElementById('dock-wrap');
const dockPositions = ['', 'pos-right', 'pos-left'];
const dockPosLabels = ['居中', '右侧', '左侧'];
let posIdx = 0;

document.getElementById('dock-pos-btn')?.addEventListener('click', (e) => {
  dockWrap.classList.remove('pos-left', 'pos-right');
  posIdx = (posIdx + 1) % dockPositions.length;
  if (dockPositions[posIdx]) dockWrap.classList.add(dockPositions[posIdx]);
  e.currentTarget.textContent = `工具栏位置: ${dockPosLabels[posIdx]}`;
});

const toggleStealth = () => {
  dockWrap.classList.toggle('stealth');
  document.querySelectorAll('.dock-popover').forEach((p) => p.classList.remove('show'));
};
document.getElementById('dock-stealth-btn')?.addEventListener('click', toggleStealth);
document.getElementById('collapse-to-edge')?.addEventListener('click', toggleStealth);
document.getElementById('edge-handle')?.addEventListener('click', toggleStealth);
document.getElementById('toggle-hud')?.addEventListener('click', () => {
  document.getElementById('perf-hud').classList.toggle('hidden');
});

document.querySelectorAll('.pop-grid').forEach((grid) => {
  grid.addEventListener('click', (e) => {
    const chip = e.target.closest('.pop-chip');
    if (!chip) return;
    grid.querySelectorAll('.pop-chip').forEach((c) => c.classList.remove('on'));
    chip.classList.add('on');
  });
});

// ===== 7. 终端界面：多标签 + 分屏 + 双主题 + 运维抽屉 =====
const TERM_SESSIONS = {
  ps: {
    host: '123 587 5922 · Windows 11 · UTF-8',
    prompt: 'PS C:\\Users\\Admin>',
    banner: `<span class="t-dim">RustDesk Native Terminal (Encrypted P2P · 14ms)</span>\n<span class="t-ok">Connected to WINS-NN [PowerShell 7.4]</span>\n<span class="t-dim">输入 help / ls / status / clear，或点击右上角体验「分屏 / 浅色终端」。</span>\n`,
  },
  bash: {
    host: '504 221 910 · Ubuntu 24.04 LTS · PROD 环境警示',
    prompt: 'root@ubuntu-prod:~#',
    banner: `<span class="t-warn">⚠ PROD PRODUCTION HOST — 操作前请确认命令影响范围</span>\n<span class="t-ok">Connected to ubuntu-prod [GNU bash 5.2 · 19ms]</span>\n`,
  },
};

let currentTerm = 'ps';
const termOut = document.getElementById('term-output');
const termInput = document.getElementById('term-input');
const termPrompt = document.getElementById('term-prompt');
const termHostInfo = document.getElementById('term-host-info');

const renderTermSession = (key) => {
  currentTerm = key;
  const s = TERM_SESSIONS[key];
  termPrompt.textContent = s.prompt;
  termHostInfo.textContent = s.host;
  termOut.innerHTML = s.banner;
  document.querySelectorAll('.term-tab').forEach((t) => {
    t.classList.toggle('on', t.dataset.ttab === key);
  });
};

const runTermCmd = (raw) => {
  const cmd = raw.trim();
  if (!cmd) return;
  const p = TERM_SESSIONS[currentTerm].prompt;
  if (cmd === 'clear' || cmd === 'cls') {
    termOut.innerHTML = '';
    return;
  }
  let res = '';
  if (cmd === 'help') {
    res = `<span class="t-path">可用命令:</span> help, ls, status, git status, services, clear`;
  } else if (cmd.startsWith('ls')) {
    res = `drwxr-xr-x  Desktop\ndrwxr-xr-x  projects\n-rw-r--r--  <span class="t-ok">deploy.ps1</span>   3.6 KB`;
  } else if (cmd === 'status') {
    res = `<span class="t-ok">● Online</span>  Host: ${currentTerm === 'ps' ? 'WINS-NN' : 'ubuntu-prod (PROD)'}\nCPU: 18%   RAM: 13.4 / 32.0 GB (42%)   Net: P2P Direct 14ms`;
  } else if (cmd === 'git status') {
    res = `## master\n<span class="t-ok">M</span>  design/uu-prototype/index.html`;
  } else if (cmd === 'services') {
    res = `SERVICE_NAME: rustdesk  STATE: <span class="t-ok">RUNNING</span> (PID 4820)`;
  } else {
    res = `<span class="t-warn">模拟执行:</span> ${cmd}`;
  }
  termOut.innerHTML += `\n<span class="t-prompt">${p}</span> ${cmd}\n${res}\n`;
  const main = document.getElementById('term-main');
  main.scrollTop = main.scrollHeight;
};

termInput?.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') {
    runTermCmd(termInput.value);
    termInput.value = '';
  }
});
document.querySelectorAll('.term-tab').forEach((t) => {
  t.addEventListener('click', () => renderTermSession(t.dataset.ttab));
});
document.querySelectorAll('.snippet-btn').forEach((btn) => {
  btn.addEventListener('click', () => runTermCmd(btn.dataset.cmd));
});
document.getElementById('term-clear')?.addEventListener('click', () => { termOut.innerHTML = ''; });
document.getElementById('toggle-term-side')?.addEventListener('click', (e) => {
  e.currentTarget.classList.toggle('on');
  document.getElementById('term-side').classList.toggle('hidden');
});
document.getElementById('term-split-btn')?.addEventListener('click', (e) => {
  e.currentTarget.classList.toggle('on');
  document.getElementById('term-panes').classList.toggle('split');
});
document.getElementById('term-theme-btn')?.addEventListener('click', (e) => {
  const win = document.getElementById('term-window');
  const isLight = win.classList.toggle('term-light');
  e.currentTarget.textContent = isLight ? '深色终端' : '浅色终端';
});
document.querySelectorAll('.side-tabs button').forEach((btn) => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.side-tabs button').forEach((b) => b.classList.remove('on'));
    btn.classList.add('on');
    document.querySelectorAll('.side-panel').forEach((p) => {
      p.classList.toggle('show', p.id === `side-${btn.dataset.side}`);
    });
  });
});

// 初始化
selectDevice('wins-nn');
renderTermSession('ps');
