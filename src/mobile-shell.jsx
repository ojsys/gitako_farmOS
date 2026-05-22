// mobile-shell.jsx — phone frame wrapper, tab bar, page header.
// Renders content INSIDE the iOS frame (no status bar — that comes from IOSDevice).

const { useState: useStateSh } = React;

// ─────────── Tab bar (5 tabs) ───────────
function MobileTabBar({ active, onChange }) {
  const tabs = [
    { id: "home",    label: "Today",      icon: IcHome },
    { id: "plan",    label: "Plan",       icon: IcCalendar },
    { id: "record",  label: "",           icon: IcMic,    primary: true },
    { id: "money",   label: "Money",      icon: IcCoins },
    { id: "more",    label: "More",       icon: IcMore },
  ];
  return (
    <div style={{
      position: "absolute", left: 0, right: 0, bottom: 0,
      paddingBottom: 28, paddingTop: 8,
      background: "color-mix(in oklch, var(--surface) 90%, transparent)",
      backdropFilter: "blur(14px) saturate(140%)",
      WebkitBackdropFilter: "blur(14px) saturate(140%)",
      borderTop: "0.5px solid var(--hairline)",
      display: "flex", justifyContent: "space-around", alignItems: "center",
      zIndex: 50,
    }}>
      {tabs.map(t => {
        const Ic = t.icon;
        const on = active === t.id;
        if (t.primary) {
          return (
            <button key={t.id} onClick={() => onChange(t.id)} style={{
              width: 56, height: 56, borderRadius: 999,
              background: "var(--primary)", color: "var(--primary-ink)",
              border: 0, display: "flex", alignItems: "center", justifyContent: "center",
              marginTop: -20,
              boxShadow: "0 1px 0 oklch(100% 0 0 / 0.2) inset, 0 8px 18px oklch(20% 0.030 145 / 0.28)",
            }}>
              <Ic size={26} stroke={2}/>
            </button>
          );
        }
        return (
          <button key={t.id} onClick={() => onChange(t.id)} style={{
            background: "transparent", border: 0, padding: "4px 6px",
            display: "flex", flexDirection: "column", alignItems: "center", gap: 2,
            color: on ? "var(--primary)" : "var(--ink-3)",
            fontSize: 10, fontWeight: 600, letterSpacing: 0.02,
            minWidth: 52,
          }}>
            <Ic size={22} stroke={on ? 2 : 1.7}/>
            <span>{t.label}</span>
          </button>
        );
      })}
    </div>
  );
}

// ─────────── Page header (title + leading icon + trailing actions) ───────────
function PageHeader({ greeting, name, action, location, syncState }) {
  return (
    <div style={{ padding: "60px 18px 14px", display: "flex", alignItems: "flex-start", gap: 12 }}>
      <Avatar name={name} size={42} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 13, color: "var(--ink-3)", fontWeight: 500 }}>{greeting}</div>
        <div style={{ fontSize: 19, fontWeight: 700, letterSpacing: -0.4, lineHeight: 1.15 }}>{name}</div>
        {location && (
          <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2, display: "flex", alignItems: "center", gap: 4 }}>
            <IcLocation size={10} />{location}
          </div>
        )}
      </div>
      {syncState}
      {action}
    </div>
  );
}

// ─────────── Generic top bar (back button + title) ───────────
function TopBar({ title, onBack, right }) {
  return (
    <div style={{ padding: "56px 14px 12px", display: "flex", alignItems: "center", gap: 8 }}>
      {onBack && (
        <button onClick={onBack} style={{
          width: 36, height: 36, borderRadius: 999, background: "var(--surface)",
          border: "1px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center",
        }}>
          <IcBack size={18} />
        </button>
      )}
      <div style={{ flex: 1, fontSize: 17, fontWeight: 700, letterSpacing: -0.3 }}>{title}</div>
      {right}
    </div>
  );
}

// ─────────── Phone — outer chrome wrapping a screen ───────────
function Phone({ children, dark = false, scale = 1, w = 402, h = 874 }) {
  return (
    <div style={{
      width: w * scale, height: h * scale,
      position: "relative", flexShrink: 0,
    }}>
      <div style={{
        position: "absolute", inset: 0,
        transform: `scale(${scale})`, transformOrigin: "top left",
        width: w, height: h,
      }}>
        <IOSDevice width={w} height={h} dark={dark}>
          <div data-theme-mount style={{ height: "100%", width: "100%", background: "var(--bg)", position: "relative", overflow: "hidden" }}>
            {children}
          </div>
        </IOSDevice>
      </div>
    </div>
  );
}

// ─────────── Scroll area inside phone (allow content scroll, leave tab bar fixed) ───────────
function PhoneScroll({ children, padBottom = 96, style }) {
  return (
    <div style={{
      position: "absolute", inset: 0, overflowY: "auto", overflowX: "hidden",
      paddingBottom: padBottom, ...style,
    }}>
      {children}
    </div>
  );
}

Object.assign(window, { MobileTabBar, PageHeader, TopBar, Phone, PhoneScroll });
