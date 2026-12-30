(function () {
  const THEME_GROUPS = [
    { id: 'ghibli', label: '宫崎骏动画' },
    { id: 'wow', label: '魔兽世界' },
    { id: 'classic', label: '经典氛围' }
  ];

  const THEMES = [
    // 宫崎骏动画（4套）
    {
      id: 'ghibli', group: 'ghibli', name: '风之谷', subtitle: '宫崎骏晴空与青草坡', tag: '宫崎骏', isDark: false,
      accent: '#E07357', secondary: '#3E9E72',
      text: '#20382E', textSub: 'rgba(54,88,74,0.82)',
      card: 'rgba(255,253,245,0.78)', cardActive: 'rgba(255,246,230,0.95)',
      border: 'rgba(255,255,255,0.76)', bar: 'rgba(253,247,236,0.88)',
      preview: ['#54ABE8', '#F7EBC7', '#6BC270'], icon: '☀️'
    },
    {
      id: 'spiritedAway', group: 'ghibli', name: '千与千寻', subtitle: '油屋暖灯与海上列车', tag: '宫崎骏', isDark: true,
      accent: '#ED5747', secondary: '#FAC766',
      text: '#F7F2EC', textSub: 'rgba(240,214,188,0.84)',
      card: 'rgba(36,26,46,0.72)', cardActive: 'rgba(61,33,51,0.90)',
      border: 'rgba(250,184,107,0.28)', bar: 'rgba(24,16,32,0.90)',
      preview: ['#1C1F47', '#8F3847', '#F5AD57'], icon: '🏮'
    },
    {
      id: 'totoroNight', group: 'ghibli', name: '龙猫夏夜', subtitle: '樟树森林与夏夜萤火', tag: '宫崎骏', isDark: true,
      accent: '#8FDB70', secondary: '#F2E075',
      text: '#F2FAF3', textSub: 'rgba(199,230,204,0.84)',
      card: 'rgba(15,41,36,0.72)', cardActive: 'rgba(23,64,48,0.90)',
      border: 'rgba(143,219,112,0.28)', bar: 'rgba(10,28,24,0.90)',
      preview: ['#0A1F21', '#1A4D38', '#9EE070'], icon: '🍃'
    },
    {
      id: 'laputaSky', group: 'ghibli', name: '天空之城', subtitle: '云端拉普达与飞行石光', tag: '宫崎骏', isDark: false,
      accent: '#338FEB', secondary: '#42C4DB',
      text: '#1A3357', textSub: 'rgba(56,87,128,0.82)',
      card: 'rgba(247,252,255,0.78)', cardActive: 'rgba(235,247,255,0.96)',
      border: 'rgba(255,255,255,0.82)', bar: 'rgba(240,250,255,0.90)',
      preview: ['#388FEB', '#C2E8FA', '#FAF2DB'], icon: '☁️'
    },

    // 魔兽世界（4套）
    {
      id: 'nagrand', group: 'wow', name: '纳格兰', subtitle: '外域浮空岛与翡翠瀑布', tag: '魔兽', isDark: true,
      accent: '#57E3B8', secondary: '#F2C973',
      text: '#F2FAF5', textSub: 'rgba(196,230,224,0.84)',
      card: 'rgba(17,43,61,0.64)', cardActive: 'rgba(26,71,87,0.86)',
      border: 'rgba(115,235,204,0.28)', bar: 'rgba(14,35,51,0.88)',
      preview: ['#14294D', '#24787A', '#DEAD5C'], icon: '✨'
    },
    {
      id: 'darnassus', group: 'wow', name: '达纳苏斯', subtitle: '泰达希尔月光与精灵萤', tag: '魔兽', isDark: true,
      accent: '#B885FA', secondary: '#70EBF5',
      text: '#F4F2FC', textSub: 'rgba(209,199,245,0.84)',
      card: 'rgba(31,23,61,0.70)', cardActive: 'rgba(51,36,97,0.88)',
      border: 'rgba(189,148,250,0.30)', bar: 'rgba(20,15,46,0.90)',
      preview: ['#1A143D', '#573385', '#85DBF5'], icon: '🌙'
    },
    {
      id: 'elwynnForest', group: 'wow', name: '艾尔文林', subtitle: '暴风城金秋林间日光', tag: '魔兽', isDark: false,
      accent: '#D68029', secondary: '#529E57',
      text: '#382B1A', textSub: 'rgba(97,77,46,0.82)',
      card: 'rgba(255,250,237,0.80)', cardActive: 'rgba(255,242,219,0.95)',
      border: 'rgba(255,255,255,0.78)', bar: 'rgba(253,245,230,0.90)',
      preview: ['#F0C77A', '#C2D18A', '#579452'], icon: '🍂'
    },
    {
      id: 'icecrown', group: 'wow', name: '冰冠冰川', subtitle: '诺森德极光与霜雪夜', tag: '魔兽', isDark: true,
      accent: '#4DD1FA', secondary: '#7AF2C7',
      text: '#F0F9FF', textSub: 'rgba(194,230,250,0.84)',
      card: 'rgba(15,33,61,0.70)', cardActive: 'rgba(20,56,97,0.88)',
      border: 'rgba(115,219,255,0.30)', bar: 'rgba(10,23,46,0.90)',
      preview: ['#08142E', '#1A5775', '#66EBD6'], icon: '❄️'
    },

    // 经典氛围（4套）
    {
      id: 'hitfm', group: 'classic', name: 'HitFM', subtitle: '霓虹都市脉冲调频电波', tag: '潮流', isDark: true,
      accent: '#FF245C', secondary: '#00EBFF',
      text: '#FFFFFF', textSub: 'rgba(200,208,220,0.80)',
      card: 'rgba(20,22,32,0.82)', cardActive: 'rgba(41,17,33,0.94)',
      border: 'rgba(255,36,92,0.32)', bar: 'rgba(11,12,18,0.94)',
      preview: ['#08090F', '#F51F59', '#00D6F5'], icon: '📻'
    },
    {
      id: 'midnightVinyl', group: 'classic', name: '深夜黑胶', subtitle: '暖琥珀电子管助眠夜色', tag: '助眠', isDark: true,
      accent: '#F5AB5C', secondary: '#AD8FE0',
      text: '#F5EBDC', textSub: 'rgba(199,179,158,0.84)',
      card: 'rgba(36,28,33,0.78)', cardActive: 'rgba(56,41,38,0.90)',
      border: 'rgba(245,171,92,0.26)', bar: 'rgba(20,16,20,0.92)',
      preview: ['#120E14', '#3D2624', '#F5AB5C'], icon: '🎶'
    },
    {
      id: 'kyotoSakura', group: 'classic', name: '京都樱雪', subtitle: '古都落樱与春风晴空', tag: '唯美', isDark: false,
      accent: '#E36B8F', secondary: '#F2A6BD',
      text: '#472633', textSub: 'rgba(112,71,87,0.82)',
      card: 'rgba(255,247,250,0.82)', cardActive: 'rgba(255,237,245,0.96)',
      border: 'rgba(255,255,255,0.82)', bar: 'rgba(255,242,247,0.92)',
      preview: ['#F5D1E0', '#FCF0F5', '#E37599'], icon: '🌸'
    },
    {
      id: 'morningMist', group: 'classic', name: '晨雾极简', subtitle: '清透雾蓝极简护眼风', tag: '极简', isDark: false,
      accent: '#387AD1', secondary: '#5CADBD',
      text: '#1F2E42', textSub: 'rgba(77,97,122,0.82)',
      card: 'rgba(255,255,255,0.86)', cardActive: 'rgba(240,247,255,0.98)',
      border: 'rgba(255,255,255,0.84)', bar: 'rgba(245,250,255,0.94)',
      preview: ['#D6E8F7', '#F2F7FC', '#C2DBF0'], icon: '💧'
    }
  ];

  function wrap(val, speed, t, span) {
    if (span <= 0) return val;
    const raw = (val + t * speed) % span;
    return raw < 0 ? raw + span : raw;
  }

  function drawSoftCloud(ctx, x, y, scale, alpha) {
    const puffs = [[-52, 12, 34], [-22, -6, 46], [20, -10, 52], [56, 8, 36], [0, 14, 42]];
    for (const [ox, oy, rad] of puffs) {
      const r = rad * scale;
      const g = ctx.createLinearGradient(x + ox * scale, y + oy * scale - r, x + ox * scale, y + oy * scale + r * 0.7);
      g.addColorStop(0, `rgba(255,255,255,${alpha})`);
      g.addColorStop(1, `rgba(244,238,224,${alpha * 0.85})`);
      ctx.fillStyle = g;
      ctx.beginPath();
      ctx.ellipse(x + ox * scale, y + oy * scale, r, r * 0.8, 0, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  function drawNagrandIsland(ctx, cx, cy, width, hasWaterfall, t) {
    const half = width * 0.5;
    const depth = width * 0.52;
    if (hasWaterfall) {
      const fallX = cx + half * 0.18;
      const fallW = Math.max(5, width * 0.075);
      const fallH = width * 1.35;
      const sh = 0.42 + 0.18 * Math.sin(t * 3.2);
      const fg = ctx.createLinearGradient(fallX, cy + 2, fallX, cy + 2 + fallH);
      fg.addColorStop(0, `rgba(184,250,245,${sh})`);
      fg.addColorStop(0.6, `rgba(112,224,230,${sh * 0.45})`);
      fg.addColorStop(1, 'rgba(112,224,230,0)');
      ctx.fillStyle = fg;
      ctx.beginPath();
      ctx.roundRect(fallX - fallW / 2, cy + 2, fallW, fallH, fallW / 2);
      ctx.fill();
    }
    const rg = ctx.createLinearGradient(cx, cy, cx, cy + depth);
    rg.addColorStop(0, 'rgba(56,77,87,0.88)');
    rg.addColorStop(1, 'rgba(20,36,51,0.94)');
    ctx.fillStyle = rg;
    ctx.beginPath();
    ctx.moveTo(cx - half * 0.92, cy + 4);
    ctx.lineTo(cx - half * 0.35, cy + depth * 0.72);
    ctx.lineTo(cx + half * 0.05, cy + depth);
    ctx.lineTo(cx + half * 0.48, cy + depth * 0.62);
    ctx.lineTo(cx + half * 0.92, cy + 4);
    ctx.closePath();
    ctx.fill();

    const cg = ctx.createLinearGradient(cx - half, cy - 10, cx + half, cy + 12);
    cg.addColorStop(0, 'rgba(87,209,158,0.92)');
    cg.addColorStop(1, 'rgba(41,143,117,0.90)');
    ctx.fillStyle = cg;
    ctx.beginPath();
    ctx.ellipse(cx, cy + 1, half, width * 0.095, 0, 0, Math.PI * 2);
    ctx.fill();
  }

  function renderScene(ctx, w, h, themeId, t, isPlaying) {
    ctx.clearRect(0, 0, w, h);

    if (themeId === 'ghibli') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#459EE6'); bg.addColorStop(0.55, '#8FCFF2'); bg.addColorStop(1, '#F5EDD1');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const sun = ctx.createRadialGradient(w * 0.84, h * 0.16, 10, w * 0.84, h * 0.16, 220);
      sun.addColorStop(0, 'rgba(255,250,219,0.65)'); sun.addColorStop(1, 'rgba(255,250,219,0)');
      ctx.fillStyle = sun; ctx.beginPath(); ctx.arc(w * 0.84, h * 0.16, 220, 0, Math.PI * 2); ctx.fill();

      drawSoftCloud(ctx, wrap(w * 0.18, 9, t, w + 320) - 160, h * 0.18, 1.15, 0.88);
      drawSoftCloud(ctx, wrap(w * 0.72, 6, t, w + 340) - 170, h * 0.28, 0.85, 0.78);
      drawSoftCloud(ctx, wrap(w * 0.45, 4, t, w + 360) - 180, h * 0.40, 0.70, 0.56);

      const bh = ctx.createLinearGradient(0, h * 0.72, 0, h);
      bh.addColorStop(0, 'rgba(115,199,135,0.75)'); bh.addColorStop(1, 'rgba(76,163,112,0.85)');
      ctx.fillStyle = bh; ctx.beginPath(); ctx.moveTo(0, h); ctx.lineTo(0, h * 0.78);
      ctx.quadraticCurveTo(w * 0.42, h * 0.68, w, h * 0.80); ctx.lineTo(w, h); ctx.closePath(); ctx.fill();

      const fh = ctx.createLinearGradient(0, h * 0.80, 0, h);
      fh.addColorStop(0, 'rgba(94,184,107,0.84)'); fh.addColorStop(1, 'rgba(56,135,92,0.92)');
      ctx.fillStyle = fh; ctx.beginPath(); ctx.moveTo(0, h); ctx.lineTo(0, h * 0.88);
      ctx.quadraticCurveTo(w * 0.64, h * 0.77, w, h * 0.84); ctx.lineTo(w, h); ctx.closePath(); ctx.fill();

      ctx.fillStyle = 'rgba(255,255,255,0.7)';
      for (let i = 0; i < 18; i++) {
        const seed = i * 1.73;
        const px = wrap(w * ((seed * 0.29) % 1), 16 + (i % 4) * 5, t, w + 40) - 20;
        const py = h * (0.20 + ((seed * 0.41) % 0.65)) + Math.sin(t * 0.9 + seed) * 14;
        ctx.beginPath(); ctx.arc(px, py, 2 + (i % 3), 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'spiritedAway') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#141738'); bg.addColorStop(0.45, '#472442'); bg.addColorStop(0.66, '#9E5247'); bg.addColorStop(1, '#1F2E52');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const horizonY = h * 0.66;
      [[0.22, 0.56, 120], [0.50, 0.52, 165], [0.78, 0.57, 110]].forEach(([fx, fy, rad], i) => {
        const fl = 0.46 + 0.12 * Math.sin(t * (2.2 + i * 0.6));
        const g = ctx.createRadialGradient(w * fx, h * fy, 6, w * fx, h * fy, rad);
        g.addColorStop(0, `rgba(255,184,87,${fl})`); g.addColorStop(1, 'rgba(255,184,87,0)');
        ctx.fillStyle = g; ctx.beginPath(); ctx.arc(w * fx, h * fy, rad, 0, Math.PI * 2); ctx.fill();
      });

      const sea = ctx.createLinearGradient(0, horizonY, 0, h);
      sea.addColorStop(0, 'rgba(36,51,97,0.88)'); sea.addColorStop(1, 'rgba(15,20,46,0.96)');
      ctx.fillStyle = sea; ctx.fillRect(0, horizonY, w, h - horizonY);

      for (let row = 0; row < 10; row++) {
        const ry = horizonY + 14 + row * 20;
        const rw = Math.max(20, 110 - row * 7);
        const rx = w * 0.5 - rw / 2 + Math.sin(t * 1.6 + row * 0.9) * 14;
        ctx.fillStyle = `rgba(255,189,97,${Math.max(0.04, 0.34 - row * 0.026)})`;
        ctx.beginPath(); ctx.roundRect(rx, ry, rw, 3, 2); ctx.fill();
      }
      for (let i = 0; i < 20; i++) {
        const seed = i * 1.91;
        const px = w * ((seed * 0.33) % 1) + Math.sin(t * 0.8 + seed) * 16;
        const py = h * (1 - ((t * 0.028 + seed * 0.17) % 1));
        ctx.fillStyle = `rgba(255,204,112,${0.3 + 0.5 * Math.abs(Math.sin(t * 1.5 + seed))})`;
        ctx.beginPath(); ctx.arc(px, py, 2 + (i % 3) * 0.8, 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'totoroNight') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#081A24'); bg.addColorStop(0.55, '#0F3830'); bg.addColorStop(1, '#0A241F');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const mg = ctx.createRadialGradient(w * 0.80, h * 0.16, 10, w * 0.80, h * 0.16, 140);
      mg.addColorStop(0, 'rgba(245,245,199,0.36)'); mg.addColorStop(1, 'rgba(245,245,199,0)');
      ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(w * 0.80, h * 0.16, 140, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = 'rgba(250,245,209,0.72)'; ctx.beginPath(); ctx.arc(w * 0.80, h * 0.16, 28, 0, Math.PI * 2); ctx.fill();

      ctx.fillStyle = 'rgba(5,23,20,0.86)';
      [[0.14, 0.90, 180], [0.50, 0.88, 250], [0.86, 0.91, 190]].forEach(([fx, fy, r]) => {
        ctx.beginPath(); ctx.ellipse(w * fx, h * fy, r, r * 0.65, 0, 0, Math.PI * 2); ctx.fill();
      });

      for (let i = 0; i < 32; i++) {
        const seed = i * 2.41;
        const px = w * ((seed * 0.37) % 1) + Math.sin(t * 0.65 + seed) * 22;
        const py = h * (0.18 + ((seed * 0.43) % 0.72)) + Math.cos(t * 0.55 + seed) * 16;
        const p = 0.2 + 0.75 * Math.abs(Math.sin(t * (1.2 + (i % 4) * 0.35) + seed));
        const g = ctx.createRadialGradient(px, py, 1, px, py, 14 + (i % 3) * 5);
        g.addColorStop(0, `rgba(199,250,117,${p * 0.48})`); g.addColorStop(1, 'rgba(199,250,117,0)');
        ctx.fillStyle = g; ctx.beginPath(); ctx.arc(px, py, 14 + (i % 3) * 5, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = `rgba(240,255,173,${p})`; ctx.beginPath(); ctx.arc(px, py, 2.3, 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'laputaSky') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#297AE0'); bg.addColorStop(0.55, '#85C7F5'); bg.addColorStop(1, '#F0F5FA');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      for (let i = 0; i < 3; i++) {
        const bx = w * (0.22 + i * 0.26);
        const alpha = 0.12 + 0.04 * Math.sin(t * 0.9 + i);
        const rg = ctx.createLinearGradient(bx, 0, bx + 90, h * 0.78);
        rg.addColorStop(0, `rgba(158,240,255,${alpha})`); rg.addColorStop(1, 'rgba(158,240,255,0)');
        ctx.fillStyle = rg;
        ctx.beginPath(); ctx.moveTo(bx - 22, 0); ctx.lineTo(bx + 36, 0); ctx.lineTo(bx + 150, h * 0.78); ctx.lineTo(bx + 42, h * 0.78); ctx.closePath(); ctx.fill();
      }

      const cx = w * 0.74, cy = h * 0.22 + Math.sin(t * 0.55) * 6;
      ctx.fillStyle = 'rgba(87,148,168,0.42)';
      ctx.beginPath(); ctx.ellipse(cx, cy, 56, 16, 0, 0, Math.PI * 2); ctx.fill();
      ctx.fillRect(cx - 26, cy - 28, 52, 20);

      drawSoftCloud(ctx, wrap(w * 0.20, 8, t, w + 380) - 190, h * 0.80, 1.5, 0.86);
      drawSoftCloud(ctx, wrap(w * 0.76, 6, t, w + 380) - 190, h * 0.86, 1.6, 0.92);
      drawSoftCloud(ctx, wrap(w * 0.50, 4, t, w + 340) - 170, h * 0.30, 0.82, 0.68);
      return;
    }

    if (themeId === 'nagrand') {
      const bg = ctx.createLinearGradient(0, 0, w, h);
      bg.addColorStop(0, '#0D1C38'); bg.addColorStop(0.38, '#17475C'); bg.addColorStop(0.72, '#246E73'); bg.addColorStop(1, '#8F7552');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const mg = ctx.createRadialGradient(w * 0.78, h * 0.16, 18, w * 0.78, h * 0.16, 120);
      mg.addColorStop(0, 'rgba(158,242,224,0.38)'); mg.addColorStop(1, 'rgba(158,242,224,0)');
      ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(w * 0.78, h * 0.16, 120, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = 'rgba(224,250,242,0.52)'; ctx.beginPath(); ctx.arc(w * 0.78, h * 0.16, 42, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = 'rgba(245,214,158,0.46)'; ctx.beginPath(); ctx.arc(w * 0.64, h * 0.12, 18, 0, Math.PI * 2); ctx.fill();

      drawNagrandIsland(ctx, w * 0.22, h * 0.28 + Math.sin(t * 0.65) * 6, 138, true, t);
      drawNagrandIsland(ctx, w * 0.82, h * 0.36 + Math.sin(t * 0.52 + 1.9) * 5, 112, true, t + 1.2);
      drawNagrandIsland(ctx, w * 0.52, h * 0.20 + Math.sin(t * 0.78 + 3.4) * 4, 78, false, t);

      const pg = ctx.createLinearGradient(0, h * 0.78, 0, h);
      pg.addColorStop(0, 'rgba(31,112,102,0.75)'); pg.addColorStop(1, 'rgba(13,48,56,0.95)');
      ctx.fillStyle = pg; ctx.beginPath(); ctx.moveTo(0, h); ctx.lineTo(0, h * 0.86);
      ctx.bezierCurveTo(w * 0.34, h * 0.76, w * 0.68, h * 0.90, w, h * 0.82); ctx.lineTo(w, h); ctx.closePath(); ctx.fill();

      for (let i = 0; i < 24; i++) {
        const seed = i * 2.17;
        const px = w * ((seed * 0.37) % 1) + Math.sin(t * 0.7 + seed) * 16;
        const py = h * (1 - ((t * (0.025 + (i % 4) * 0.008) + seed * 0.19) % 1));
        const tw = 0.35 + 0.55 * Math.abs(Math.sin(t * 1.4 + seed));
        ctx.fillStyle = (i % 3 === 0) ? `rgba(250,240,112,${tw})` : `rgba(107,245,209,${tw})`;
        ctx.beginPath(); ctx.arc(px, py, 1.8 + (i % 3), 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'darnassus') {
      const bg = ctx.createLinearGradient(0, 0, w, h);
      bg.addColorStop(0, '#120D2E'); bg.addColorStop(0.55, '#2E1A57'); bg.addColorStop(1, '#1A2447');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const mg = ctx.createRadialGradient(w * 0.24, h * 0.17, 16, w * 0.24, h * 0.17, 150);
      mg.addColorStop(0, 'rgba(199,219,255,0.42)'); mg.addColorStop(0.5, 'rgba(153,107,245,0.18)'); mg.addColorStop(1, 'rgba(153,107,245,0)');
      ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(w * 0.24, h * 0.17, 150, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = 'rgba(235,242,255,0.75)'; ctx.beginPath(); ctx.arc(w * 0.24, h * 0.17, 36, 0, Math.PI * 2); ctx.fill();

      for (let i = 0; i < 28; i++) {
        const seed = i * 2.09;
        const px = w * ((seed * 0.41) % 1) + Math.sin(t * 0.85 + seed) * 20;
        const py = h * (1 - ((t * (0.022 + (i % 3) * 0.009) + seed * 0.21) % 1));
        const p = 0.35 + 0.55 * Math.abs(Math.sin(t * 1.6 + seed));
        const g = ctx.createRadialGradient(px, py, 1, px, py, 12);
        const col = i % 2 === 0 ? '133,240,255' : '204,153,255';
        g.addColorStop(0, `rgba(${col},${p * 0.45})`); g.addColorStop(1, `rgba(${col},0)`);
        ctx.fillStyle = g; ctx.beginPath(); ctx.arc(px, py, 12, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = `rgba(255,255,255,${p})`; ctx.beginPath(); ctx.arc(px, py, 2.3, 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'elwynnForest') {
      const bg = ctx.createLinearGradient(0, 0, w, h);
      bg.addColorStop(0, '#F2D694'); bg.addColorStop(0.55, '#E0E0A8'); bg.addColorStop(1, '#A3C785');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      for (let i = 0; i < 4; i++) {
        const sx = w * (0.10 + i * 0.24);
        const sh = 0.16 + 0.05 * Math.sin(t * 0.7 + i);
        const rg = ctx.createLinearGradient(sx, 0, sx + 120, h * 0.85);
        rg.addColorStop(0, `rgba(255,240,179,${sh})`); rg.addColorStop(1, 'rgba(255,240,179,0)');
        ctx.fillStyle = rg;
        ctx.beginPath(); ctx.moveTo(sx, 0); ctx.lineTo(sx + 48, 0); ctx.lineTo(sx + 185, h * 0.85); ctx.lineTo(sx + 80, h * 0.85); ctx.closePath(); ctx.fill();
      }
      ctx.fillStyle = 'rgba(77,133,71,0.68)';
      ctx.beginPath(); ctx.moveTo(0, h); ctx.lineTo(0, h * 0.84); ctx.quadraticCurveTo(w * 0.5, h * 0.74, w, h * 0.82); ctx.lineTo(w, h); ctx.closePath(); ctx.fill();
      for (let i = 0; i < 18; i++) {
        const seed = i * 1.83;
        const px = wrap(w * ((seed * 0.31) % 1), 16, t, w + 40) - 20;
        const py = wrap(h * ((seed * 0.47) % 1), 12 + (i % 3) * 5, t, h + 40) - 20;
        ctx.fillStyle = i % 2 === 0 ? 'rgba(224,138,46,0.55)' : 'rgba(242,194,66,0.55)';
        ctx.beginPath(); ctx.ellipse(px, py, 5, 3, Math.sin(t + seed), 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'icecrown') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#050F24'); bg.addColorStop(0.55, '#0F2E4D'); bg.addColorStop(1, '#0A1A33');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      for (let b = 0; b < 3; b++) {
        const baseY = h * (0.14 + b * 0.08);
        const ag = ctx.createLinearGradient(0, baseY - 24, 0, baseY + 90);
        ag.addColorStop(0, b === 0 ? 'rgba(61,245,194,0.24)' : 'rgba(77,194,255,0.20)');
        ag.addColorStop(1, 'rgba(77,194,255,0)');
        ctx.fillStyle = ag;
        ctx.beginPath(); ctx.moveTo(0, baseY);
        for (let x = 0; x <= w; x += 20) {
          ctx.lineTo(x, baseY + Math.sin((x / w) * Math.PI * 2.2 + t * (0.45 + b * 0.15) + b) * 26);
        }
        ctx.lineTo(w, baseY + 90); ctx.lineTo(0, baseY + 90); ctx.closePath(); ctx.fill();
      }
      ctx.fillStyle = 'rgba(217,245,255,0.58)';
      for (let i = 0; i < 34; i++) {
        const seed = i * 2.67;
        const px = w * ((seed * 0.39) % 1) + Math.sin(t * 0.9 + seed) * 12;
        const py = wrap(h * ((seed * 0.51) % 1), 22 + (i % 4) * 8, t, h + 20) - 10;
        ctx.beginPath(); ctx.arc(px, py, 1.6 + (i % 3) * 0.8, 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'hitfm') {
      const pulse = isPlaying ? 1 + 0.18 * Math.sin(t * 4.8) : 0.72;
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#05060B'); bg.addColorStop(0.5, '#100E1C'); bg.addColorStop(1, '#06070D');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const p1 = ctx.createRadialGradient(w * 0.18, h * 0.24, 10, w * 0.18, h * 0.24, 260);
      p1.addColorStop(0, `rgba(255,26,87,${0.30 * pulse})`); p1.addColorStop(1, 'rgba(255,26,87,0)');
      ctx.fillStyle = p1; ctx.beginPath(); ctx.arc(w * 0.18, h * 0.24, 260, 0, Math.PI * 2); ctx.fill();

      const p2 = ctx.createRadialGradient(w * 0.84, h * 0.74, 10, w * 0.84, h * 0.74, 280);
      p2.addColorStop(0, `rgba(0,230,255,${0.24 * pulse})`); p2.addColorStop(1, 'rgba(0,230,255,0)');
      ctx.fillStyle = p2; ctx.beginPath(); ctx.arc(w * 0.84, h * 0.74, 280, 0, Math.PI * 2); ctx.fill();

      for (let i = 0; i < 48; i++) {
        const x = (w / 48) * i + 6;
        const maj = i % 5 === 0;
        const th = maj ? 18 : 8;
        ctx.fillStyle = `rgba(255,255,255,${maj ? 0.14 : 0.06})`;
        ctx.fillRect(x, h * 0.18 - th / 2, 1.4, th);
      }

      for (let wIdx = 0; wIdx < 3; wIdx++) {
        const freq = 1.6 + wIdx * 0.55;
        const amp = (isPlaying ? 30 : 12) - wIdx * 6;
        const speed = (isPlaying ? 2.4 : 0.8) + wIdx * 0.5;
        const baseY = h * (0.48 + wIdx * 0.03);
        ctx.beginPath();
        for (let x = 0; x <= w; x += 10) {
          const norm = x / w;
          const env = Math.sin(norm * Math.PI);
          const y = baseY + Math.sin(norm * Math.PI * 2 * freq + t * speed) * env * amp;
          if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.strokeStyle = wIdx === 0 ? 'rgba(255,36,92,0.34)' : wIdx === 1 ? 'rgba(0,235,255,0.28)' : 'rgba(255,255,255,0.12)';
        ctx.lineWidth = wIdx === 0 ? 2.4 : 1.5;
        ctx.stroke();
      }
      return;
    }

    if (themeId === 'midnightVinyl') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#0B090D'); bg.addColorStop(0.5, '#1C1317'); bg.addColorStop(1, '#0D090B');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);

      const br = 0.24 + 0.05 * Math.sin(t * 0.9);
      const gl = ctx.createRadialGradient(w * 0.5, h * 0.30, 14, w * 0.5, h * 0.30, 290);
      gl.addColorStop(0, `rgba(245,158,77,${br})`); gl.addColorStop(1, 'rgba(245,158,77,0)');
      ctx.fillStyle = gl; ctx.beginPath(); ctx.arc(w * 0.5, h * 0.30, 290, 0, Math.PI * 2); ctx.fill();

      for (let i = 0; i < 28; i++) {
        const seed = i * 3.13;
        const px = w * ((seed * 0.43) % 1);
        const py = h * ((seed * 0.29) % 0.85);
        ctx.fillStyle = `rgba(255,224,179,${0.15 + 0.45 * Math.abs(Math.sin(t * 0.8 + seed))})`;
        ctx.beginPath(); ctx.arc(px, py, 1.3 + (i % 2) * 0.8, 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    if (themeId === 'kyotoSakura') {
      const bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#F5D1E0'); bg.addColorStop(0.5, '#FCEDF2'); bg.addColorStop(1, '#F7E0EB');
      ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);
      for (let i = 0; i < 26; i++) {
        const seed = i * 1.97;
        const px = wrap(w * ((seed * 0.37) % 1), 18, t, w + 40) - 20;
        const py = wrap(h * ((seed * 0.53) % 1), 16 + (i % 4) * 6, t, h + 30) - 15;
        ctx.fillStyle = i % 2 === 0 ? 'rgba(240,133,168,0.46)' : 'rgba(255,255,255,0.72)';
        ctx.beginPath(); ctx.ellipse(px, py, 5.5, 3, Math.sin(t * 0.9 + seed), 0, Math.PI * 2); ctx.fill();
      }
      return;
    }

    // morningMist
    const bg = ctx.createLinearGradient(0, 0, w, h);
    bg.addColorStop(0, '#D6E8F7'); bg.addColorStop(0.5, '#F0F7FC'); bg.addColorStop(1, '#E0EDF7');
    ctx.fillStyle = bg; ctx.fillRect(0, 0, w, h);
    const c1x = w * 0.22 + Math.sin(t * 0.3) * 24;
    const g1 = ctx.createRadialGradient(c1x, h * 0.26, 12, c1x, h * 0.26, 260);
    g1.addColorStop(0, 'rgba(138,199,245,0.30)'); g1.addColorStop(1, 'rgba(138,199,245,0)');
    ctx.fillStyle = g1; ctx.beginPath(); ctx.arc(c1x, h * 0.26, 260, 0, Math.PI * 2); ctx.fill();
    const c2x = w * 0.80 + Math.cos(t * 0.25) * 22;
    const g2 = ctx.createRadialGradient(c2x, h * 0.72, 12, c2x, h * 0.72, 280);
    g2.addColorStop(0, 'rgba(143,214,219,0.26)'); g2.addColorStop(1, 'rgba(143,214,219,0)');
    ctx.fillStyle = g2; ctx.beginPath(); ctx.arc(c2x, h * 0.72, 280, 0, Math.PI * 2); ctx.fill();
  }

  window.AuraThemes = {
    THEME_GROUPS,
    THEMES,
    byId: (id) => THEMES.find((t) => t.id === id) || THEMES[0],
    renderScene
  };
})();
