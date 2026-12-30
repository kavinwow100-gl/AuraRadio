const { app, BrowserWindow, ipcMain, dialog, Tray, Menu, globalShortcut, session, protocol, nativeImage } = require('electron');
const path = require('path');
const fs = require('fs');
const http = require('http');
const https = require('https');
const { URL } = require('url');

// Register custom scheme for local media playback with WebAudio EQ support
protocol.registerSchemesAsPrivileged([
  {
    scheme: 'auramedia',
    privileges: {
      standard: true,
      secure: true,
      supportFetchAPI: true,
      stream: true,
      corsEnabled: true
    }
  }
]);

const SUPPORTED_AUDIO_EXTS = new Set([
  'mp3', 'flac', 'wav', 'm4a', 'm4b', 'm4r', 'alac', 'aac',
  'ogg', 'oga', 'opus', 'webm', 'mka', 'mkv', 'mp4', '3gp',
  'amr', 'aiff', 'aif', 'aifc', 'caf', 'ac3', 'eac3', 'adts',
  'wma', 'ape', 'wv', 'mid', 'midi'
]);

const MIME_MAP = {
  mp3: 'audio/mpeg',
  flac: 'audio/flac',
  wav: 'audio/wav',
  m4a: 'audio/mp4',
  m4b: 'audio/mp4',
  m4r: 'audio/mp4',
  alac: 'audio/mp4',
  aac: 'audio/aac',
  ogg: 'audio/ogg',
  oga: 'audio/ogg',
  opus: 'audio/opus',
  webm: 'audio/webm',
  mka: 'audio/x-matroska',
  mkv: 'video/x-matroska',
  mp4: 'audio/mp4',
  '3gp': 'audio/3gpp',
  amr: 'audio/amr',
  aiff: 'audio/aiff',
  aif: 'audio/aiff',
  aifc: 'audio/aiff',
  caf: 'audio/x-caf',
  ac3: 'audio/ac3',
  eac3: 'audio/eac3',
  wma: 'audio/x-ms-wma',
  ape: 'audio/ape',
  wv: 'audio/wavpack'
};

let mainWindow = null;
let tray = null;
let isQuitting = false;
let scanAbortController = null;

function getStorePath() {
  return path.join(app.getPath('userData'), 'config.json');
}

function readStore() {
  try {
    const p = getStorePath();
    if (fs.existsSync(p)) {
      return JSON.parse(fs.readFileSync(p, 'utf8'));
    }
  } catch (_) {}
  return {};
}

function writeStore(data) {
  try {
    const p = getStorePath();
    fs.mkdirSync(path.dirname(p), { recursive: true });
    fs.writeFileSync(p, JSON.stringify(data, null, 2), 'utf8');
    return true;
  } catch (_) {
    return false;
  }
}

function createWindow() {
  const iconPath = path.join(__dirname, 'assets', 'icon.ico');
  mainWindow = new BrowserWindow({
    width: 1180,
    height: 780,
    minWidth: 880,
    minHeight: 620,
    title: '风听电台',
    icon: fs.existsSync(iconPath) ? iconPath : undefined,
    backgroundColor: '#0d1b2a',
    autoHideMenuBar: true,
    show: false,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      webSecurity: true,
      allowRunningInsecureContent: true,
      backgroundThrottling: false
    }
  });

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
  });

  mainWindow.on('close', (event) => {
    if (!isQuitting) {
      event.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.loadFile(path.join(__dirname, 'renderer', 'index.html'));
}

function createTray() {
  const iconPng = path.join(__dirname, 'assets', 'icon.png');
  const iconIco = path.join(__dirname, 'assets', 'icon.ico');
  const trayIconPath = fs.existsSync(iconIco) ? iconIco : iconPng;
  let image = nativeImage.createFromPath(trayIconPath);
  if (!image.isEmpty()) {
    image = image.resize({ width: 16, height: 16 });
  }
  tray = new Tray(image);
  tray.setToolTip('风听电台 AuraRadio');

  const contextMenu = Menu.buildFromTemplate([
    {
      label: '显示主窗口',
      click: () => {
        if (mainWindow) {
          mainWindow.show();
          mainWindow.focus();
        }
      }
    },
    {
      label: '播放 / 暂停',
      click: () => sendMediaAction('toggle')
    },
    {
      label: '随机下一台',
      click: () => sendMediaAction('randomNext')
    },
    { type: 'separator' },
    {
      label: '退出风听电台',
      click: () => {
        isQuitting = true;
        app.quit();
      }
    }
  ]);
  tray.setContextMenu(contextMenu);

  tray.on('double-click', () => {
    if (mainWindow) {
      mainWindow.show();
      mainWindow.focus();
    }
  });
}

function sendMediaAction(action) {
  if (mainWindow && !mainWindow.isDestroyed()) {
    mainWindow.webContents.send('media:action', action);
  }
}

function registerNetworkInterceptors() {
  const ses = session.defaultSession;

  // Strip strict CORS & mixed headers on third-party audio streams so HLS.js + WebAudio EQ work seamlessly
  ses.webRequest.onBeforeSendHeaders({ urls: ['http://*/*', 'https://*/*'] }, (details, callback) => {
    const headers = { ...details.requestHeaders };
    if (!headers['User-Agent'] || headers['User-Agent'].includes('Electron')) {
      headers['User-Agent'] = 'AuraRadio-Windows/1.0';
    }
    callback({ requestHeaders: headers });
  });

  ses.webRequest.onHeadersReceived({ urls: ['http://*/*', 'https://*/*'] }, (details, callback) => {
    const headers = { ...details.responseHeaders };
    // Delete any existing CORS headers with mixed casing
    for (const key of Object.keys(headers)) {
      if (key.toLowerCase().startsWith('access-control-')) {
        delete headers[key];
      }
    }
    headers['Access-Control-Allow-Origin'] = ['*'];
    headers['Access-Control-Allow-Methods'] = ['GET, HEAD, OPTIONS'];
    headers['Access-Control-Allow-Headers'] = ['*'];
    callback({ responseHeaders: headers });
  });
}

function registerLocalMediaProtocol() {
  protocol.handle('auramedia', (request) => {
    try {
      const parsed = new URL(request.url);
      const filePath = parsed.searchParams.get('path');
      if (!filePath || !fs.existsSync(filePath)) {
        return new Response('File not found', { status: 404 });
      }
      const stat = fs.statSync(filePath);
      const fileSize = stat.size;
      const ext = path.extname(filePath).slice(1).toLowerCase();
      const mime = MIME_MAP[ext] || 'application/octet-stream';
      const rangeHeader = request.headers.get('range');

      if (rangeHeader) {
        const match = /bytes=(\d*)-(\d*)/.exec(rangeHeader);
        if (match) {
          const start = match[1] ? parseInt(match[1], 10) : 0;
          const end = match[2] ? parseInt(match[2], 10) : fileSize - 1;
          const safeEnd = Math.min(end, fileSize - 1);
          const chunkSize = safeEnd - start + 1;
          const stream = fs.createReadStream(filePath, { start, end: safeEnd });
          return new Response(stream, {
            status: 206,
            headers: {
              'Content-Range': `bytes ${start}-${safeEnd}/${fileSize}`,
              'Accept-Ranges': 'bytes',
              'Content-Length': String(chunkSize),
              'Content-Type': mime,
              'Access-Control-Allow-Origin': '*'
            }
          });
        }
      }

      const stream = fs.createReadStream(filePath);
      return new Response(stream, {
        status: 200,
        headers: {
          'Content-Length': String(fileSize),
          'Accept-Ranges': 'bytes',
          'Content-Type': mime,
          'Access-Control-Allow-Origin': '*'
        }
      });
    } catch (err) {
      return new Response('Error reading file', { status: 500 });
    }
  });
}

function buildTrackRecord(filePath) {
  try {
    const stat = fs.statSync(filePath);
    if (!stat.isFile()) return null;
    const ext = path.extname(filePath).slice(1).toLowerCase();
    if (!SUPPORTED_AUDIO_EXTS.has(ext)) return null;
    const fileName = path.basename(filePath);
    const title = path.basename(filePath, path.extname(filePath));
    return {
      id: `${filePath}|${stat.size}`,
      path: filePath,
      fileName,
      title,
      artist: '本地离线音频',
      extension: ext,
      sizeBytes: stat.size,
      durationSec: 0,
      addedAt: Date.now()
    };
  } catch (_) {
    return null;
  }
}

function walkFolder(dir, out, depth = 0) {
  if (depth > 4 || out.length >= 1000) return;
  let entries = [];
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true });
  } catch (_) {
    return;
  }
  for (const entry of entries) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walkFolder(full, out, depth + 1);
    } else if (entry.isFile()) {
      const ext = path.extname(entry.name).slice(1).toLowerCase();
      if (SUPPORTED_AUDIO_EXTS.has(ext)) {
        out.push(full);
      }
    }
  }
}

function probeSingleUrl(targetUrl, isHls, timeoutMs = 4800) {
  return new Promise((resolve) => {
    let settled = false;
    const finish = (reason) => {
      if (!settled) {
        settled = true;
        resolve(reason);
      }
    };

    const doRequest = (urlStr, redirects) => {
      if (redirects > 5) return finish('重定向过多');
      let parsed;
      try {
        parsed = new URL(urlStr);
      } catch (_) {
        return finish('地址无效');
      }
      const mod = parsed.protocol === 'https:' ? https : http;
      const req = mod.request(
        {
          hostname: parsed.hostname,
          port: parsed.port || (parsed.protocol === 'https:' ? 443 : 80),
          path: parsed.pathname + parsed.search,
          method: 'GET',
          timeout: timeoutMs,
          rejectUnauthorized: false,
          headers: {
            'User-Agent': 'AuraRadio-Windows/1.0',
            'Accept': '*/*'
          }
        },
        (res) => {
          const code = res.statusCode || 0;
          if (code >= 300 && code < 400 && res.headers.location) {
            res.destroy();
            try {
              const nextUrl = new URL(res.headers.location, urlStr).toString();
              return doRequest(nextUrl, redirects + 1);
            } catch (_) {
              return finish('重定向无效');
            }
          }
          if (code < 200 || code >= 300) {
            res.destroy();
            return finish(`HTTP ${code}`);
          }
          const ct = String(res.headers['content-type'] || '').toLowerCase();
          if (ct.includes('text/html')) {
            res.destroy();
            return finish('返回网页而非音频');
          }
          if (isHls || urlStr.toLowerCase().includes('.m3u8')) {
            let head = '';
            res.on('data', (chunk) => {
              head += chunk.toString('utf8');
              if (head.length >= 256) {
                res.destroy();
                if (head.includes('#EXTM3U') || ct.includes('mpegurl') || ct.includes('audio')) {
                  finish(null);
                } else {
                  finish('无效HLS列表');
                }
              }
            });
            res.on('end', () => {
              if (head.includes('#EXTM3U') || ct.includes('mpegurl') || ct.includes('audio')) {
                finish(null);
              } else {
                finish('无效HLS列表');
              }
            });
            res.on('error', () => finish('读取流失败'));
          } else {
            res.destroy();
            finish(null);
          }
        }
      );

      req.on('timeout', () => {
        req.destroy();
        finish('连接超时');
      });
      req.on('error', (err) => {
        if (err && err.code === 'ENOTFOUND') return finish('域名无法解析');
        if (err && err.code === 'ECONNREFUSED') return finish('拒绝连接');
        finish('连接失败');
      });
      req.end();
    };

    doRequest(targetUrl, 0);
  });
}

// IPC Handlers
ipcMain.handle('stations:load', () => {
  const candidates = [
    path.join(__dirname, 'assets', 'stations.json'),
    path.join(__dirname, '..', 'stations.json')
  ];
  for (const p of candidates) {
    if (fs.existsSync(p)) {
      return JSON.parse(fs.readFileSync(p, 'utf8'));
    }
  }
  throw new Error('未找到 stations.json 文件');
});

ipcMain.handle('store:get', (_e, key) => {
  const data = readStore();
  return key ? data[key] : data;
});

ipcMain.handle('store:set', (_e, key, value) => {
  const data = readStore();
  data[key] = value;
  return writeStore(data);
});

ipcMain.handle('local:pickFiles', async () => {
  const res = await dialog.showOpenDialog(mainWindow, {
    title: '选择本地音频文件',
    properties: ['openFile', 'multiSelections'],
    filters: [
      {
        name: '音频文件',
        extensions: Array.from(SUPPORTED_AUDIO_EXTS)
      },
      { name: '所有文件', extensions: ['*'] }
    ]
  });
  if (res.canceled) return [];
  return res.filePaths.map(buildTrackRecord).filter(Boolean);
});

ipcMain.handle('local:pickFolder', async () => {
  const res = await dialog.showOpenDialog(mainWindow, {
    title: '选择包含音乐的文件夹',
    properties: ['openDirectory']
  });
  if (res.canceled || res.filePaths.length === 0) return [];
  const collected = [];
  walkFolder(res.filePaths[0], collected);
  return collected.map(buildTrackRecord).filter(Boolean);
});

ipcMain.handle('local:ingestPaths', (_e, pathsList) => {
  if (!Array.isArray(pathsList)) return [];
  const allPaths = [];
  for (const p of pathsList) {
    try {
      const stat = fs.statSync(p);
      if (stat.isDirectory()) walkFolder(p, allPaths);
      else allPaths.push(p);
    } catch (_) {}
  }
  return allPaths.map(buildTrackRecord).filter(Boolean);
});

ipcMain.handle('local:exists', (_e, filePath) => {
  try {
    return fs.existsSync(filePath);
  } catch (_) {
    return false;
  }
});

ipcMain.handle('scanner:start', async (event, stations) => {
  if (scanAbortController) {
    scanAbortController.cancelled = true;
  }
  const ctrl = { cancelled: false };
  scanAbortController = ctrl;

  const total = stations.length;
  let scanned = 0;
  let reachable = 0;
  let nextIdx = 0;
  const failures = [];
  const concurrency = 18;

  const worker = async () => {
    while (!ctrl.cancelled && nextIdx < total) {
      const idx = nextIdx++;
      const st = stations[idx];
      const reason = await probeSingleUrl(st.url, !!st.hls, 4500);
      if (ctrl.cancelled) break;
      scanned++;
      if (reason === null) {
        reachable++;
      } else {
        failures.push({ station: st, reason });
      }
      if (!event.sender.isDestroyed()) {
        event.sender.send('scanner:progress', {
          scanned,
          total,
          reachable,
          failedCount: failures.length,
          latestFailure: reason ? { station: st, reason } : null
        });
      }
    }
  };

  const workers = Array.from({ length: Math.min(concurrency, total) }, () => worker());
  await Promise.all(workers);

  if (scanAbortController === ctrl) {
    scanAbortController = null;
  }
  return { cancelled: ctrl.cancelled, scanned, total, reachable, failures };
});

ipcMain.handle('scanner:stop', () => {
  if (scanAbortController) {
    scanAbortController.cancelled = true;
  }
});

ipcMain.handle('app:getVersion', () => app.getVersion());

ipcMain.handle('tray:setTitle', (_e, text) => {
  if (tray) {
    tray.setToolTip(text || '风听电台 AuraRadio');
  }
});

const gotLock = app.requestSingleInstanceLock();
if (!gotLock) {
  app.quit();
} else {
  app.on('second-instance', () => {
    if (mainWindow) {
      if (mainWindow.isMinimized()) mainWindow.restore();
      mainWindow.show();
      mainWindow.focus();
    }
  });

  app.whenReady().then(() => {
    registerNetworkInterceptors();
    registerLocalMediaProtocol();
    createWindow();
    createTray();

    try {
      globalShortcut.register('MediaPlayPause', () => sendMediaAction('toggle'));
      globalShortcut.register('MediaNextTrack', () => sendMediaAction('randomNext'));
      globalShortcut.register('MediaPreviousTrack', () => sendMediaAction('prev'));
    } catch (_) {}
  });

  app.on('before-quit', () => {
    isQuitting = true;
    globalShortcut.unregisterAll();
  });

  app.on('window-all-closed', () => {
    if (process.platform !== 'darwin' && isQuitting) {
      app.quit();
    }
  });
}
