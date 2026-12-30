(function () {
  const EQ_BANDS = [60, 230, 910, 3600, 8000, 14000];
  const EQ_LABELS = ['60Hz', '230Hz', '910Hz', '3.6k', '8k', '14k'];

  const EQ_PRESETS = [
    { id: 'flat', label: '原声', gains: [0, 0, 0, 0, 0, 0], reverb: 0 },
    { id: 'hitfm', label: 'HitFM 动感', gains: [5, 2.5, -1, 3, 5.5, 4], reverb: 0.08 },
    { id: 'vocal', label: '人声清晰', gains: [-2, 1.5, 4.5, 4, 1, -1], reverb: 0 },
    { id: 'bass', label: '重低音', gains: [7.5, 5, 1, -0.5, 0.5, 1], reverb: 0 },
    { id: 'night', label: '深夜暖声', gains: [3, 2.5, 1, -1.5, -3.5, -4.5], reverb: 0.12 },
    { id: 'hall', label: '音乐厅', gains: [2.5, 1.5, 0, 2, 3.5, 4], reverb: 0.28 }
  ];

  const AMBIENT_MODES = [
    { id: 'off', label: '关闭', hint: '纯净收听', icon: '🔇' },
    { id: 'breeze', label: '轻风草地', hint: '适合宫崎骏/纳格兰', icon: '🌬️' },
    { id: 'rain', label: '细雨窗台', hint: '适合雨夜听台', icon: '🌧️' },
    { id: 'fireplace', label: '暖炉微火', hint: '适合深夜暖声', icon: '🔥' },
    { id: 'vinyl', label: '复古黑胶', hint: '适合怀旧与 HitFM', icon: '💿' }
  ];

  class SoundFX {
    constructor(audioEl) {
      this.audioEl = audioEl;
      this.ctx = null;
      this.mediaSource = null;
      this.filters = [];
      this.dryGain = null;
      this.wetGain = null;
      this.convolver = null;
      this.masterGain = null;
      this.ambientGain = null;
      this.ambientNode = null;

      this.eqEnabled = true;
      this.presetId = 'flat';
      this.gains = [0, 0, 0, 0, 0, 0];
      this.reverbMix = 0;
      this.ambientMode = 'off';
      this.ambientVolume = 0.26;
      this.fadeMultiplier = 1.0;

      // Ambient synth state
      this._rng = 0x13579BDF;
      this._b0 = 0; this._b1 = 0; this._b2 = 0; this._b3 = 0; this._b4 = 0; this._b5 = 0; this._b6 = 0;
      this._lp1 = 0; this._lp2 = 0; this._lpR = 0; this._lfo = 0; this._env = 0;
    }

    ensureContext() {
      if (this.ctx) {
        if (this.ctx.state === 'suspended') {
          this.ctx.resume().catch(() => {});
        }
        return;
      }
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;

      const ctx = new AC();
      this.ctx = ctx;

      try {
        this.mediaSource = ctx.createMediaElementSource(this.audioEl);
      } catch (_) {
        this.mediaSource = null;
      }

      this.filters = EQ_BANDS.map((freq) => {
        const f = ctx.createBiquadFilter();
        f.type = 'peaking';
        f.frequency.value = freq;
        f.Q.value = 1.0;
        f.gain.value = 0;
        return f;
      });

      this.dryGain = ctx.createGain();
      this.wetGain = ctx.createGain();
      this.masterGain = ctx.createGain();
      this.convolver = ctx.createConvolver();
      this.convolver.buffer = this._createImpulseResponse(ctx, 2.0, 2.6);

      if (this.mediaSource) {
        let node = this.mediaSource;
        for (const f of this.filters) {
          node.connect(f);
          node = f;
        }
        node.connect(this.dryGain);
        node.connect(this.convolver);
        this.convolver.connect(this.wetGain);
        this.dryGain.connect(this.masterGain);
        this.wetGain.connect(this.masterGain);
        this.masterGain.connect(ctx.destination);
      }

      this.ambientGain = ctx.createGain();
      this.ambientGain.gain.value = 0;
      this.ambientGain.connect(ctx.destination);

      this.applyEQ();
      this.applyReverb();
      this.applyFade();
      if (this.ambientMode !== 'off') {
        this._ensureAmbientProcessor();
      }
    }

    _createImpulseResponse(ctx, duration, decay) {
      const length = Math.floor(ctx.sampleRate * duration);
      const impulse = ctx.createBuffer(2, length, ctx.sampleRate);
      for (let ch = 0; ch < 2; ch++) {
        const data = impulse.getChannelData(ch);
        for (let i = 0; i < length; i++) {
          data[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / length, decay);
        }
      }
      return impulse;
    }

    _ensureAmbientProcessor() {
      if (!this.ctx || this.ambientNode) return;
      const sr = this.ctx.sampleRate;
      const node = this.ctx.createScriptProcessor(2048, 0, 2);
      const self = this;

      node.onaudioprocess = (ev) => {
        const outL = ev.outputBuffer.getChannelData(0);
        const outR = ev.outputBuffer.getChannelData(1);
        const mode = self.ambientMode;
        if (mode === 'off') {
          outL.fill(0);
          outR.fill(0);
          return;
        }
        for (let i = 0; i < outL.length; i++) {
          let x = self._rng;
          x ^= x << 13;
          x ^= x >>> 17;
          x ^= x << 5;
          self._rng = x | 0;
          const w = self._rng / 2147483647.0;

          self._b0 = 0.99886 * self._b0 + w * 0.0555179;
          self._b1 = 0.99332 * self._b1 + w * 0.0750759;
          self._b2 = 0.96900 * self._b2 + w * 0.1538520;
          self._b3 = 0.86650 * self._b3 + w * 0.3104856;
          self._b4 = 0.55000 * self._b4 + w * 0.5329522;
          self._b5 = -0.7616 * self._b5 - w * 0.0168980;
          const p = (self._b0 + self._b1 + self._b2 + self._b3 + self._b4 + self._b5 + self._b6 + w * 0.5362) * 0.11;
          self._b6 = w * 0.115926;

          self._lfo += 1 / sr;
          if (self._lfo > 1000) self._lfo -= 1000;

          let l = 0, r = 0;
          if (mode === 'breeze') {
            const sw = 0.55 + 0.45 * Math.sin(self._lfo * 0.42) * Math.sin(self._lfo * 0.17 + 0.8);
            const cut = 0.035 + 0.045 * sw;
            self._lp1 += cut * (p - self._lp1);
            self._lp2 += cut * 0.8 * (self._lp1 - self._lp2);
            self._lpR += cut * (0.95 + 0.02 * Math.sin(self._lfo * 0.31)) * (p - self._lpR);
            l = self._lp2 * 1.4 * sw;
            r = self._lpR * 1.3 * sw;
          } else if (mode === 'rain') {
            self._lp1 += 0.22 * (p - self._lp1);
            const hiss = (w - self._lp1) * 0.10;
            if ((self._rng & 0x3FFF) === 1) self._env = 0.45;
            self._env *= 0.992;
            const drop = self._env * w * 0.28;
            l = self._lp1 * 0.65 + hiss + drop;
            r = self._lp1 * 0.62 - hiss * 0.8 + drop * 0.7;
          } else if (mode === 'fireplace') {
            self._lp1 += 0.018 * (p - self._lp1);
            self._lp2 += 0.012 * (self._lp1 - self._lp2);
            if ((self._rng & 0x7FFF) === 7) self._env = 0.85;
            self._env *= 0.982;
            const pop = self._env * w * 0.6;
            l = self._lp2 * 2.1 + pop * 0.35;
            r = self._lp2 * 2.0 + pop * 0.22;
          } else if (mode === 'vinyl') {
            self._lp1 += 0.14 * (p - self._lp1);
            if ((self._rng & 0xFFFF) === 3) self._env = 0.55;
            self._env *= 0.94;
            const tick = self._env * w * 0.22;
            l = self._lp1 * 0.22 + tick;
            r = l * 0.96;
          }
          outL[i] = Math.max(-0.95, Math.min(0.95, l));
          outR[i] = Math.max(-0.95, Math.min(0.95, r));
        }
      };

      node.connect(this.ambientGain);
      this.ambientNode = node;
    }

    applyEQ() {
      if (!this.filters.length) return;
      this.filters.forEach((f, idx) => {
        f.gain.value = this.eqEnabled ? (this.gains[idx] || 0) : 0;
      });
    }

    applyReverb() {
      if (!this.dryGain || !this.wetGain) return;
      const wet = this.eqEnabled ? Math.max(0, Math.min(0.45, this.reverbMix)) : 0;
      this.wetGain.gain.value = wet;
      this.dryGain.gain.value = 1 - wet * 0.35;
    }

    applyFade() {
      if (this.masterGain) {
        this.masterGain.gain.value = this.fadeMultiplier;
      }
      if (this.ambientGain) {
        this.ambientGain.gain.value = this.ambientMode === 'off' ? 0 : this.ambientVolume * this.fadeMultiplier;
      }
      this.audioEl.volume = Math.max(0, Math.min(1, this.fadeMultiplier));
    }

    setPreset(presetId) {
      const p = EQ_PRESETS.find((x) => x.id === presetId);
      if (!p) return;
      this.presetId = p.id;
      this.gains = [...p.gains];
      this.reverbMix = p.reverb;
      this.eqEnabled = true;
      this.applyEQ();
      this.applyReverb();
    }

    setBand(index, gain) {
      this.gains[index] = Math.max(-12, Math.min(12, Number(gain) || 0));
      this.presetId = 'custom';
      this.applyEQ();
    }

    setReverb(val) {
      this.reverbMix = Math.max(0, Math.min(0.38, Number(val) || 0));
      this.applyReverb();
    }

    setAmbient(modeId) {
      this.ambientMode = modeId;
      if (modeId !== 'off') {
        this.ensureContext();
        this._ensureAmbientProcessor();
      }
      this.applyFade();
    }

    setAmbientVolume(v) {
      this.ambientVolume = Math.max(0.05, Math.min(0.85, Number(v) || 0.25));
      this.applyFade();
    }

    setFade(ratio) {
      this.fadeMultiplier = Math.max(0, Math.min(1, ratio));
      this.applyFade();
    }

    serialize() {
      return {
        eqEnabled: this.eqEnabled,
        presetId: this.presetId,
        gains: this.gains,
        reverbMix: this.reverbMix,
        ambientMode: this.ambientMode,
        ambientVolume: this.ambientVolume
      };
    }

    restore(data) {
      if (!data) return;
      if (typeof data.eqEnabled === 'boolean') this.eqEnabled = data.eqEnabled;
      if (data.presetId) this.presetId = data.presetId;
      if (Array.isArray(data.gains) && data.gains.length === 6) this.gains = data.gains;
      if (typeof data.reverbMix === 'number') this.reverbMix = data.reverbMix;
      if (data.ambientMode) this.ambientMode = data.ambientMode;
      if (typeof data.ambientVolume === 'number') this.ambientVolume = data.ambientVolume;
      this.applyEQ();
      this.applyReverb();
      this.applyFade();
    }
  }

  window.AuraFX = { EQ_BANDS, EQ_LABELS, EQ_PRESETS, AMBIENT_MODES, SoundFX };
})();
