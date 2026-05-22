// primitives.jsx — small shared components used across mobile/web/coop.

const { useState, useEffect, useRef } = React;

// ─────────── Pill / Chip / Badge ───────────
function Pill({ tone = "neutral", soft = true, size = "md", children, style, ...rest }) {
  const tones = {
    neutral: { bg: "var(--surface-sunk)",  fg: "var(--ink-2)" },
    primary: { bg: "var(--primary-soft)",  fg: "var(--primary)" },
    accent:  { bg: "var(--accent-soft)",   fg: "var(--accent-ink)" },
    good:    { bg: "var(--good-soft)",     fg: "var(--good)" },
    warn:    { bg: "var(--warn-soft)",     fg: "color-mix(in oklch, var(--warn) 65%, var(--ink))" },
    bad:     { bg: "var(--bad-soft)",      fg: "var(--bad)" },
    voice:   { bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))" },
    info:    { bg: "var(--info-soft, var(--primary-soft))",  fg: "var(--info, var(--primary))" },
  }[tone] || { bg: "var(--surface-sunk)", fg: "var(--ink-2)" };
  const padY = size === "sm" ? 2 : 4;
  const padX = size === "sm" ? 8 : 10;
  const fz = size === "sm" ? 11 : 12;
  return (
    <span style={{
      display: "inline-flex", alignItems: "center", gap: 4,
      padding: `${padY}px ${padX}px`, borderRadius: 999,
      background: soft ? tones.bg : tones.fg,
      color: soft ? tones.fg : tones.bg,
      fontSize: fz, fontWeight: 600, lineHeight: 1.2,
      letterSpacing: 0.01, ...style,
    }} {...rest}>{children}</span>
  );
}

// Tiny dot indicator
function Dot({ tone = "neutral", size = 8, style }) {
  const c = { neutral: "var(--ink-4)", good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)", primary: "var(--primary)" }[tone] || "var(--ink-4)";
  return <span style={{ width: size, height: size, borderRadius: 999, background: c, display: "inline-block", flexShrink: 0, ...style }} />;
}

// ─────────── Card ───────────
function Card({ children, style, pad = 16, sunken = false, ...rest }) {
  return (
    <div style={{
      background: sunken ? "var(--surface-sunk)" : "var(--surface)",
      borderRadius: "var(--r-md)",
      padding: pad,
      boxShadow: sunken ? "none" : "var(--shadow-1)",
      border: "0.5px solid var(--border)",
      ...style,
    }} {...rest}>{children}</div>
  );
}

// ─────────── Buttons ───────────
function Btn({ tone = "primary", size = "md", icon, children, style, full, ...rest }) {
  const isPrimary = tone === "primary";
  const isGhost = tone === "ghost";
  const padY = size === "sm" ? 8 : size === "lg" ? 16 : 12;
  const padX = size === "sm" ? 12 : size === "lg" ? 22 : 16;
  const fz = size === "sm" ? 13 : size === "lg" ? 16 : 14;
  return (
    <button style={{
      display: "inline-flex", alignItems: "center", justifyContent: "center", gap: 8,
      padding: `${padY}px ${padX}px`,
      borderRadius: 999,
      background: isPrimary ? "var(--primary)" : isGhost ? "transparent" : "var(--surface)",
      color: isPrimary ? "var(--primary-ink)" : "var(--ink)",
      border: isPrimary ? "0" : isGhost ? "0" : "1px solid var(--border)",
      fontSize: fz, fontWeight: 600, letterSpacing: -0.1,
      width: full ? "100%" : undefined,
      cursor: "pointer",
      boxShadow: isPrimary ? "0 1px 0 oklch(100% 0 0 / 0.15) inset, 0 2px 6px oklch(20% 0.020 145 / 0.18)" : undefined,
      ...style,
    }} {...rest}>
      {icon}
      {children}
    </button>
  );
}

// ─────────── Money label (plain-language, big) ───────────
function MoneyLabel({ label, amount, tone = "neutral", small = false, sub, currency = "₦" }) {
  const fmt = (a) => Math.abs(Math.round(a)).toLocaleString("en-NG");
  return (
    <div>
      <div style={{
        fontSize: small ? 11 : 12, fontWeight: 600, letterSpacing: 0.04,
        textTransform: "uppercase", color: "var(--ink-3)",
      }}>{label}</div>
      <div className="tnum" style={{
        marginTop: small ? 2 : 4,
        fontSize: small ? 20 : 28,
        fontFamily: "var(--font-display)", fontWeight: 700,
        letterSpacing: -0.5, lineHeight: 1.1,
        color: tone === "good" ? "var(--good)" : tone === "bad" ? "var(--bad)" : tone === "warn" ? "var(--warn)" : "var(--ink)",
      }}>
        <span style={{ fontSize: "0.6em", marginRight: 2, color: "var(--ink-3)" }}>{currency}</span>
        {amount < 0 ? "−" : ""}{fmt(amount)}
      </div>
      {sub && <div style={{ marginTop: 2, fontSize: 12, color: "var(--ink-3)" }}>{sub}</div>}
    </div>
  );
}

// ─────────── Progress bar (status-aware) ───────────
function Progress({ value, max = 100, tone = "good", height = 6, showLabel = false, expected }) {
  const pct = Math.max(0, Math.min(100, (value / max) * 100));
  const c = { good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)", primary: "var(--primary)" }[tone] || "var(--good)";
  return (
    <div style={{ position: "relative", height, background: "var(--surface-sunk)", borderRadius: 999, overflow: "hidden" }}>
      <div style={{ width: `${pct}%`, height: "100%", background: c, borderRadius: 999, transition: "width .3s" }} />
      {expected != null && (
        <div style={{
          position: "absolute", top: -2, bottom: -2,
          left: `${Math.max(0, Math.min(100, (expected / max) * 100))}%`,
          width: 1.5, background: "var(--ink-2)", opacity: 0.55,
        }} />
      )}
    </div>
  );
}

// ─────────── Sparkline ───────────
function Sparkline({ values, w = 60, h = 20, tone = "primary", area = true }) {
  const max = Math.max(...values), min = Math.min(...values);
  const range = max - min || 1;
  const step = w / (values.length - 1);
  const pts = values.map((v, i) => `${i * step},${h - ((v - min) / range) * (h - 2) - 1}`).join(" ");
  const fill = `M0,${h} L${pts.split(" ").join(" L")} L${w},${h} Z`;
  const stroke = `M${pts.split(" ").join(" L")}`;
  const c = { good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)", primary: "var(--primary)" }[tone] || "var(--primary)";
  return (
    <svg width={w} height={h} className="spark" viewBox={`0 0 ${w} ${h}`} preserveAspectRatio="none">
      {area && <path d={fill} fill={c} opacity="0.14" />}
      <path d={stroke} fill="none" stroke={c} strokeWidth="1.4" strokeLinejoin="round" strokeLinecap="round" />
    </svg>
  );
}

// ─────────── Avatar (initials + tone) ───────────
function Avatar({ name, size = 36, photo, tone }) {
  const initials = (name || "").split(" ").map(w => w[0]).slice(0, 2).join("").toUpperCase();
  // Deterministic hue from name
  let hue = 0;
  for (const ch of (name || "")) hue = (hue * 31 + ch.charCodeAt(0)) % 360;
  const bg = tone || `oklch(82% 0.060 ${hue})`;
  const fg = `oklch(28% 0.060 ${hue})`;
  return (
    <div style={{
      width: size, height: size, borderRadius: 999, background: bg, color: fg,
      display: "flex", alignItems: "center", justifyContent: "center",
      fontWeight: 600, fontSize: size * 0.36, flexShrink: 0,
      fontFamily: "var(--font-display)",
    }}>{initials}</div>
  );
}

// ─────────── Picture-menu tile (large, low-literacy friendly) ───────────
function PictureTile({ icon, label, sub, onClick, active = false, badge, tone = "neutral" }) {
  const palette = {
    primary: { bg: "var(--primary-soft)", fg: "var(--primary)" },
    accent:  { bg: "var(--accent-soft)", fg: "var(--accent-ink)" },
    good:    { bg: "var(--good-soft)", fg: "var(--good)" },
    warn:    { bg: "var(--warn-soft)", fg: "var(--warn)" },
    voice:   { bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))" },
    neutral: { bg: "var(--surface-sunk)", fg: "var(--ink-2)" },
  }[tone] || { bg: "var(--surface-sunk)", fg: "var(--ink-2)" };
  return (
    <button onClick={onClick} style={{
      position: "relative",
      width: "100%", padding: "14px 12px",
      background: active ? palette.fg : "var(--surface)",
      color: active ? palette.bg : "var(--ink)",
      borderRadius: "var(--r-md)",
      border: "1px solid var(--border)",
      display: "flex", flexDirection: "column", alignItems: "center", gap: 8,
      cursor: "pointer",
      boxShadow: "var(--shadow-1)",
      textAlign: "center", minHeight: 96,
    }}>
      <div style={{
        width: 44, height: 44, borderRadius: 12,
        background: active ? "color-mix(in oklch, #fff 18%, transparent)" : palette.bg,
        color: active ? "#fff" : palette.fg,
        display: "flex", alignItems: "center", justifyContent: "center",
      }}>
        {icon}
      </div>
      <div style={{ fontSize: 13, fontWeight: 600, lineHeight: 1.2 }}>{label}</div>
      {sub && <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{sub}</div>}
      {badge && <div style={{
        position: "absolute", top: 8, right: 8,
        fontSize: 10, padding: "2px 6px", borderRadius: 999,
        background: "var(--bad)", color: "#fff", fontWeight: 700,
      }}>{badge}</div>}
    </button>
  );
}

// ─────────── Status pill (good/warn/bad) ───────────
function StatusPill({ tone, label, icon }) {
  return <Pill tone={tone}>{icon}<span>{label}</span></Pill>;
}

// ─────────── Voice waveform (animated bars) ───────────
function VoiceWaveform({ active = false, color = "var(--voice, var(--primary))", bars = 36, height = 28 }) {
  const [tick, setTick] = useState(0);
  useEffect(() => {
    if (!active) return;
    const id = setInterval(() => setTick(t => t + 1), 90);
    return () => clearInterval(id);
  }, [active]);
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 2.5, height, width: "100%", justifyContent: "center" }}>
      {Array.from({ length: bars }).map((_, i) => {
        // Pseudo-random but stable per-bar amplitude
        const seed = Math.sin((i + 1) * 12.345 + tick * 0.7) * 0.5 + 0.5;
        const seed2 = Math.sin((i + 1) * 5.21 + tick * 0.3) * 0.5 + 0.5;
        const a = active ? (seed * 0.7 + seed2 * 0.3) : 0.18 + Math.sin(i) * 0.06;
        return (
          <div key={i} style={{
            width: 3, height: `${Math.max(8, a * height)}px`,
            borderRadius: 2, background: color,
            opacity: active ? 0.65 + a * 0.35 : 0.35,
            transition: "height .2s, opacity .2s",
          }} />
        );
      })}
    </div>
  );
}

// ─────────── Photo placeholder (matches CSS class) ───────────
function PhotoPlaceholder({ label = "PHOTO", style }) {
  return <div className="photo-placeholder" data-label={label} style={style} />;
}

// ─────────── Sync state banner ───────────
function SyncBanner({ online = true, pending = 0 }) {
  if (online && !pending) {
    return (
      <div style={{
        display: "flex", alignItems: "center", gap: 6,
        padding: "6px 12px", background: "var(--good-soft)", color: "var(--good)",
        borderRadius: 999, fontSize: 11, fontWeight: 600,
      }}>
        <Dot tone="good" size={6} />
        All saved
      </div>
    );
  }
  if (!online) {
    return (
      <div style={{
        display: "flex", alignItems: "center", gap: 6,
        padding: "6px 12px", background: "var(--warn-soft)",
        color: "color-mix(in oklch, var(--warn) 60%, var(--ink))",
        borderRadius: 999, fontSize: 11, fontWeight: 600,
      }}>
        <IcWifiOff size={12} />
        Offline · {pending} saved on this phone
      </div>
    );
  }
  return (
    <div style={{
      display: "flex", alignItems: "center", gap: 6,
      padding: "6px 12px", background: "var(--primary-soft)", color: "var(--primary)",
      borderRadius: 999, fontSize: 11, fontWeight: 600,
    }}>
      <IcSync size={12} />
      Syncing {pending}…
    </div>
  );
}

// ─────────── Section header ───────────
function SectionHead({ title, action, sub }) {
  return (
    <div style={{
      display: "flex", alignItems: "flex-end", justifyContent: "space-between",
      gap: 12, marginBottom: 10,
    }}>
      <div>
        <div style={{ fontSize: 15, fontWeight: 700, color: "var(--ink)", letterSpacing: -0.2 }}>{title}</div>
        {sub && <div style={{ fontSize: 12, color: "var(--ink-3)", marginTop: 2 }}>{sub}</div>}
      </div>
      {action}
    </div>
  );
}

// ─────────── Logo — uses real Gitako wordmark with SVG fallback ───────────
function GitakoLogo({ size = 22, mono = false, color, asset = true }) {
  const c = color || (mono ? "currentColor" : "var(--primary)");
  if (asset && !mono) {
    // Logo aspect ratio: 1138×438 ≈ 2.6:1
    return (
      <span style={{ display: "inline-flex", alignItems: "center" }}>
        <img src="assets/gitako-logo.png" alt="Gitako" height={size * 1.05}
             style={{ display: "block", height: size * 1.05, width: "auto" }}/>
      </span>
    );
  }
  // SVG fallback — used for monochrome contexts or when asset is disabled
  return (
    <span style={{ display: "inline-flex", alignItems: "center", gap: 8 }}>
      <svg width={size * 1.15} height={size} viewBox="0 0 28 24" fill="none">
        <path d="M22 6c0-2-1.5-4-4-4-5 0-13 4-13 12s7 8 10 8c3.5 0 7-2 7-6h-8" stroke={c} strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round"/>
        <circle cx="22" cy="16" r="1.6" fill={c}/>
      </svg>
      <span style={{
        fontFamily: "var(--font-display)", fontSize: size * 0.95, fontWeight: 700,
        letterSpacing: -0.5, color: c,
      }}>Gitako</span>
    </span>
  );
}

// ─────────── Activity icon resolver ───────────
function ActivityIcon({ name, size = 20 }) {
  const map = {
    chicken: IcChicken, sprout: IcSprout, leaf: IcLeaf, water: IcWater,
    seed: IcSeed, tractor: IcTractor, cart: IcCart, syringe: IcSyringe,
    scale: IcScale, egg: IcEgg, vet: IcVet, warn: IcWarn, weather: IcWeather,
    sun: IcSun, rain: IcRain, more: IcMore, team: IcTeam, bag: IcBag, fish: IcFish, cow: IcCow,
  };
  const C = map[name] || IcLeaf;
  return <C size={size} />;
}

Object.assign(window, {
  Pill, Dot, Card, Btn, MoneyLabel, Progress, Sparkline, Avatar,
  PictureTile, StatusPill, VoiceWaveform, PhotoPlaceholder, SyncBanner,
  SectionHead, GitakoLogo, ActivityIcon,
});
