(function () {
  const COUNTRY_NAMES = {
    CN: '🇨🇳 中国大陆', HK: '🇭🇰 中国香港', TW: '🇹🇼 中国台湾', MO: '🇲🇴 中国澳门',
    US: '🇺🇸 美国', GB: '🇬🇧 英国', JP: '🇯🇵 日本', KR: '🇰🇷 韩国',
    FR: '🇫🇷 法国', DE: '🇩🇪 德国', CA: '🇨🇦 加拿大', AU: '🇦🇺 澳大利亚',
    SG: '🇸🇬 新加坡', MY: '🇲🇾 马来西亚', NL: '🇳🇱 荷兰', CH: '🇨🇭 瑞士',
    IT: '🇮🇹 意大利', ES: '🇪🇸 西班牙', RU: '🇷🇺 俄罗斯', IN: '🇮🇳 印度',
    BR: '🇧🇷 巴西', TR: '🇹🇷 土耳其', IR: '🇮🇷 伊朗', MX: '🇲🇽 墨西哥',
    PL: '🇵🇱 波兰', SE: '🇸🇪 瑞典', TH: '🇹🇭 泰国', ZA: '🇿🇦 南非',
    AT: '🇦🇹 奥地利', BE: '🇧🇪 比利时', IE: '🇮🇪 爱尔兰', NZ: '🇳🇿 新西兰',
    NO: '🇳🇴 挪威', DK: '🇩🇰 丹麦', FI: '🇫🇮 芬兰', PT: '🇵🇹 葡萄牙',
    GR: '🇬🇷 希腊', RO: '🇷🇴 罗马尼亚', UA: '🇺🇦 乌克兰', AR: '🇦🇷 阿根廷',
    CO: '🇨🇴 哥伦比亚', ID: '🇮🇩 印尼', PH: '🇵🇭 菲律宾', VN: '🇻🇳 越南',
    AE: '🇦🇪 阿联酋', INTL: '🌍 国际通用'
  };
  const ALL_KEY = '全部';
  const countryLabel = (cc) => COUNTRY_NAMES[(cc || 'CN').toUpperCase()] || `🌍 ${(cc || 'INTL').toUpperCase()}`;

  const audioEl = document.getElementById('audio-el');
  const fx = new window.AuraFX.SoundFX(audioEl);
  let hls = null;

  const state = {
    themeId: 'ghibli',
    tab: 'radio',
    categories: [],
    rawStations: [],
    stationMap: new Map(),
    categoryOrder: [],
    defaultCategoryOrder: [],
    selectedCategory: ALL_KEY,
    selectedCountry: null,
    search: '',
    localSearch: '',
    favoriteIds: new Set(),
    recentIds: [],
    removedIds: new Set(),
    localTracks: [],
    localPlayMode: 'sequence', // sequence | shuffle | repeatOne
    volume: 0.9,
    source: null, // { type: 'radio', station } | { type: 'local', track }
    activeQueue: [],
    radioHistory: [],
    isPlaying: false,
    isLoading: false,
    statusText: '准备就绪',
    sleepRemaining: 0,
    sleepInterval: null,
    isScanning: false,
    scanFailures: [],
    scanStats: { scanned: 0, total: 0, reachable: 0, failed: 0 }
  };

  function showToast(msg) {
    const el = document.getElementById('toast');
    el.textContent = msg;
    el.classList.add('show');
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => el.classList.remove('show'), 2600);
  }

  function formatTime(sec) {
    if (!Number.isFinite(sec) || sec <= 0) return '0:00';
    const s = Math.floor(sec);
    return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
  }

  function escapeHtml(s) {
    return String(s || '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  }

  // Theme management
  function applyTheme(id, persist = true) {
    const theme = window.AuraThemes.byId(id);
    state.themeId = theme.id;
    const root = document.documentElement.style;
    root.setProperty('--accent', theme.accent);
    root.setProperty('--secondary', theme.secondary);
    root.setProperty('--text', theme.text);
    root.setProperty('--text-sub', theme.textSub);
    root.setProperty('--card', theme.card);
    root.setProperty('--card-active', theme.cardActive);
    root.setProperty('--border', theme.border);
    root.setProperty('--bar', theme.bar);

    document.getElementById('theme-subtitle').textContent = theme.subtitle;
    document.getElementById('theme-icon').textContent = theme.icon;
    document.getElementById('theme-name').textContent = theme.name;
    if (persist) window.auraAPI.storeSet('themeId', theme.id);
  }

  function cycleTheme() {
    const list = window.AuraThemes.THEMES;
    const idx = list.findIndex((t) => t.id === state.themeId);
    const next = list[(idx + 1) % list.length];
    applyTheme(next.id, true);
  }

  // Canvas animation loop
  function startBackdropLoop() {
    const canvas = document.getElementById('backdrop-canvas');
    const ctx = canvas.getContext('2d');
    const resize = () => {
      canvas.width = window.innerWidth * window.devicePixelRatio;
      canvas.height = window.innerHeight * window.devicePixelRatio;
      ctx.setTransform(window.devicePixelRatio, 0, 0, window.devicePixelRatio, 0, 0);
    };
    window.addEventListener('resize', resize);
    resize();

    const frame = (ms) => {
      window.AuraThemes.renderScene(ctx, window.innerWidth, window.innerHeight, state.themeId, ms / 1000, state.isPlaying);
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  }

  // Data helpers
  function activeStations() {
    return state.rawStations.filter((st) => !state.removedIds.has(st.id));
  }

  function stationsInCategory(catKey) {
    const all = activeStations();
    if (catKey === ALL_KEY) return all;
    return all.filter((st) => st.category === catKey);
  }

  function countForCategory(catKey) {
    return stationsInCategory(catKey).length;
  }

  function countriesForCategory(catKey) {
    const counts = new Map();
    for (const st of stationsInCategory(catKey)) {
      counts.set(st.country, (counts.get(st.country) || 0) + 1);
    }
    return Array.from(counts.entries())
      .map(([code, count]) => ({ code, count, label: countryLabel(code) }))
      .sort((a, b) => (b.count - a.count) || a.code.localeCompare(b.code));
  }

  function filteredRadioStations() {
    let base = stationsInCategory(state.selectedCategory);
    if (state.selectedCountry) {
      base = base.filter((st) => st.country === state.selectedCountry);
    }
    const q = state.search.trim().toLowerCase();
    if (q) {
      base = base.filter((st) =>
        st.name.toLowerCase().includes(q) ||
        st.category.toLowerCase().includes(q) ||
        countryLabel(st.country).toLowerCase().includes(q) ||
        st.country.toLowerCase().includes(q)
      );
    }
    return base;
  }

  // Playback
  function destroyHls() {
    if (hls) {
      try { hls.destroy(); } catch (_) {}
      hls = null;
    }
  }

  function playStation(station, queue = null, recordHistory = true) {
    if (!station) return;
    if (recordHistory && state.source?.type === 'radio' && state.source.station.id !== station.id) {
      state.radioHistory.push(state.source.station);
      if (state.radioHistory.length > 30) state.radioHistory.shift();
    }
    state.activeQueue = (queue && queue.length > 0) ? queue : activeStations();
    state.source = { type: 'radio', station };
    state.isLoading = true;
    state.isPlaying = false;
    state.statusText = '正在连接电台...';

    // Record recent & last played
    state.recentIds = [station.id, ...state.recentIds.filter((id) => id !== station.id)].slice(0, 24);
    window.auraAPI.storeSet('recentIds', state.recentIds);
    window.auraAPI.storeSet('lastStationId', station.id);

    fx.ensureContext();
    destroyHls();
    audioEl.pause();

    const url = station.url;
    const isHls = station.hls || url.toLowerCase().includes('.m3u8');
    if (isHls && window.Hls && window.Hls.isSupported()) {
      hls = new window.Hls({ maxBufferLength: 15, enableWorker: true });
      hls.loadSource(url);
      hls.attachMedia(audioEl);
      hls.on(window.Hls.Events.MANIFEST_PARSED, () => {
        audioEl.play().catch(() => {
          state.isLoading = false;
          state.statusText = '播放受阻，请重试';
          updatePlayerBar();
        });
      });
      hls.on(window.Hls.Events.ERROR, (_ev, data) => {
        if (data.fatal) {
          if (data.type === window.Hls.ErrorTypes.NETWORK_ERROR) {
            state.statusText = '网络波动，连接失败';
          } else {
            state.statusText = '流解析失败';
          }
          state.isLoading = false;
          state.isPlaying = false;
          updatePlayerBar();
          renderCurrentView();
        }
      });
    } else {
      audioEl.src = url;
      audioEl.load();
      audioEl.play().catch(() => {
        state.isLoading = false;
        state.statusText = '连接失败，点击重连';
        updatePlayerBar();
      });
    }

    updatePlayerBar();
    renderCurrentView();
    window.auraAPI.setTrayTooltip(`风听电台 - ${station.name}`);
  }

  function playLocalTrack(track, queue = null) {
    if (!track) return;
    state.activeQueue = (queue && queue.length > 0) ? queue : state.localTracks;
    state.source = { type: 'local', track };
    state.isLoading = true;
    state.isPlaying = false;
    state.statusText = '正在加载本地音频...';

    fx.ensureContext();
    destroyHls();
    audioEl.src = window.auraAPI.localMediaUrl(track.path);
    audioEl.load();
    audioEl.play().catch(() => {
      state.isLoading = false;
      state.statusText = '该编码可能不受支持';
      updatePlayerBar();
    });

    updatePlayerBar();
    renderCurrentView();
    window.auraAPI.setTrayTooltip(`风听电台 - ${track.title}`);
  }

  function togglePlayPause() {
    if (!state.source) {
      const first = activeStations()[0];
      if (first) playStation(first);
      return;
    }
    if (state.isPlaying || state.isLoading) {
      audioEl.pause();
      state.isPlaying = false;
      state.isLoading = false;
      state.statusText = '已暂停';
      updatePlayerBar();
      renderCurrentView();
    } else if (state.source.type === 'radio' && (!audioEl.src && !hls)) {
      playStation(state.source.station, state.activeQueue, false);
    } else {
      fx.ensureContext();
      audioEl.play().catch(() => {
        if (state.source.type === 'radio') playStation(state.source.station, state.activeQueue, false);
      });
    }
  }

  function playNext(randomIfRadio = false) {
    if (!state.source) { togglePlayPause(); return; }
    if (state.source.type === 'radio') {
      const pool = state.activeQueue.length > 1 ? state.activeQueue : activeStations();
      if (!pool.length) return;
      if (randomIfRadio) {
        const cands = pool.filter((s) => s.id !== state.source.station.id);
        const pick = (cands.length ? cands : pool)[Math.floor(Math.random() * (cands.length ? cands.length : pool.length))];
        playStation(pick, pool);
      } else {
        const idx = pool.findIndex((s) => s.id === state.source.station.id);
        playStation(pool[(idx + 1) % pool.length], pool);
      }
      return;
    }
    // local
    const pool = state.localTracks;
    if (!pool.length) return;
    if (state.localPlayMode === 'shuffle' && pool.length > 1) {
      const cands = pool.filter((t) => t.id !== state.source.track.id);
      playLocalTrack(cands[Math.floor(Math.random() * cands.length)], pool);
    } else {
      const idx = pool.findIndex((t) => t.id === state.source.track.id);
      playLocalTrack(pool[(idx + 1) % pool.length], pool);
    }
  }

  function playPrevious(fromMediaKey = false) {
    if (!state.source) { togglePlayPause(); return; }
    if (state.source.type === 'radio') {
      if (fromMediaKey && state.radioHistory.length > 0) {
        const prev = state.radioHistory.pop();
        playStation(prev, state.activeQueue, false);
        return;
      }
      const pool = state.activeQueue.length > 1 ? state.activeQueue : activeStations();
      const idx = pool.findIndex((s) => s.id === state.source.station.id);
      playStation(pool[(idx - 1 + pool.length) % pool.length], pool);
      return;
    }
    if (audioEl.currentTime > 4) {
      audioEl.currentTime = 0;
      return;
    }
    const pool = state.localTracks;
    const idx = pool.findIndex((t) => t.id === state.source.track.id);
    playLocalTrack(pool[(idx - 1 + pool.length) % pool.length], pool);
  }

  function playRandomStation() {
    const all = activeStations();
    if (!all.length) return;
    const cands = state.source?.type === 'radio' ? all.filter((s) => s.id !== state.source.station.id) : all;
    const pool = cands.length ? cands : all;
    playStation(pool[Math.floor(Math.random() * pool.length)], all);
  }

  function toggleFavorite(station) {
    if (state.favoriteIds.has(station.id)) state.favoriteIds.delete(station.id);
    else state.favoriteIds.add(station.id);
    window.auraAPI.storeSet('favoriteIds', Array.from(state.favoriteIds));
    updatePlayerBar();
    renderCurrentView();
  }

  // Audio events
  audioEl.addEventListener('playing', () => {
    state.isPlaying = true;
    state.isLoading = false;
    state.statusText = state.source?.type === 'radio' ? '正在直播播放' : '正在播放';
    updatePlayerBar();
    renderCurrentView();
  });
  audioEl.addEventListener('waiting', () => {
    if (state.source?.type === 'radio') {
      state.isLoading = true;
      state.statusText = '正在缓冲...';
      updatePlayerBar();
    }
  });
  audioEl.addEventListener('pause', () => {
    state.isPlaying = false;
    state.isLoading = false;
    if (state.statusText === '正在直播播放' || state.statusText === '正在播放') {
      state.statusText = '已暂停';
    }
    updatePlayerBar();
    renderCurrentView();
  });
  audioEl.addEventListener('error', () => {
    if (state.source?.type === 'radio' && !hls) {
      state.isPlaying = false;
      state.isLoading = false;
      state.statusText = '电台暂无法连接';
      updatePlayerBar();
      renderCurrentView();
    }
  });
  audioEl.addEventListener('timeupdate', () => {
    if (state.source?.type === 'local') {
      const cur = audioEl.currentTime || 0;
      const dur = audioEl.duration || state.source.track.durationSec || 0;
      document.getElementById('time-cur').textContent = formatTime(cur);
      document.getElementById('time-dur').textContent = formatTime(dur);
      if (dur > 0) {
        document.getElementById('seek-slider').value = String((cur / dur) * 100);
      }
      if (dur > 0 && state.source.track.durationSec <= 0) {
        state.source.track.durationSec = dur;
        window.auraAPI.storeSet('localTracks', state.localTracks);
      }
    }
  });
  audioEl.addEventListener('ended', () => {
    if (state.source?.type === 'local') {
      if (state.localPlayMode === 'repeatOne') {
        audioEl.currentTime = 0;
        audioEl.play().catch(() => {});
      } else {
        playNext(false);
      }
    }
  });

  // Rendering
  function updatePlayerBar() {
    const titleEl = document.getElementById('player-title');
    const subEl = document.getElementById('player-sub');
    const discEl = document.getElementById('player-disc');
    const playBtn = document.getElementById('btn-play');
    const favBtn = document.getElementById('player-fav-btn');
    const progRow = document.getElementById('local-progress-row');
    const statusRow = document.getElementById('radio-status-row');
    const statusTxt = document.getElementById('radio-status-text');

    playBtn.textContent = state.isPlaying ? '⏸' : '▶';
    if (state.isPlaying) {
      discEl.innerHTML = '<div class="wave-bars"><span></span><span></span><span></span><span></span></div>';
    } else {
      discEl.textContent = state.source?.type === 'local' ? '🎵' : '📻';
    }

    if (!state.source) {
      titleEl.textContent = '选择电台或本地音乐';
      subEl.textContent = `全球 ${activeStations().length} 电台 · 支持多格式本地音频`;
      favBtn.classList.add('hidden');
      progRow.classList.add('hidden');
      statusRow.classList.remove('hidden');
      statusTxt.textContent = state.statusText;
      return;
    }

    if (state.source.type === 'radio') {
      const st = state.source.station;
      titleEl.textContent = st.name;
      subEl.textContent = `${st.category} · ${countryLabel(st.country)} · ${st.badge}`;
      favBtn.classList.remove('hidden');
      favBtn.textContent = state.favoriteIds.has(st.id) ? '❤️' : '🤍';
      progRow.classList.add('hidden');
      statusRow.classList.remove('hidden');
      statusTxt.textContent = state.statusText;
    } else {
      const tr = state.source.track;
      titleEl.textContent = tr.title;
      subEl.textContent = `${tr.artist} · ${tr.extension.toUpperCase()}`;
      favBtn.classList.add('hidden');
      progRow.classList.remove('hidden');
      statusRow.classList.add('hidden');
    }

    const fxBtn = document.getElementById('btn-fx');
    const fxActive = fx.ambientMode !== 'off' || fx.presetId !== 'flat';
    fxBtn.classList.toggle('active', fxActive);

    const total = activeStations().length;
    document.getElementById('station-stats-text').textContent = `已加载 ${total} 个实测电台 · ${state.categories.length} 个分类`;
  }

  function renderCategoryAndCountryChips() {
    const catWrap = document.getElementById('category-chips');
    catWrap.innerHTML = '';
    for (const key of state.categoryOrder) {
      const btn = document.createElement('button');
      btn.className = `chip ${state.selectedCategory === key ? 'active' : ''}`;
      btn.innerHTML = `<span>${escapeHtml(key)}</span><span class="cnt">${countForCategory(key)}</span>`;
      btn.onclick = () => {
        state.selectedCategory = key;
        const valid = new Set(countriesForCategory(key).map((c) => c.code));
        if (state.selectedCountry && !valid.has(state.selectedCountry)) {
          state.selectedCountry = null;
        }
        renderCategoryAndCountryChips();
        renderRadioList();
      };
      catWrap.appendChild(btn);
    }

    const countryWrap = document.getElementById('country-chips');
    const countries = countriesForCategory(state.selectedCategory);
    if (countries.length > 1) {
      countryWrap.classList.remove('hidden');
      countryWrap.innerHTML = '';
      const allBtn = document.createElement('button');
      allBtn.className = `chip country ${state.selectedCountry === null ? 'active' : ''}`;
      allBtn.innerHTML = `<span>🌍 全部国家</span><span class="cnt">${countForCategory(state.selectedCategory)}</span>`;
      allBtn.onclick = () => {
        state.selectedCountry = null;
        renderCategoryAndCountryChips();
        renderRadioList();
      };
      countryWrap.appendChild(allBtn);

      for (const c of countries) {
        const b = document.createElement('button');
        b.className = `chip country ${state.selectedCountry === c.code ? 'active' : ''}`;
        b.innerHTML = `<span>${escapeHtml(c.label)}</span><span class="cnt">${c.count}</span>`;
        b.onclick = () => {
          state.selectedCountry = c.code;
          renderCategoryAndCountryChips();
          renderRadioList();
        };
        countryWrap.appendChild(b);
      }
    } else {
      countryWrap.classList.add('hidden');
      countryWrap.innerHTML = '';
    }
  }

  function createStationCard(st, queue) {
    const isCurrent = state.source?.type === 'radio' && state.source.station.id === st.id;
    const isPlaying = isCurrent && state.isPlaying;
    const card = document.createElement('div');
    card.className = `station-card ${isCurrent ? 'current' : ''}`;
    card.innerHTML = `
      <div class="station-badge-icon">${isPlaying ? '<div class="wave-bars"><span></span><span></span><span></span><span></span></div>' : (isCurrent ? '⏸' : '📻')}</div>
      <div class="station-info">
        <div class="station-name" title="${escapeHtml(st.name)}">${escapeHtml(st.name)}</div>
        <div class="station-meta">${escapeHtml(st.category)} · ${escapeHtml(countryLabel(st.country))} · ${st.badge}</div>
      </div>
      <button class="heart-btn" title="收藏">${state.favoriteIds.has(st.id) ? '❤️' : '🤍'}</button>
    `;
    card.querySelector('.heart-btn').onclick = (e) => {
      e.stopPropagation();
      toggleFavorite(st);
    };
    card.onclick = () => {
      if (isCurrent) togglePlayPause();
      else playStation(st, queue);
    };
    return card;
  }

  function renderRadioList() {
    const grid = document.getElementById('radio-grid');
    grid.innerHTML = '';
    const list = filteredRadioStations();
    if (!list.length) {
      grid.innerHTML = `<div class="empty-box" style="grid-column:1/-1;"><h3>没有找到匹配的电台</h3><p>试试清空搜索或切换国家/分类筛选</p></div>`;
      return;
    }
    const frag = document.createDocumentFragment();
    list.forEach((st) => frag.appendChild(createStationCard(st, list)));
    grid.appendChild(frag);
  }

  function renderFavorites() {
    const recentSec = document.getElementById('recent-section');
    const recentStrip = document.getElementById('recent-strip');
    const recents = state.recentIds.map((id) => state.stationMap.get(id)).filter((s) => s && !state.removedIds.has(s.id));
    if (recents.length) {
      recentSec.classList.remove('hidden');
      recentStrip.innerHTML = '';
      recents.forEach((st) => {
        const isCurrent = state.source?.type === 'radio' && state.source.station.id === st.id;
        const c = document.createElement('div');
        c.className = `recent-card ${isCurrent ? 'current' : ''}`;
        c.innerHTML = `<div style="font-size:10.5px;opacity:0.78;margin-bottom:4px;">${escapeHtml(st.category)}</div><div style="font-size:13px;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${escapeHtml(st.name)}</div>`;
        c.onclick = () => playStation(st, recents);
        recentStrip.appendChild(c);
      });
    } else {
      recentSec.classList.add('hidden');
    }

    const favs = activeStations().filter((s) => state.favoriteIds.has(s.id));
    document.getElementById('fav-count').textContent = favs.length ? `(${favs.length} 台)` : '';
    const grid = document.getElementById('fav-grid');
    grid.innerHTML = '';
    if (!favs.length) {
      grid.innerHTML = `<div class="empty-box" style="grid-column:1/-1;"><h3>还没有收藏电台</h3><p>在电台列表点击右侧爱心即可常驻收藏</p></div>`;
      return;
    }
    favs.forEach((st) => grid.appendChild(createStationCard(st, favs)));
  }

  function renderLocalMusic() {
    const grid = document.getElementById('local-grid');
    grid.innerHTML = '';
    const q = state.localSearch.trim().toLowerCase();
    const list = q
      ? state.localTracks.filter((t) => t.title.toLowerCase().includes(q) || t.extension.toLowerCase().includes(q))
      : state.localTracks;

    const modeLabels = { sequence: '🔁 顺序播放', shuffle: '🔀 随机播放', repeatOne: '🔂 单曲循环' };
    document.getElementById('btn-local-mode').textContent = modeLabels[state.localPlayMode];

    if (!list.length) {
      grid.innerHTML = `
        <div class="empty-box" style="grid-column:1/-1;">
          <div style="font-size:38px;">🎵</div>
          <h3>离线多格式本地音乐库</h3>
          <p>支持 MP3 / FLAC / WAV / M4A / ALAC / AAC / OGG / OPUS / AIFF / M4B / WEBM / MP4 / MKV 等 28 种格式</p>
          <p style="margin-top:8px;">点击上方「导入本地音频」「扫描文件夹」，或直接把歌曲/文件夹拖进本窗口！</p>
        </div>`;
      return;
    }

    list.forEach((tr) => {
      const isCurrent = state.source?.type === 'local' && state.source.track.id === tr.id;
      const isPlaying = isCurrent && state.isPlaying;
      const card = document.createElement('div');
      card.className = `station-card ${isCurrent ? 'current' : ''}`;
      card.innerHTML = `
        <div class="station-badge-icon">${isPlaying ? '<div class="wave-bars"><span></span><span></span><span></span><span></span></div>' : (isCurrent ? '⏸' : '🎵')}</div>
        <div class="station-info">
          <div class="station-name" title="${escapeHtml(tr.title)}">${escapeHtml(tr.title)}</div>
          <div class="station-meta">${tr.extension.toUpperCase()} · ${formatTime(tr.durationSec)} · ${(tr.sizeBytes / 1048576).toFixed(1)} MB</div>
        </div>
        <button class="heart-btn" title="移除">🗑️</button>
      `;
      card.querySelector('.heart-btn').onclick = (e) => {
        e.stopPropagation();
        if (isCurrent) { audioEl.pause(); state.isPlaying = false; }
        state.localTracks = state.localTracks.filter((x) => x.id !== tr.id);
        window.auraAPI.storeSet('localTracks', state.localTracks);
        renderLocalMusic();
      };
      card.onclick = () => {
        if (isCurrent) togglePlayPause();
        else playLocalTrack(tr, list);
      };
      grid.appendChild(card);
    });
  }

  function renderCurrentView() {
    if (state.tab === 'radio') {
      renderCategoryAndCountryChips();
      renderRadioList();
    } else if (state.tab === 'favorites') {
      renderFavorites();
    } else {
      renderLocalMusic();
    }
  }

  function switchTab(tab) {
    state.tab = tab;
    document.querySelectorAll('.nav-btn[data-tab]').forEach((b) => {
      b.classList.toggle('active', b.dataset.tab === tab);
    });
    document.getElementById('view-radio').classList.toggle('hidden', tab !== 'radio');
    document.getElementById('view-favorites').classList.toggle('hidden', tab !== 'favorites');
    document.getElementById('view-local').classList.toggle('hidden', tab !== 'local');
    renderCurrentView();
  }

  // Modals
  const modalBackdrop = document.getElementById('modal-backdrop');
  const modalCard = document.getElementById('modal-card');
  modalBackdrop.onclick = (e) => { if (e.target === modalBackdrop) closeModal(); };
  function closeModal() {
    modalBackdrop.classList.add('hidden');
    if (state.isScanning) {
      window.auraAPI.stopScan();
      state.isScanning = false;
    }
  }
  function openModal(html) {
    modalCard.innerHTML = html;
    modalBackdrop.classList.remove('hidden');
  }

  function openThemeModal() {
    let body = `<div class="modal-header"><h2>🎨 界面风格（12 套）</h2><button class="ctrl-btn" id="m-close">✕</button></div>`;
    for (const grp of window.AuraThemes.THEME_GROUPS) {
      body += `<div class="theme-group-title">${grp.label}</div><div class="theme-grid">`;
      for (const th of window.AuraThemes.THEMES.filter((x) => x.group === grp.id)) {
        body += `
          <div class="theme-card ${th.id === state.themeId ? 'active' : ''}" data-tid="${th.id}">
            <div class="theme-swatch" style="background:linear-gradient(135deg,${th.preview.join(',')});">${th.icon}</div>
            <div style="min-width:0;">
              <div style="font-weight:700;font-size:13.5px;white-space:nowrap;">${th.name}</div>
              <div style="font-size:11px;opacity:0.74;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${th.subtitle}</div>
            </div>
          </div>`;
      }
      body += `</div>`;
    }
    openModal(body);
    document.getElementById('m-close').onclick = closeModal;
    modalCard.querySelectorAll('.theme-card').forEach((el) => {
      el.onclick = () => {
        applyTheme(el.dataset.tid, true);
        closeModal();
      };
    });
  }

  function openFXModal() {
    const ambHtml = window.AuraFX.AMBIENT_MODES.map((m) => `
      <button class="ambient-btn ${fx.ambientMode === m.id ? 'active' : ''}" data-amb="${m.id}">
        <div style="font-weight:700;">${m.icon} ${m.label}</div>
        <div style="font-size:10px;opacity:0.8;">${m.hint}</div>
      </button>
    `).join('');

    const presetHtml = window.AuraFX.EQ_PRESETS.map((p) => `
      <button class="chip ${fx.presetId === p.id ? 'active' : ''}" data-preset="${p.id}">${p.label}</button>
    `).join('');

    const bandsHtml = window.AuraFX.EQ_LABELS.map((lbl, i) => `
      <div class="eq-row">
        <span class="freq">${lbl}</span>
        <input type="range" min="-12" max="12" step="0.5" value="${fx.gains[i] || 0}" data-band="${i}" />
        <span class="db" id="db-${i}">${(fx.gains[i] || 0) >= 0 ? '+' : ''}${(fx.gains[i] || 0).toFixed(1)}</span>
      </div>
    `).join('');

    openModal(`
      <div class="modal-header"><h2>🎛️ 音效与氛围（电台 & 本地全实时生效）</h2><button class="ctrl-btn" id="m-close">✕</button></div>
      <div style="font-weight:700;font-size:13px;">实景氛围白噪音叠加</div>
      <div class="ambient-grid">${ambHtml}</div>
      <div class="eq-row">
        <span class="freq">氛围音量</span>
        <input type="range" id="amb-vol" min="0.05" max="0.85" step="0.01" value="${fx.ambientVolume}" />
        <span class="db" id="amb-vol-lbl">${Math.round(fx.ambientVolume * 100)}%</span>
      </div>
      <hr style="border:none;border-top:1px solid var(--border);margin:14px 0;"/>
      <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">
        <span style="font-weight:700;font-size:13px;">6 段均衡器 & 空间混响</span>
        <label style="font-size:12px;cursor:pointer;"><input type="checkbox" id="eq-toggle" ${fx.eqEnabled ? 'checked' : ''} /> 启用</label>
      </div>
      <div style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:10px;">${presetHtml}</div>
      ${bandsHtml}
      <div class="eq-row" style="margin-top:8px;">
        <span class="freq">空间混响</span>
        <input type="range" id="reverb-slider" min="0" max="0.38" step="0.01" value="${fx.reverbMix}" />
        <span class="db" id="reverb-lbl">${Math.round(fx.reverbMix * 100)}%</span>
      </div>
    `);
    document.getElementById('m-close').onclick = closeModal;

    const persistFX = () => {
      window.auraAPI.storeSet('soundFX', fx.serialize());
      updatePlayerBar();
    };
    modalCard.querySelectorAll('[data-amb]').forEach((b) => {
      b.onclick = () => {
        fx.setAmbient(b.dataset.amb);
        persistFX();
        openFXModal();
      };
    });
    document.getElementById('amb-vol').oninput = (e) => {
      fx.setAmbientVolume(e.target.value);
      document.getElementById('amb-vol-lbl').textContent = `${Math.round(fx.ambientVolume * 100)}%`;
      persistFX();
    };
    document.getElementById('eq-toggle').onchange = (e) => {
      fx.eqEnabled = e.target.checked;
      fx.applyEQ();
      fx.applyReverb();
      persistFX();
    };
    modalCard.querySelectorAll('[data-preset]').forEach((b) => {
      b.onclick = () => {
        fx.ensureContext();
        fx.setPreset(b.dataset.preset);
        persistFX();
        openFXModal();
      };
    });
    modalCard.querySelectorAll('[data-band]').forEach((inp) => {
      inp.oninput = (e) => {
        const i = Number(e.target.dataset.band);
        fx.ensureContext();
        fx.setBand(i, e.target.value);
        document.getElementById(`db-${i}`).textContent = `${fx.gains[i] >= 0 ? '+' : ''}${fx.gains[i].toFixed(1)}`;
        persistFX();
      };
    });
    document.getElementById('reverb-slider').oninput = (e) => {
      fx.ensureContext();
      fx.setReverb(e.target.value);
      document.getElementById('reverb-lbl').textContent = `${Math.round(fx.reverbMix * 100)}%`;
      persistFX();
    };
  }

  function setSleepTimer(minutes) {
    clearInterval(state.sleepInterval);
    state.sleepInterval = null;
    if (minutes <= 0) {
      state.sleepRemaining = 0;
      fx.setFade(1.0);
      document.getElementById('sleep-label').textContent = '定时';
      document.getElementById('btn-sleep').classList.remove('active');
      return;
    }
    state.sleepRemaining = minutes * 60;
    fx.setFade(1.0);
    document.getElementById('btn-sleep').classList.add('active');
    const tick = () => {
      const m = Math.floor(state.sleepRemaining / 60);
      const s = state.sleepRemaining % 60;
      document.getElementById('sleep-label').textContent = `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
    };
    tick();
    state.sleepInterval = setInterval(() => {
      state.sleepRemaining--;
      if (state.sleepRemaining <= 0) {
        clearInterval(state.sleepInterval);
        state.sleepInterval = null;
        audioEl.pause();
        fx.setAmbient('off');
        fx.setFade(1.0);
        document.getElementById('sleep-label').textContent = '定时';
        document.getElementById('btn-sleep').classList.remove('active');
        showToast('定时关机已暂停播放');
      } else {
        if (state.sleepRemaining <= 15) {
          fx.setFade(state.sleepRemaining / 15);
        }
        tick();
      }
    }, 1000);
  }

  function openSleepModal() {
    openModal(`
      <div class="modal-header"><h2>🌙 定时关机（最后 15 秒柔顺淡出）</h2><button class="ctrl-btn" id="m-close">✕</button></div>
      <div style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:14px;">
        ${[15, 30, 45, 60, 90, 120].map((m) => `<button class="btn-secondary" data-min="${m}">${m} 分钟</button>`).join('')}
      </div>
      ${state.sleepRemaining > 0 ? `<button class="btn-primary" id="btn-cancel-sleep" style="background:#E53935;">取消当前定时</button>` : ''}
    `);
    document.getElementById('m-close').onclick = closeModal;
    modalCard.querySelectorAll('[data-min]').forEach((b) => {
      b.onclick = () => {
        setSleepTimer(Number(b.dataset.min));
        showToast(`已开启 ${b.dataset.min} 分钟定时关机`);
        closeModal();
      };
    });
    const cancel = document.getElementById('btn-cancel-sleep');
    if (cancel) cancel.onclick = () => { setSleepTimer(0); closeModal(); };
  }

  function openCategoryOrderModal() {
    const itemsHtml = state.categoryOrder.map((key, idx) => `
      <div class="sort-item">
        <span style="width:24px;color:var(--accent);font-weight:700;">${idx + 1}</span>
        <span class="label">${escapeHtml(key)} <span style="font-size:11px;opacity:0.7;">(${countForCategory(key)} 台)</span></span>
        <button class="btn-secondary" style="height:28px;padding:0 8px;" data-top="${idx}" ${idx === 0 ? 'disabled' : ''}>置顶</button>
        <button class="btn-secondary" style="height:28px;padding:0 8px;" data-up="${idx}" ${idx === 0 ? 'disabled' : ''}>↑</button>
        <button class="btn-secondary" style="height:28px;padding:0 8px;" data-down="${idx}" ${idx === state.categoryOrder.length - 1 ? 'disabled' : ''}>↓</button>
      </div>
    `).join('');
    openModal(`
      <div class="modal-header"><h2>⇅ 调整分类顺序</h2><div><button class="btn-secondary" id="m-reset" style="height:30px;margin-right:6px;">恢复默认</button><button class="ctrl-btn" id="m-close" style="display:inline-flex;">✕</button></div></div>
      <div>${itemsHtml}</div>
    `);
    document.getElementById('m-close').onclick = closeModal;
    document.getElementById('m-reset').onclick = () => {
      state.categoryOrder = [...state.defaultCategoryOrder];
      window.auraAPI.storeSet('categoryOrder', state.categoryOrder);
      renderCategoryAndCountryChips();
      openCategoryOrderModal();
    };
    const move = (from, to) => {
      const arr = [...state.categoryOrder];
      const [item] = arr.splice(from, 1);
      arr.splice(to, 0, item);
      state.categoryOrder = arr;
      window.auraAPI.storeSet('categoryOrder', state.categoryOrder);
      renderCategoryAndCountryChips();
      openCategoryOrderModal();
    };
    modalCard.querySelectorAll('[data-top]').forEach((b) => b.onclick = () => move(Number(b.dataset.top), 0));
    modalCard.querySelectorAll('[data-up]').forEach((b) => b.onclick = () => move(Number(b.dataset.up), Number(b.dataset.up) - 1));
    modalCard.querySelectorAll('[data-down]').forEach((b) => b.onclick = () => move(Number(b.dataset.down), Number(b.dataset.down) + 1));
  }

  function openScannerModal() {
    const curStations = filteredRadioStations();
    const all = activeStations();
    openModal(`
      <div class="modal-header"><h2>🧹 电台扫描与清理</h2><button class="ctrl-btn" id="m-close">✕</button></div>
      <p style="font-size:12px;opacity:0.8;margin-bottom:12px;">后台 18 并发检测连通性（不会打断当前收听），可一键清理失效电台或随时恢复。</p>
      <div style="display:flex;gap:8px;margin-bottom:12px;">
        <button class="btn-primary" id="scan-cur">扫描当前列表 (${curStations.length})</button>
        <button class="btn-secondary" style="height:42px;" id="scan-all">扫描全部 (${all.length})</button>
        <button class="btn-secondary hidden" style="height:42px;color:#E53935;" id="scan-stop">停止扫描</button>
      </div>
      <div class="scan-progress"><div class="scan-progress-fill" id="scan-fill"></div></div>
      <div id="scan-summary" style="font-size:12px;margin-bottom:10px;">待开始扫描</div>
      <div id="scan-actions" style="margin-bottom:10px;"></div>
      <div id="scan-fails" style="max-height:220px;overflow-y:auto;"></div>
      ${state.removedIds.size > 0 ? `<div style="margin-top:12px;padding-top:10px;border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;"><span style="font-size:12px;">已清理 ${state.removedIds.size} 个失效台</span><button class="btn-secondary" id="restore-all">全部恢复</button></div>` : ''}
    `);
    document.getElementById('m-close').onclick = closeModal;

    const runScan = async (targets) => {
      if (!targets.length) return;
      state.isScanning = true;
      state.scanFailures = [];
      document.getElementById('scan-cur').disabled = true;
      document.getElementById('scan-all').disabled = true;
      document.getElementById('scan-stop').classList.remove('hidden');
      document.getElementById('scan-fails').innerHTML = '';
      document.getElementById('scan-actions').innerHTML = '';
      const res = await window.auraAPI.startScan(targets);
      state.isScanning = false;
      state.scanFailures = res.failures || [];
      const stopBtn = document.getElementById('scan-stop');
      if (stopBtn) {
        stopBtn.classList.add('hidden');
        document.getElementById('scan-cur').disabled = false;
        document.getElementById('scan-all').disabled = false;
      }
      const actions = document.getElementById('scan-actions');
      if (actions && state.scanFailures.length > 0) {
        actions.innerHTML = `<button class="btn-primary" id="clean-fails" style="background:#E53935;">一键清理这 ${state.scanFailures.length} 个失效电台</button>`;
        document.getElementById('clean-fails').onclick = () => {
          const ids = state.scanFailures.map((f) => f.station.id);
          ids.forEach((id) => state.removedIds.add(id));
          window.auraAPI.storeSet('removedIds', Array.from(state.removedIds));
          if (state.source?.type === 'radio' && state.removedIds.has(state.source.station.id)) {
            audioEl.pause();
          }
          showToast(`已清理 ${ids.length} 个失效电台`);
          renderCurrentView();
          updatePlayerBar();
          closeModal();
        };
      } else if (actions && !res.cancelled) {
        actions.innerHTML = `<div style="color:#22C55E;font-weight:700;font-size:13px;">✅ 太棒了！本次扫描 ${res.reachable} 个电台全部可用。</div>`;
      }
    };

    document.getElementById('scan-cur').onclick = () => runScan(curStations);
    document.getElementById('scan-all').onclick = () => runScan(all);
    document.getElementById('scan-stop').onclick = () => window.auraAPI.stopScan();
    const restoreBtn = document.getElementById('restore-all');
    if (restoreBtn) restoreBtn.onclick = () => {
      state.removedIds.clear();
      window.auraAPI.storeSet('removedIds', []);
      showToast('已恢复全部已清理的电台');
      renderCurrentView();
      updatePlayerBar();
      closeModal();
    };
  }

  function mergeLocalTracks(added) {
    if (!added || !added.length) {
      showToast('未发现新的支持格式音频');
      return;
    }
    const existing = new Set(state.localTracks.map((t) => `${t.path}|${t.sizeBytes}`));
    let cnt = 0;
    for (const tr of added) {
      if (!existing.has(tr.id)) {
        state.localTracks.unshift(tr);
        existing.add(tr.id);
        cnt++;
      }
    }
    window.auraAPI.storeSet('localTracks', state.localTracks);
    showToast(cnt > 0 ? `已导入 ${cnt} 首本地音频` : '所选曲目已在列表中');
    renderLocalMusic();
  }

  // Event bindings
  function bindUI() {
    document.querySelectorAll('.nav-btn[data-tab]').forEach((b) => {
      b.onclick = () => switchTab(b.dataset.tab);
    });
    document.getElementById('btn-theme-panel').onclick = openThemeModal;
    document.getElementById('btn-theme').onclick = cycleTheme;
    document.getElementById('btn-theme').oncontextmenu = (e) => { e.preventDefault(); openThemeModal(); };
    document.getElementById('btn-fx').onclick = openFXModal;
    document.getElementById('btn-sleep').onclick = openSleepModal;
    document.getElementById('btn-scan').onclick = openScannerModal;
    document.getElementById('btn-order').onclick = openCategoryOrderModal;

    document.getElementById('btn-random').onclick = playRandomStation;
    document.getElementById('btn-random-mini').onclick = playRandomStation;
    document.getElementById('btn-play').onclick = togglePlayPause;
    document.getElementById('btn-next').onclick = () => playNext(false);
    document.getElementById('btn-prev').onclick = () => playPrevious(false);
    document.getElementById('player-fav-btn').onclick = () => {
      if (state.source?.type === 'radio') toggleFavorite(state.source.station);
    };

    const searchInp = document.getElementById('radio-search');
    const clearBtn = document.getElementById('btn-clear-search');
    searchInp.oninput = (e) => {
      state.search = e.target.value;
      clearBtn.classList.toggle('hidden', !state.search);
      renderRadioList();
    };
    clearBtn.onclick = () => {
      searchInp.value = '';
      state.search = '';
      clearBtn.classList.add('hidden');
      renderRadioList();
    };

    document.getElementById('local-search').oninput = (e) => {
      state.localSearch = e.target.value;
      renderLocalMusic();
    };
    document.getElementById('btn-import-files').onclick = async () => {
      const tracks = await window.auraAPI.pickLocalFiles();
      mergeLocalTracks(tracks);
    };
    document.getElementById('btn-import-folder').onclick = async () => {
      const tracks = await window.auraAPI.pickLocalFolder();
      mergeLocalTracks(tracks);
    };
    document.getElementById('btn-local-mode').onclick = () => {
      const modes = ['sequence', 'shuffle', 'repeatOne'];
      state.localPlayMode = modes[(modes.indexOf(state.localPlayMode) + 1) % modes.length];
      window.auraAPI.storeSet('localPlayMode', state.localPlayMode);
      renderLocalMusic();
    };

    document.getElementById('seek-slider').oninput = (e) => {
      if (state.source?.type === 'local' && audioEl.duration > 0) {
        audioEl.currentTime = (Number(e.target.value) / 100) * audioEl.duration;
      }
    };
    const volSlider = document.getElementById('vol-slider');
    volSlider.oninput = (e) => {
      state.volume = Number(e.target.value);
      fx.setFade(state.volume);
      window.auraAPI.storeSet('volume', state.volume);
      document.getElementById('vol-icon').textContent = state.volume <= 0.01 ? '🔇' : '🔊';
    };
    document.getElementById('vol-icon').onclick = () => {
      if (state.volume > 0.01) {
        volSlider.dataset.prev = String(state.volume);
        volSlider.value = '0';
        state.volume = 0;
      } else {
        const restore = Number(volSlider.dataset.prev || '0.9');
        volSlider.value = String(restore);
        state.volume = restore;
      }
      fx.setFade(state.volume);
      document.getElementById('vol-icon').textContent = state.volume <= 0.01 ? '🔇' : '🔊';
    };

    // Drag & Drop local audio anywhere into window
    let dragCounter = 0;
    window.addEventListener('dragenter', (e) => { e.preventDefault(); dragCounter++; document.body.classList.add('dragging'); });
    window.addEventListener('dragleave', (e) => { e.preventDefault(); dragCounter--; if (dragCounter <= 0) { dragCounter = 0; document.body.classList.remove('dragging'); } });
    window.addEventListener('dragover', (e) => e.preventDefault());
    window.addEventListener('drop', async (e) => {
      e.preventDefault();
      dragCounter = 0;
      document.body.classList.remove('dragging');
      const paths = Array.from(e.dataTransfer.files || []).map((f) => f.path).filter(Boolean);
      if (paths.length) {
        const tracks = await window.auraAPI.ingestLocalPaths(paths);
        mergeLocalTracks(tracks);
        switchTab('local');
      }
    });

    // Keyboard shortcuts
    window.addEventListener('keydown', (e) => {
      const typing = ['INPUT', 'TEXTAREA'].includes(document.activeElement?.tagName);
      if (e.code === 'Space' && !typing) {
        e.preventDefault();
        togglePlayPause();
      } else if (e.ctrlKey && e.key === 'ArrowRight') {
        e.preventDefault();
        playNext(true);
      } else if (e.ctrlKey && e.key === 'ArrowLeft') {
        e.preventDefault();
        playPrevious(true);
      } else if (e.ctrlKey && e.key.toLowerCase() === 'f') {
        e.preventDefault();
        switchTab('radio');
        searchInp.focus();
      } else if (e.key === 'Escape') {
        closeModal();
      }
    });

    // IPC events
    window.auraAPI.onMediaAction((action) => {
      if (action === 'toggle') togglePlayPause();
      else if (action === 'randomNext') playNext(true);
      else if (action === 'prev') playPrevious(true);
    });

    window.auraAPI.onScanProgress((p) => {
      const fill = document.getElementById('scan-fill');
      const sum = document.getElementById('scan-summary');
      const failsEl = document.getElementById('scan-fails');
      if (fill && p.total > 0) fill.style.width = `${(p.scanned / p.total) * 100}%`;
      if (sum) sum.textContent = `进度 ${p.scanned} / ${p.total} · 可用 ${p.reachable} · 失效 ${p.failedCount}`;
      if (failsEl && p.latestFailure) {
        const row = document.createElement('div');
        row.style.cssText = 'display:flex;justify-content:space-between;font-size:12px;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.12);';
        row.innerHTML = `<span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;padding-right:8px;">${escapeHtml(p.latestFailure.station.name)}</span><span style="color:#E53935;font-weight:700;flex-shrink:0;">${escapeHtml(p.latestFailure.reason)}</span>`;
        failsEl.appendChild(row);
      }
    });
  }

  async function init() {
    startBackdropLoop();
    bindUI();

    const saved = (await window.auraAPI.storeGet()) || {};
    applyTheme(saved.themeId || 'ghibli', false);
    if (Array.isArray(saved.favoriteIds)) state.favoriteIds = new Set(saved.favoriteIds);
    if (Array.isArray(saved.recentIds)) state.recentIds = saved.recentIds;
    if (Array.isArray(saved.removedIds)) state.removedIds = new Set(saved.removedIds);
    if (Array.isArray(saved.localTracks)) state.localTracks = saved.localTracks;
    if (saved.localPlayMode) state.localPlayMode = saved.localPlayMode;
    if (typeof saved.volume === 'number') {
      state.volume = saved.volume;
      document.getElementById('vol-slider').value = String(saved.volume);
    }
    fx.restore(saved.soundFX);
    fx.setFade(state.volume);

    const payload = await window.auraAPI.loadStations();
    const cats = payload.categories || [];
    state.categories = cats.map((c) => c.name);
    state.rawStations = [];
    cats.forEach((cat, ci) => {
      (cat.stations || []).forEach((s, si) => {
        const url = String(s.url || '').trim();
        const isHttps = typeof s.https === 'boolean' ? s.https : url.toLowerCase().startsWith('https://');
        const isHls = typeof s.hls === 'boolean' ? s.hls : url.toLowerCase().includes('.m3u8');
        const st = {
          id: `${cat.name}|${s.name}|${url}|${ci}-${si}`,
          name: String(s.name || '').trim(),
          url,
          category: cat.name,
          country: String(s.country || 'CN').toUpperCase(),
          https: isHttps,
          hls: isHls,
          badge: isHls ? (isHttps ? 'HLS · HD' : 'HLS') : (isHttps ? 'HTTPS' : 'STREAM')
        };
        state.rawStations.push(st);
        state.stationMap.set(st.id, st);
      });
    });

    state.defaultCategoryOrder = [ALL_KEY, ...state.categories];
    if (Array.isArray(saved.categoryOrder) && saved.categoryOrder.length) {
      const valid = new Set(state.defaultCategoryOrder);
      const merged = saved.categoryOrder.filter((k) => valid.has(k));
      state.defaultCategoryOrder.forEach((k) => { if (!merged.includes(k)) merged.push(k); });
      state.categoryOrder = merged;
    } else {
      state.categoryOrder = [...state.defaultCategoryOrder];
    }

    // Restore last played station on startup
    if (saved.lastStationId) {
      const last = state.stationMap.get(saved.lastStationId);
      if (last && !state.removedIds.has(last.id)) {
        state.source = { type: 'radio', station: last };
        state.activeQueue = activeStations();
        state.statusText = '已恢复上次收听电台，点击播放继续';
      }
    }

    updatePlayerBar();
    renderCurrentView();
  }

  init().catch((err) => {
    console.error(err);
    document.getElementById('radio-grid').innerHTML = `<div class="empty-box"><h3>加载电台失败</h3><p>${escapeHtml(err.message)}</p></div>`;
  });
})();
