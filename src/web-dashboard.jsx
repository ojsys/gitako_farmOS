// web-dashboard.jsx — Commercial owner web dashboard (PRD §6 M8).
// Multi-farm rollup, per-enterprise P&L, block layouts, calendar, team.

const { useState: useStateWeb } = React;

// ─────────── Web shell ───────────
function WebShell({ title, sidebar, children, sub, persona = "commercial" }) {
  const navItems = persona === "commercial" ? [
    { id: "dash",   icon: IcHome,     label: "Dashboard",    active: true },
    { id: "ent",    icon: IcLayers,   label: "Enterprises" },
    { id: "cal",    icon: IcCalendar, label: "Calendar" },
    { id: "rec",    icon: IcInbox,    label: "Records" },
    { id: "inv",    icon: IcStore,    label: "Inventory" },
    { id: "money",  icon: IcCoins,    label: "Money" },
    { id: "team",   icon: IcTeam,     label: "Team" },
    { id: "reports", icon: IcChart,   label: "Reports" },
  ] : [
    { id: "dash",   icon: IcHome,     label: "Dashboard", active: true },
    { id: "roster", icon: IcTeam,     label: "Roster" },
    { id: "queue",  icon: IcCheckShield, label: "Approvals", badge: 14 },
    { id: "cal",    icon: IcCalendar, label: "Protocols" },
    { id: "rep",    icon: IcChart,    label: "Aggregate" },
    { id: "field",  icon: IcUser,     label: "Field officers" },
    { id: "exp",    icon: IcDownload, label: "Exports" },
  ];
  return (
    <div style={{
      width: "100%", height: "100%", display: "flex",
      background: "var(--bg)", color: "var(--ink)",
      fontFamily: "var(--font-body)",
    }}>
      {/* Sidebar */}
      <div style={{
        width: 224, flexShrink: 0, padding: "20px 14px",
        borderRight: "0.5px solid var(--border)",
        background: "var(--surface)",
        display: "flex", flexDirection: "column", gap: 4,
      }}>
        <div style={{ padding: "4px 8px 16px", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <GitakoLogo size={18}/>
          <Pill size="sm" tone="neutral" soft>v1.0</Pill>
        </div>
        {/* Farm picker */}
        <div style={{
          padding: "10px 10px", borderRadius: 10, background: "var(--surface-sunk)",
          display: "flex", alignItems: "center", gap: 8, marginBottom: 12,
        }}>
          <div style={{
            width: 28, height: 28, borderRadius: 7,
            background: "var(--primary)", color: "var(--primary-ink)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcLayers size={16}/></div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: 12, fontWeight: 700, lineHeight: 1.1 }}>
              {persona === "coop" ? "Kwoi Co-op" : "Lekan Adesina Farms"}
            </div>
            <div style={{ fontSize: 10, color: "var(--ink-3)" }}>
              {persona === "coop" ? "52 farmers · Kaduna" : "84 ha · Oyo"}
            </div>
          </div>
          <IcChev dir="down" size={12}/>
        </div>

        {navItems.map(n => {
          const Ic = n.icon;
          return (
            <button key={n.id} style={{
              padding: "8px 10px", borderRadius: 8, border: 0,
              background: n.active ? "var(--primary-soft)" : "transparent",
              color: n.active ? "var(--primary)" : "var(--ink-2)",
              fontWeight: n.active ? 700 : 500, fontSize: 13,
              display: "flex", alignItems: "center", gap: 10, textAlign: "left",
            }}>
              <Ic size={16} stroke={n.active ? 2 : 1.6}/>
              <span style={{ flex: 1 }}>{n.label}</span>
              {n.badge && <Pill tone="bad" size="sm">{n.badge}</Pill>}
            </button>
          );
        })}

        <div style={{ marginTop: "auto", padding: 8, display: "flex", alignItems: "center", gap: 8 }}>
          <Avatar name={persona === "coop" ? "Aminu Yusuf" : "Lekan Adesina"} size={28}/>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: 12, fontWeight: 600 }}>{persona === "coop" ? "Aminu Yusuf" : "Lekan Adesina"}</div>
            <div style={{ fontSize: 10, color: "var(--ink-3)" }}>{persona === "coop" ? "Coop admin" : "Owner"}</div>
          </div>
          <IcSettings size={14} color="var(--ink-3)"/>
        </div>
      </div>

      {/* Main column */}
      <div style={{ flex: 1, display: "flex", flexDirection: "column", minWidth: 0 }}>
        <div style={{
          padding: "16px 28px", borderBottom: "0.5px solid var(--border)",
          background: "var(--bg)",
          display: "flex", alignItems: "center", gap: 16,
        }}>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 11, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>{sub}</div>
            <div style={{ fontSize: 22, fontWeight: 700, letterSpacing: -0.5, lineHeight: 1.1 }}>{title}</div>
          </div>
          <div style={{ display: "flex", gap: 8, alignItems: "center" }}>
            <div style={{
              padding: "7px 12px", background: "var(--surface)", borderRadius: 8,
              border: "0.5px solid var(--border)", display: "flex", alignItems: "center", gap: 6,
              minWidth: 220,
            }}>
              <IcSearch size={14} color="var(--ink-3)"/>
              <span style={{ fontSize: 12, color: "var(--ink-3)" }}>Search farms, records, parties…</span>
            </div>
            <Pill tone="good" size="sm"><Dot tone="good" size={6}/>34 records synced today</Pill>
            <button style={{ width: 34, height: 34, borderRadius: 999, background: "var(--surface)", border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center", position: "relative" }}>
              <IcBell size={16}/>
              <span style={{ position: "absolute", top: 5, right: 5, width: 7, height: 7, borderRadius: 999, background: "var(--bad)", boxShadow: "0 0 0 1.5px var(--surface)" }}/>
            </button>
          </div>
        </div>
        <div style={{ flex: 1, overflow: "auto", padding: "20px 28px" }}>
          {children}
        </div>
      </div>
    </div>
  );
}

// ─────────── Commercial owner dashboard ───────────
function CommercialDashboard() {
  return (
    <WebShell persona="commercial" sub="Lekan Adesina Farms · 2026 Wet Season" title="Operating overview">
      {/* Top KPI strip */}
      <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 12, marginBottom: 18 }}>
        <KpiCard label="Cash position"   value="₦4.82m" delta="+₦126k vs Apr" tone="good"
                 spark={<Sparkline values={[3.5, 3.8, 4.2, 4.0, 4.3, 4.6, 4.82]} w={120} h={30} tone="good"/>}/>
        <KpiCard label="Season profit · projected" value="₦14.6m" delta="−4% vs plan" tone="warn"
                 spark={<Sparkline values={[2.1, 4.2, 6.5, 8.4, 10.2, 12.3, 14.6]} w={120} h={30} tone="primary"/>}/>
        <KpiCard label="Live enterprises" value="5" sub="3 crop · 2 poultry"
                 dots={[{tone: "good"}, {tone: "warn"}, {tone: "good"}, {tone: "warn"}, {tone: "good"}]}/>
        <KpiCard label="Activities this week" value="84/91" delta="3 late" tone="neutral"
                 progress={<Progress value={84} max={91} height={4} tone="primary"/>}/>
      </div>

      {/* Two columns */}
      <div style={{ display: "grid", gridTemplateColumns: "1.6fr 1fr", gap: 16 }}>
        <div style={{ display: "grid", gap: 14 }}>
          {/* Enterprise table */}
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "14px 18px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Enterprises</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Plan vs actual · current season</div>
              </div>
              <div style={{ display: "flex", gap: 6 }}>
                <Pill tone="neutral" size="sm" soft>All · 5</Pill>
                <Pill tone="primary" size="sm" soft>Active · 4</Pill>
                <Pill tone="neutral" size="sm" soft>Complete · 1</Pill>
              </div>
            </div>
            <div style={{
              display: "grid", gridTemplateColumns: "3fr 0.9fr 1.5fr 1.5fr 1.1fr 0.5fr",
              padding: "10px 18px", fontSize: 10.5, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase",
              color: "var(--ink-3)", borderBottom: "0.5px solid var(--hairline)",
            }}>
              <div>Enterprise</div>
              <div>Status</div>
              <div>Spent / Budget</div>
              <div>Revenue / Expected</div>
              <div>Profit</div>
              <div/>
            </div>
            {Object.values(ENTERPRISES).map(e => <EntTableRow key={e.id} e={e}/>)}
          </Card>

          {/* Block-by-block map */}
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "14px 18px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Block A · Maize</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>1.6 ha · 3 blocks · SAMMAZ 15 · Day 49</div>
              </div>
              <div style={{ display: "flex", gap: 8 }}>
                <Pill size="sm" tone="neutral" soft><IcMap size={11}/>Map</Pill>
                <Pill size="sm" tone="primary" soft>Geometry</Pill>
              </div>
            </div>
            <BlocksHeroSVG/>
          </Card>
        </div>

        <div style={{ display: "grid", gap: 14 }}>
          {/* Approval queue (commercial too — for field officers) */}
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "14px 18px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Awaiting your approval</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>From field officers · 4 records</div>
              </div>
              <Pill tone="bad" size="sm">4</Pill>
            </div>
            {APPROVAL_QUEUE.slice(0, 4).map((a, i) => (
              <ApprovalRow key={a.id} a={a} last={i === 3}/>
            ))}
          </Card>

          {/* Weather */}
          <Card pad={14}>
            <SectionHead title="Weather · Iseyin" sub="Next 5 days"/>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(5, 1fr)", gap: 6, marginTop: 8 }}>
              {[{ d: "Tue", t: 32, ic: "sun", r: 10 }, { d: "Wed", t: 30, ic: "rain", r: 70, alert: true }, { d: "Thu", t: 28, ic: "rain", r: 80, alert: true }, { d: "Fri", t: 31, ic: "weather", r: 30 }, { d: "Sat", t: 33, ic: "sun", r: 5 }].map(w => (
                <div key={w.d} style={{
                  padding: "10px 6px", textAlign: "center", borderRadius: 8,
                  background: w.alert ? "var(--warn-soft)" : "var(--surface-sunk)",
                  color: w.alert ? "var(--warn)" : "var(--ink-2)",
                }}>
                  <div style={{ fontSize: 11, fontWeight: 600 }}>{w.d}</div>
                  <div style={{ display: "flex", justifyContent: "center", margin: "4px 0" }}><ActivityIcon name={w.ic} size={16}/></div>
                  <div className="tnum" style={{ fontSize: 13, fontWeight: 700 }}>{w.t}°</div>
                  <div className="tnum" style={{ fontSize: 9, color: w.alert ? "var(--warn)" : "var(--ink-3)" }}>{w.r}% rain</div>
                </div>
              ))}
            </div>
            <div style={{ marginTop: 12, fontSize: 11.5, color: "var(--warn)", display: "flex", gap: 6, alignItems: "center" }}>
              <IcRain size={13}/> Rain Wed–Thu — delay 4 spray activities; we've already flagged the team.
            </div>
          </Card>

          {/* Money flow this month */}
          <Card pad={14}>
            <SectionHead title="Cashflow this season"/>
            <CashflowChart/>
          </Card>
        </div>
      </div>

      {/* Loop indicator at bottom */}
      <Card pad={14} style={{ marginTop: 16 }}>
        <SectionHead title="Operational loop" sub="Same pattern · every enterprise"/>
        <LoopBig phase="do"/>
      </Card>
    </WebShell>
  );
}

// ─────────── KPI card ───────────
function KpiCard({ label, value, delta, tone = "neutral", spark, sub, dots, progress }) {
  const dt = tone === "good" ? "var(--good)" : tone === "warn" ? "var(--warn)" : tone === "bad" ? "var(--bad)" : "var(--ink-3)";
  return (
    <Card pad={16}>
      <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>{label}</div>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginTop: 4 }}>
        <div className="tnum" style={{ fontSize: 26, fontWeight: 700, letterSpacing: -0.6, fontFamily: "var(--font-display)" }}>{value}</div>
        {spark}
      </div>
      <div style={{ marginTop: 6, fontSize: 11.5, color: dt, fontWeight: 600 }}>
        {sub || delta}
      </div>
      {dots && <div style={{ marginTop: 8, display: "flex", gap: 4 }}>{dots.map((d, i) => <Dot key={i} tone={d.tone}/>)}</div>}
      {progress && <div style={{ marginTop: 8 }}>{progress}</div>}
    </Card>
  );
}

// ─────────── Enterprise table row ───────────
function EntTableRow({ e }) {
  const profit = e.actualProfit ?? e.expectedProfit ?? 0;
  const tone = e.status === "good" ? "good" : e.status === "warn" ? "warn" : "bad";
  // Shape-tolerant icon + descriptor per enterprise type
  const meta = {
    crop:    { ic: <IcSprout size={18}/>,  bg: "var(--good-soft)",   fg: "var(--good)",
               desc: () => `${e.variety || ""} · ${e.blockSizeHa ?? "?"} ha` },
    poultry: { ic: <IcChicken size={18}/>, bg: "var(--accent-soft)", fg: "var(--accent-ink)",
               desc: () => `${e.breed || ""} · ${(e.birdCount || 0).toLocaleString()} birds` },
    cattle:  { ic: <IcCow size={18}/>,     bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))",
               desc: () => `${e.breed || ""} · ${e.head ?? "?"} head` },
    pig:     { ic: <IcChicken size={18}/>, bg: "var(--primary-soft)", fg: "var(--primary)",
               desc: () => `${e.breed || ""} · ${e.head ?? "?"} head` },
    goat:    { ic: <IcChicken size={18}/>, bg: "var(--warn-soft)",   fg: "var(--warn)",
               desc: () => `${e.breed || ""} · ${e.head ?? "?"} head` },
    fish:    { ic: <IcFish size={18}/>,    bg: "var(--info-soft, var(--primary-soft))", fg: "var(--info, var(--primary))",
               desc: () => `${e.breed || ""} · ${(e.head || 0).toLocaleString()} stocked` },
  }[e.type] || { ic: <IcLayers size={18}/>, bg: "var(--surface-sunk)", fg: "var(--ink-2)", desc: () => "" };

  const budget = e.budget ?? 0;
  const spent = e.spent ?? 0;
  const expRev = e.expectedRevenue ?? 0;
  const actRev = e.actualRevenue ?? expRev * 0.5;

  return (
    <div style={{
      display: "grid", gridTemplateColumns: "3fr 0.9fr 1.5fr 1.5fr 1.1fr 0.5fr",
      padding: "14px 18px", alignItems: "center", gap: 8,
      borderBottom: "0.5px solid var(--hairline)",
    }}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <div style={{
          width: 32, height: 32, borderRadius: 8,
          background: meta.bg, color: meta.fg,
          display: "flex", alignItems: "center", justifyContent: "center",
        }}>
          {meta.ic}
        </div>
        <div>
          <div style={{ fontSize: 13, fontWeight: 700 }}>{e.label}</div>
          <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{meta.desc()}</div>
        </div>
      </div>
      <div><Pill tone={tone} size="sm">{tone === "good" ? "On track" : tone === "warn" ? "Watch" : "Off"}</Pill></div>
      <div>
        <div className="tnum" style={{ fontSize: 12.5, fontWeight: 600 }}>{NGN(spent)} <span style={{ color: "var(--ink-3)" }}>/ {NGN(budget)}</span></div>
        <div style={{ marginTop: 4 }}><Progress value={spent} max={Math.max(budget, 1)} height={3} tone={tone}/></div>
      </div>
      <div>
        <div className="tnum" style={{ fontSize: 12.5, fontWeight: 600 }}>
          {NGN(actRev)} <span style={{ color: "var(--ink-3)" }}>/ {NGN(expRev)}</span>
        </div>
        <div style={{ marginTop: 4 }}><Progress value={actRev} max={Math.max(expRev, 1)} height={3} tone="primary"/></div>
      </div>
      <div className="tnum" style={{ fontSize: 13, fontWeight: 700, color: profit > 0 ? "var(--good)" : "var(--bad)" }}>
        {profit > 0 ? "+" : "−"}{NGN(profit)}
      </div>
      <button style={{ background: "transparent", border: 0, color: "var(--ink-3)", display: "flex", justifyContent: "flex-end" }}>
        <IcChev dir="right" size={14}/>
      </button>
    </div>
  );
}

// ─────────── Block layout SVG ───────────
function BlocksHeroSVG() {
  return (
    <div style={{ height: 260, position: "relative", background: "linear-gradient(180deg, oklch(94% 0.020 145) 0%, oklch(90% 0.030 140) 100%)" }}>
      <svg width="100%" height="100%" viewBox="0 0 720 260" preserveAspectRatio="xMidYMid meet" style={{ position: "absolute", inset: 0 }}>
        {/* Block A1 - big */}
        <rect x="40" y="30" width="270" height="120" rx="6" fill="var(--good-soft)" stroke="var(--good)" strokeWidth="1.5"/>
        <text x="60" y="55" fontSize="13" fill="var(--good)" fontWeight="700">A1 · 0.6 ha</text>
        <text x="60" y="72" fontSize="10" fill="var(--ink-3)">Maize · day 49 · 4 obstacles</text>
        {[[120,100],[160,120],[230,80],[260,130]].map(([x,y],i) => <circle key={i} cx={x} cy={y} r="4" fill="var(--ink-2)" opacity="0.7"/>)}
        {/* ridges */}
        {Array.from({ length: 8 }).map((_, i) => <line key={i} x1={60} y1={90 + i * 8} x2={290} y2={90 + i * 8} stroke="var(--good)" strokeOpacity="0.2" strokeWidth="0.6" strokeDasharray="2 2"/>)}

        <rect x="330" y="30" width="200" height="120" rx="6" fill="var(--good-soft)" stroke="var(--good)" strokeWidth="1.5"/>
        <text x="350" y="55" fontSize="13" fill="var(--good)" fontWeight="700">A2 · 0.5 ha</text>
        <text x="350" y="72" fontSize="10" fill="var(--ink-3)">Maize · day 47 · 1 obstacle</text>
        <circle cx="420" cy="115" r="4" fill="var(--ink-2)" opacity="0.7"/>

        <rect x="550" y="30" width="130" height="120" rx="6" fill="var(--warn-soft)" stroke="var(--warn)" strokeWidth="1.5"/>
        <text x="565" y="55" fontSize="12" fill="var(--warn)" fontWeight="700">A3 · 0.5 ha</text>
        <text x="565" y="71" fontSize="9" fill="var(--ink-3)">7 obstacles · 0.42 net</text>
        {[[570,90],[610,100],[640,120],[600,130],[670,90],[660,135],[580,120]].map(([x,y],i) => <circle key={i} cx={x} cy={y} r="4" fill="var(--ink-2)" opacity="0.8"/>)}

        {/* path & well */}
        <path d="M40 180 L680 180" stroke="var(--ink-3)" strokeWidth="1" strokeDasharray="3 4" opacity="0.5"/>
        <text x="350" y="200" textAnchor="middle" fontSize="9" fill="var(--ink-3)" fontStyle="italic">access road</text>

        <circle cx="40" cy="220" r="10" fill="var(--info-soft, var(--primary-soft))" stroke="var(--primary)"/>
        <text x="58" y="224" fontSize="10" fill="var(--ink-2)" fontWeight="600">Borehole</text>
        <rect x="600" y="210" width="60" height="20" rx="4" fill="var(--surface)" stroke="var(--border)"/>
        <text x="630" y="224" textAnchor="middle" fontSize="10" fill="var(--ink-2)" fontWeight="600">Store</text>
      </svg>
      <div style={{
        position: "absolute", left: 12, bottom: 12,
        background: "var(--surface)", padding: "6px 10px", borderRadius: 8,
        fontSize: 10, color: "var(--ink-3)", display: "flex", gap: 10, alignItems: "center",
        boxShadow: "var(--shadow-1)",
      }}>
        <span><Dot tone="good" size={6} style={{ marginRight: 4 }}/>Healthy</span>
        <span><Dot tone="warn" size={6} style={{ marginRight: 4 }}/>Obstacle-heavy</span>
        <span>· Click any block to drill in</span>
      </div>
    </div>
  );
}

// ─────────── Approval row (compact for sidebar) ───────────
function ApprovalRow({ a, last }) {
  return (
    <div style={{
      padding: "12px 18px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <Avatar name={a.farmer} size={32}/>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ display: "flex", gap: 6, alignItems: "center" }}>
          <span style={{ fontSize: 12, fontWeight: 700 }}>{a.farmer}</span>
          <span style={{ fontSize: 10.5, color: "var(--ink-3)" }}>· {a.village}</span>
          {a.flag === "no-photo" && <Pill tone="warn" size="sm" soft>No photo</Pill>}
          {a.flag === "gps-far" && <Pill tone="warn" size="sm" soft>GPS off-block</Pill>}
        </div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 1 }}>
          {a.activity} {a.amount ? `· ${NGN(a.amount)}` : ""}
        </div>
      </div>
      <div style={{ display: "flex", gap: 6, alignItems: "center" }}>
        <span style={{ fontSize: 10, color: "var(--ink-3)" }}>{a.at}</span>
        <button style={{
          padding: "4px 8px", border: "0.5px solid var(--border)", background: "var(--surface)",
          borderRadius: 6, fontSize: 11, color: "var(--ink-2)", fontWeight: 600,
        }}>Review</button>
        <button style={{
          padding: "4px 8px", border: 0, background: "var(--good)", color: "#fff",
          borderRadius: 6, fontSize: 11, fontWeight: 600,
        }}><IcCheck size={11}/></button>
      </div>
    </div>
  );
}

// ─────────── Cashflow chart ───────────
function CashflowChart() {
  const data = [
    { m: "Mar", in: 0.3, out: 1.8 },
    { m: "Apr", in: 0.7, out: 2.4 },
    { m: "May", in: 4.7, out: 3.9 },
    { m: "Jun", in: 6.4, out: 2.1 },
    { m: "Jul", in: 4.2, out: 1.6 },
    { m: "Aug", in: 8.2, out: 1.2 },
  ];
  const max = 9;
  const H = 120;
  const W = 320;
  const bw = (W - 30) / data.length;
  return (
    <svg width="100%" height={H + 30} viewBox={`0 0 ${W} ${H + 30}`}>
      {/* Y axis ticks */}
      {[0, 3, 6, 9].map(y => (
        <g key={y}>
          <line x1="22" y1={H - (y / max) * H} x2={W} y2={H - (y / max) * H} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x="0" y={H - (y / max) * H + 3} fontSize="9" fill="var(--ink-3)">{y}m</text>
        </g>
      ))}
      {data.map((d, i) => {
        const xc = 22 + i * bw + bw / 2;
        const hIn = (d.in / max) * H;
        const hOut = (d.out / max) * H;
        return (
          <g key={d.m}>
            <rect x={xc - 12} y={H - hIn} width="10" height={hIn} fill="var(--good)" rx="2"/>
            <rect x={xc + 2}  y={H - hOut} width="10" height={hOut} fill="var(--bad)" opacity="0.85" rx="2"/>
            <text x={xc} y={H + 15} textAnchor="middle" fontSize="10" fill="var(--ink-3)" fontWeight="600">{d.m}</text>
          </g>
        );
      })}
      <g transform={`translate(${W - 110}, ${H + 18})`}>
        <rect x="0" y="-7" width="8" height="8" fill="var(--good)" rx="2"/>
        <text x="12" y="0" fontSize="10" fill="var(--ink-2)">Money in</text>
        <rect x="58" y="-7" width="8" height="8" fill="var(--bad)" rx="2"/>
        <text x="70" y="0" fontSize="10" fill="var(--ink-2)">Money out</text>
      </g>
    </svg>
  );
}

// ─────────── Big loop ───────────
function LoopBig({ phase = "do" }) {
  const phases = [
    { id: "plan",     label: "Plan",     icon: <IcCalendar size={20}/>, desc: "Budget, calendar, expected ROI" },
    { id: "do",       label: "Do",       icon: <IcSun size={20}/>,      desc: "Today's tasks, weather-aware" },
    { id: "record",   label: "Record",   icon: <IcMic size={20}/>,      desc: "Voice, photo, GPS-stamped" },
    { id: "evaluate", label: "Evaluate", icon: <IcChart size={20}/>,    desc: "Plan vs actual · plain language" },
  ];
  const activeIdx = phases.findIndex(p => p.id === phase);
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 0 }}>
      {phases.map((p, i) => (
        <React.Fragment key={p.id}>
          <div style={{ flex: 1, display: "flex", gap: 12, alignItems: "center" }}>
            <div style={{
              width: 48, height: 48, borderRadius: 14,
              background: i === activeIdx ? "var(--primary)" : i < activeIdx ? "var(--primary-soft)" : "var(--surface-sunk)",
              color: i === activeIdx ? "var(--primary-ink)" : i < activeIdx ? "var(--primary)" : "var(--ink-3)",
              display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
            }}>{p.icon}</div>
            <div>
              <div style={{ fontSize: 13, fontWeight: 700, color: i === activeIdx ? "var(--primary)" : "var(--ink)" }}>{p.label}</div>
              <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{p.desc}</div>
            </div>
          </div>
          {i < phases.length - 1 && (
            <IcChev dir="right" size={20} color="var(--ink-4)" style={{ flexShrink: 0, margin: "0 6px" }}/>
          )}
        </React.Fragment>
      ))}
    </div>
  );
}

Object.assign(window, { WebShell, CommercialDashboard, KpiCard, EntTableRow, BlocksHeroSVG, ApprovalRow, CashflowChart, LoopBig });
