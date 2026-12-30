const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('auraAPI', {
  loadStations: () => ipcRenderer.invoke('stations:load'),
  storeGet: (key) => ipcRenderer.invoke('store:get', key),
  storeSet: (key, value) => ipcRenderer.invoke('store:set', key, value),
  pickLocalFiles: () => ipcRenderer.invoke('local:pickFiles'),
  pickLocalFolder: () => ipcRenderer.invoke('local:pickFolder'),
  ingestLocalPaths: (paths) => ipcRenderer.invoke('local:ingestPaths', paths),
  localFileExists: (filePath) => ipcRenderer.invoke('local:exists', filePath),
  localMediaUrl: (filePath) => `auramedia://local/?path=${encodeURIComponent(filePath)}`,
  startScan: (stations) => ipcRenderer.invoke('scanner:start', stations),
  stopScan: () => ipcRenderer.invoke('scanner:stop'),
  onScanProgress: (cb) => {
    const handler = (_event, data) => cb(data);
    ipcRenderer.on('scanner:progress', handler);
    return () => ipcRenderer.removeListener('scanner:progress', handler);
  },
  onMediaAction: (cb) => {
    const handler = (_event, action) => cb(action);
    ipcRenderer.on('media:action', handler);
    return () => ipcRenderer.removeListener('media:action', handler);
  },
  setTrayTooltip: (text) => ipcRenderer.invoke('tray:setTitle', text),
  getVersion: () => ipcRenderer.invoke('app:getVersion')
});
