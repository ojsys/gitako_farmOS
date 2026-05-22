// canvas-identity.jsx — visual identity board: colors, type, components.

function IdentityBoard() {
  return (
    <div style={{ height: "100%", background: "var(--bg)", padding: 40, overflow: "hidden", fontFamily: "var(--font-display)" }}>
      <div style={{ display: "flex", alignItems: "baseline", justifyContent: "space-between", marginBottom: 28 }}>
        <div>
          <GitakoLogo size={28}/>
          <div style={{ fontSize: 12, color: "var(--ink-3)", marginTop: 8, letterSpacing: 0.04, textTransform: "uppercase", fontWeight: 600 }}>Visual identity · v0.1</div>
        </div>
        <div style={{ textAlign: "right", maxWidth: 380 }}>
          <div style={{ fontFamily: "var(--font-serif)", fontSize: 32, lineHeight: 1.1, letterSpacing: -0.5 }}>The farm OS for African farms.</div>
          <div style={{ fontSize: 13, color: "var(--ink-3)", marginTop: 6 }}>Plan · Do · Record · Evaluate — one operational loop, every enterprise.</div>
        </div>
      </div>

      {/* Three columns: Color · Type · Components */}
      <div style={{ display: "grid", gridTemplateColumns: "1.1fr 1.1fr 1fr", gap: 28 }}>
        {/* Color */}
        <div>
          <SwatchHead label="A · Cream" sub="Warm paper · deep forest · saffron"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 6 }}>
            <Swatch name="Primary"  hex="oklch(38% 0.085 158)" tag="forest"/>
            <Swatch name="Accent"   hex="oklch(72% 0.135 65)" tag="saffron"/>
            <Swatch name="Paper"    hex="oklch(97.5% 0.008 95)" dark/>
            <Swatch name="Ink"      hex="oklch(22% 0.018 150)"/>
          </div>

          <div style={{ height: 16 }}/>
          <SwatchHead label="B · Bright" sub="True white · emerald · terracotta"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 6 }}>
            <Swatch name="Primary"  hex="oklch(46% 0.140 158)" tag="emerald"/>
            <Swatch name="Accent"   hex="oklch(60% 0.170 32)"  tag="terracotta"/>
            <Swatch name="Paper"    hex="#fff" dark/>
            <Swatch name="Ink"      hex="oklch(16% 0 0)"/>
          </div>

          <div style={{ height: 16 }}/>
          <SwatchHead label="Semantic" sub="Status colors — shared by both"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 6 }}>
            <Swatch name="Good"    hex="oklch(53% 0.135 152)" tag="profitable"/>
            <Swatch name="Warn"    hex="oklch(72% 0.155 78)" tag="caution"/>
            <Swatch name="Bad"     hex="oklch(58% 0.190 28)" tag="loss"/>
            <Swatch name="Voice"   hex="oklch(60% 0.180 295)" tag="speak"/>
          </div>
        </div>

        {/* Type */}
        <div>
          <SwatchHead label="Typography" sub="Plus Jakarta Sans · JetBrains Mono · Instrument Serif"/>
          <div style={{ display: "grid", gap: 14 }}>
            <TypeRow size={48} family="serif" weight={400} label="A1 · display · serif">
              Today's Farm Work
            </TypeRow>
            <TypeRow size={28} weight={700} label="A2 · large title">
              You planned to make ₦2.19m.
            </TypeRow>
            <TypeRow size={20} weight={700} label="A3 · section">
              Money to Spend
            </TypeRow>
            <TypeRow size={14} weight={500} label="B · body">
              Top-dressing Block A with 3 bags of NPK 20-10-10. Total ₦92,000.
            </TypeRow>
            <TypeRow size={11} weight={600} label="C · caption · uppercase" upper>
              Pen 3 · Broilers · Batch 17
            </TypeRow>
            <TypeRow size={14} family="mono" weight={500} label="D · numbers · mono">
              ₦1,925,500 · 9.6712°N 7.9543°E
            </TypeRow>
          </div>
        </div>

        {/* Components */}
        <div>
          <SwatchHead label="Components" sub="Pills · cards · status · plain-language money"/>
          <div style={{ display: "grid", gap: 12 }}>
            <Card pad={14} sunken>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", marginBottom: 6, letterSpacing: 0.04, textTransform: "uppercase" }}>Pills</div>
              <div style={{ display: "flex", flexWrap: "wrap", gap: 4 }}>
                <Pill tone="good">On track</Pill>
                <Pill tone="warn">Watch</Pill>
                <Pill tone="bad">Off track</Pill>
                <Pill tone="primary">Today</Pill>
                <Pill tone="voice"><IcMic size={9}/>Voice</Pill>
                <Pill tone="accent">Critical</Pill>
              </div>
            </Card>
            <Card pad={14} sunken>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", marginBottom: 6, letterSpacing: 0.04, textTransform: "uppercase" }}>Plain-language money</div>
              <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10 }}>
                <MoneyLabel small label="Money to Spend"  amount={1650000}/>
                <MoneyLabel small label="Expected Profit" amount={2190000} tone="good"/>
              </div>
            </Card>
            <Card pad={14} sunken>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", marginBottom: 8, letterSpacing: 0.04, textTransform: "uppercase" }}>Voice</div>
              <VoiceWaveform active/>
            </Card>
            <Card pad={14} sunken>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", marginBottom: 6, letterSpacing: 0.04, textTransform: "uppercase" }}>Picture menu</div>
              <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 4 }}>
                <PictureTile icon={<IcChicken size={20}/>} label="Feed"     tone="accent"/>
                <PictureTile icon={<IcSyringe size={20}/>} label="Vaccine"  tone="primary"/>
                <PictureTile icon={<IcWarn size={20}/>}    label="Mortality" tone="warn"/>
              </div>
            </Card>
          </div>
        </div>
      </div>

      {/* Footer thesis */}
      <div style={{
        position: "absolute", left: 40, right: 40, bottom: 28,
        display: "flex", gap: 40, paddingTop: 14,
        borderTop: "0.5px solid var(--border)",
      }}>
        <ThesisRow icon={<IcMic size={20}/>} label="Speak don't type"
                   text="Voice + picture menus + photo. Low-literacy primary."/>
        <ThesisRow icon={<IcWifiOff size={20}/>} label="Offline first"
                   text="7-day write log. Sync resilient. Field-tested for 3G."/>
        <ThesisRow icon={<IcChart size={20}/>} label="Plain-language money"
                   text="No accounting jargon. 'Money to Spend.' 'Expected Profit.'"/>
        <ThesisRow icon={<IcShare size={20}/>} label="OS, not an app"
                   text="API + partner portal so banks, vets, buyers plug in."/>
      </div>
    </div>
  );
}

function SwatchHead({ label, sub }) {
  return (
    <div style={{ marginBottom: 10 }}>
      <div style={{ fontSize: 14, fontWeight: 700, letterSpacing: -0.2 }}>{label}</div>
      <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{sub}</div>
    </div>
  );
}

function Swatch({ name, hex, tag, dark }) {
  return (
    <div style={{ borderRadius: 6, overflow: "hidden", boxShadow: "var(--shadow-1)" }}>
      <div style={{
        height: 56, background: hex,
        borderBottom: dark ? "0.5px solid var(--border)" : "none",
      }}/>
      <div style={{ padding: "6px 8px", background: "var(--surface)" }}>
        <div style={{ fontSize: 10.5, fontWeight: 700 }}>{name}</div>
        <div style={{ fontSize: 9, color: "var(--ink-3)", fontFamily: "var(--font-mono)" }}>{tag || hex.replace("oklch(", "").replace(")", "")}</div>
      </div>
    </div>
  );
}

function TypeRow({ size, family = "display", weight = 500, label, upper, children }) {
  return (
    <div style={{ borderBottom: "0.5px solid var(--hairline)", paddingBottom: 8 }}>
      <div style={{ fontSize: 9.5, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase", marginBottom: 4 }}>{label}</div>
      <div style={{
        fontSize: size, fontWeight: weight, lineHeight: 1.15,
        fontFamily: family === "serif" ? "var(--font-serif)" : family === "mono" ? "var(--font-mono)" : "var(--font-display)",
        letterSpacing: size > 30 ? -0.6 : size > 18 ? -0.3 : 0,
        textTransform: upper ? "uppercase" : "none",
      }}>{children}</div>
    </div>
  );
}

function ThesisRow({ icon, label, text }) {
  return (
    <div style={{ display: "flex", gap: 10, flex: 1, alignItems: "flex-start" }}>
      <div style={{
        width: 32, height: 32, borderRadius: 8,
        background: "var(--primary-soft)", color: "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div>
        <div style={{ fontSize: 12, fontWeight: 700 }}>{label}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2, lineHeight: 1.4 }}>{text}</div>
      </div>
    </div>
  );
}

// ─────────── Loop diagram (full overview) ───────────
function LoopBoard() {
  const phases = [
    { id: "plan", label: "Plan", icon: <IcCalendar size={28}/>, color: "var(--good)",
      lines: ["Itemized budget", "Auto-generated calendar", "Expected ROI, break-even, yield"] },
    { id: "do", label: "Do", icon: <IcSun size={28}/>, color: "var(--accent)",
      lines: ["Today's Farm Work home", "Weather-aware suggestions", "Critical-task reminders"] },
    { id: "record", label: "Record", icon: <IcMic size={28}/>, color: "var(--voice, var(--primary))",
      lines: ["Voice + picture menu", "Photo · GPS · auto-fill", "Offline → supervisor approval"] },
    { id: "evaluate", label: "Evaluate", icon: <IcChart size={28}/>, color: "var(--primary)",
      lines: ["Plan-vs-actual story", "Per-block / per-pen variance", "PDF · WhatsApp · API"] },
  ];
  return (
    <div style={{ height: "100%", background: "var(--bg)", padding: 40, overflow: "hidden", fontFamily: "var(--font-display)" }}>
      <Pill tone="primary" soft size="sm">The unifying activity model</Pill>
      <div style={{ fontFamily: "var(--font-serif)", fontSize: 44, lineHeight: 1.05, letterSpacing: -0.8, marginTop: 10 }}>
        One operational loop. Every enterprise.
      </div>
      <div style={{ fontSize: 14, color: "var(--ink-3)", marginTop: 8, maxWidth: 720 }}>
        Crop, poultry, fish, herd, processing line — every Gitako module implements all four phases. This is what makes Gitako an OS and not a collection of features.
      </div>

      <div style={{ marginTop: 40, display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 16, position: "relative" }}>
        {/* connecting line */}
        <div style={{
          position: "absolute", top: 38, left: "12%", right: "12%", height: 2,
          background: "repeating-linear-gradient(to right, var(--ink-4) 0 6px, transparent 6px 12px)",
          opacity: 0.5,
        }}/>
        {phases.map((p, i) => (
          <Card key={p.id} pad={20} style={{ background: "var(--surface)", position: "relative" }}>
            <div style={{
              width: 76, height: 76, borderRadius: 22,
              background: `color-mix(in oklch, ${p.color} 12%, var(--surface))`,
              color: p.color,
              display: "flex", alignItems: "center", justifyContent: "center",
              marginBottom: 14, marginTop: -2,
            }}>{p.icon}</div>
            <div style={{ fontSize: 11, fontWeight: 700, letterSpacing: 0.06, textTransform: "uppercase", color: "var(--ink-3)" }}>Phase {i + 1}</div>
            <div style={{ fontFamily: "var(--font-serif)", fontSize: 32, letterSpacing: -0.5, lineHeight: 1.05, marginTop: 2 }}>{p.label}</div>
            <div style={{ marginTop: 10, display: "grid", gap: 6 }}>
              {p.lines.map(l => (
                <div key={l} style={{ display: "flex", gap: 8, fontSize: 12, color: "var(--ink-2)", alignItems: "flex-start" }}>
                  <Dot tone="neutral" size={5} style={{ marginTop: 6, background: p.color }}/>
                  <span>{l}</span>
                </div>
              ))}
            </div>
          </Card>
        ))}
      </div>

      <div style={{ marginTop: 36, display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 16 }}>
        <DataBox label="5 primitives" value="Farm · Enterprise · Activity · Inventory · Party"/>
        <DataBox label="14 cost categories" value="Plus extensible · per enterprise"/>
        <DataBox label="5 languages" value="English · Hausa · Yorùbá · Igbo · Pidgin"/>
        <DataBox label="Offline" value="7-day write log · resilient sync"/>
      </div>
    </div>
  );
}

function DataBox({ label, value }) {
  return (
    <div style={{ borderTop: "1px solid var(--ink)", paddingTop: 10 }}>
      <div style={{ fontFamily: "var(--font-serif)", fontSize: 22, letterSpacing: -0.4 }}>{label}</div>
      <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{value}</div>
    </div>
  );
}

Object.assign(window, { IdentityBoard, LoopBoard });
