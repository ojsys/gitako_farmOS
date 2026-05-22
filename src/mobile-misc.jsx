// mobile-misc.jsx — Inventory, Notifications, Onboarding, Block Design, Enterprise list,
// Sync state screen. Each is self-contained.

const { useState: useStateMisc } = React;

// ─────────── Inventory & stores ───────────
function InventoryScreen({ lang = "en" }) {
  const items = INVENTORY;
  return (
    <PhoneScroll>
      <TopBar title="Stores" right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>Add item</Pill>
      }/>

      <div style={{ padding: "0 18px" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
          <KpiBox label="Items" value={items.length} sub="across 3 stores"/>
          <KpiBox label="Value" value="₦452k" sub="weighted avg"/>
          <KpiBox label="Low stock" value="2" sub="reorder soon" tone="warn"/>
        </div>
      </div>

      {/* Store filter */}
      <div style={{ padding: "12px 18px 0", display: "flex", gap: 6, overflowX: "auto" }}>
        {["All stores", "Main store", "Seed shed", "Feed bunker", "Cold box"].map((s, i) => (
          <Pill key={s} tone={i === 0 ? "primary" : "neutral"} soft={i !== 0}>{s}</Pill>
        ))}
      </div>

      {/* Item list grouped by category */}
      <div style={{ padding: "16px 18px 0" }}>
        {["Fertilizer", "Seed", "Feed", "Pesticide", "Vet supplies"].map(cat => {
          const ofCat = items.filter(i => i.cat === cat);
          if (!ofCat.length) return null;
          return (
            <div key={cat} style={{ marginBottom: 14 }}>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 6 }}>{cat}</div>
              <Card pad={0} style={{ overflow: "hidden" }}>
                {ofCat.map((it, i) => (
                  <InvRow key={it.id} it={it} last={i === ofCat.length - 1}/>
                ))}
              </Card>
            </div>
          );
        })}
      </div>

      {/* Movements card */}
      <div style={{ padding: "8px 18px 0" }}>
        <SectionHead title="Recent movements"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <MoveRow type="issue"  item="NPK 20-10-10" qty="−3 bags" to="Block A · Maize" at="Today 08:12" via="Activity record"/>
          <MoveRow type="issue"  item="Grower feed"   qty="−120 kg" to="Pen 3 · Broilers" at="Today 06:32" via="Activity record"/>
          <MoveRow type="receipt" item="NPK 20-10-10" qty="+15 bags" to="Main store"    at="Yesterday"     via="Purchase · ₦345k"/>
          <MoveRow type="adjust" item="SAMMAZ 15 seed" qty="−2 kg"   to="Loss · damaged" at="Sat"           via="Manual adjust" last/>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function KpiBox({ label, value, sub, tone = "neutral" }) {
  return (
    <Card pad={12} style={{
      background: tone === "warn" ? "var(--warn-soft)" : "var(--surface)",
      borderColor: tone === "warn" ? "color-mix(in oklch, var(--warn) 30%, transparent)" : undefined,
    }}>
      <div style={{ fontSize: 10, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase" }}>{label}</div>
      <div className="tnum" style={{ fontSize: 19, fontWeight: 700, marginTop: 2, letterSpacing: -0.3 }}>{value}</div>
      <div style={{ fontSize: 10, color: tone === "warn" ? "var(--warn)" : "var(--ink-3)", marginTop: 2 }}>{sub}</div>
    </Card>
  );
}

function InvRow({ it, last }) {
  const low = it.qty <= 5 || it.qty === 0;
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 32, height: 32, borderRadius: 8,
        background: low ? "var(--warn-soft)" : "var(--surface-sunk)",
        color: low ? "var(--warn)" : "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>
        <IcBag size={16}/>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 13, fontWeight: 600 }}>{it.name}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{it.store} · ₦{it.ppu.toLocaleString()} / {it.unit}</div>
      </div>
      <div style={{ textAlign: "right" }}>
        <div className="tnum" style={{ fontSize: 14, fontWeight: 700, color: low ? "var(--warn)" : "var(--ink)" }}>
          {it.qty.toLocaleString()} <span style={{ fontSize: 10, color: "var(--ink-3)", fontWeight: 500 }}>{it.unit}</span>
        </div>
        {low && <div style={{ fontSize: 10, color: "var(--warn)", fontWeight: 600 }}>Low</div>}
      </div>
    </div>
  );
}

function MoveRow({ type, item, qty, to, at, via, last }) {
  const isIn = qty.startsWith("+");
  return (
    <div style={{
      padding: "10px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 8, height: 8, borderRadius: 999,
        background: isIn ? "var(--good)" : type === "adjust" ? "var(--bad)" : "var(--ink-4)",
      }}/>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12.5, fontWeight: 600 }}>
          <span className="tnum">{qty}</span> {item}
        </div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{to} · {via}</div>
      </div>
      <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{at}</div>
    </div>
  );
}

// ─────────── Notifications ───────────
function NotificationsScreen({ lang = "en" }) {
  return (
    <PhoneScroll>
      <TopBar title="Notifications" right={
        <button style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>Mark all read</button>
      }/>
      <div style={{ padding: "0 18px" }}>
        <div style={{ display: "grid", gap: 8 }}>
          <NotifCard tone="bad" pin
            icon={<IcSyringe size={18}/>}
            title="Newcastle vaccine due in 2 hours"
            detail="Pen 3 · Day 18 dose · Vet Tunde confirmed visit at 10 am"
            time="now"
            cta="Mark scheduled"/>
          <NotifCard tone="warn"
            icon={<IcRain size={18}/>}
            title="Rain expected at 5pm"
            detail="Delay top-dressing on Block A — wait until tomorrow morning"
            time="07:30"/>
          <NotifCard tone="warn"
            icon={<IcBag size={18}/>}
            title="Urea low — only 3 bags left"
            detail="You'll need 6 more for the season. Tap to add to shopping list."
            time="06:45"/>
          <NotifCard tone="primary"
            icon={<IcCheckShield size={18}/>}
            title="Sani submitted 3 records for approval"
            detail="Fertilizer ₦92k · Spray ₦8.5k · Casual labour ₦16k"
            time="Yesterday"
            cta="Review"/>
          <NotifCard tone="good"
            icon={<IcChart size={18}/>}
            title="Block A · Maize evaluation ready"
            detail="Season complete · ₦1.93m profit · 12% under target"
            time="Sat"/>
          <NotifCard tone="neutral"
            icon={<IcSync size={18}/>}
            title="34 records synced"
            detail="All your offline work from yesterday is now in the cloud."
            time="Sat"/>
        </div>
      </div>
    </PhoneScroll>
  );
}

function NotifCard({ tone, icon, title, detail, time, cta, pin }) {
  const tones = {
    bad: { bg: "var(--bad-soft)", fg: "var(--bad)" },
    warn: { bg: "var(--warn-soft)", fg: "var(--warn)" },
    good: { bg: "var(--good-soft)", fg: "var(--good)" },
    primary: { bg: "var(--primary-soft)", fg: "var(--primary)" },
    neutral: { bg: "var(--surface-sunk)", fg: "var(--ink-2)" },
  }[tone] || { bg: "var(--surface-sunk)", fg: "var(--ink-2)" };
  return (
    <Card pad={14} style={{ borderLeft: pin ? `3px solid ${tones.fg}` : undefined }}>
      <div style={{ display: "flex", gap: 10, alignItems: "flex-start" }}>
        <div style={{
          width: 36, height: 36, borderRadius: 10,
          background: tones.bg, color: tones.fg,
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>{icon}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", justifyContent: "space-between", gap: 8 }}>
            <div style={{ fontSize: 13.5, fontWeight: 700, letterSpacing: -0.15 }}>{title}</div>
            <span style={{ fontSize: 10.5, color: "var(--ink-3)", whiteSpace: "nowrap" }}>{time}</span>
          </div>
          <div style={{ fontSize: 11.5, color: "var(--ink-3)", marginTop: 4, lineHeight: 1.4 }}>{detail}</div>
          {cta && <div style={{ marginTop: 8 }}><Pill tone={tone === "neutral" ? "primary" : tone}>{cta}</Pill></div>}
        </div>
      </div>
    </Card>
  );
}

// ─────────── Onboarding (5-step farm setup) ───────────
function OnboardingScreen({ lang = "en" }) {
  const [step, setStep] = useStateMisc(2); // start on step 2 for visual interest
  const steps = ["Welcome", "Identify", "Locate", "Enterprises", "Staff", "Done"];
  return (
    <PhoneScroll>
      {/* Top strip */}
      <div style={{ padding: "56px 18px 0" }}>
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
          <GitakoLogo size={18}/>
          <Pill tone="neutral" soft size="sm">Step {step + 1} of {steps.length}</Pill>
        </div>
        <div style={{ display: "flex", gap: 4, marginTop: 12 }}>
          {steps.map((_, i) => (
            <div key={i} style={{
              flex: 1, height: 3, borderRadius: 999,
              background: i <= step ? "var(--primary)" : "var(--surface-sunk)",
            }}/>
          ))}
        </div>
      </div>

      {/* Content */}
      <div style={{ padding: "26px 18px 0" }}>
        <Pill tone="primary" soft size="sm">{steps[step]}</Pill>
        <div style={{
          marginTop: 10, fontFamily: "var(--font-serif)", fontSize: 30,
          lineHeight: 1.1, letterSpacing: -0.6,
        }}>
          Where is your farm?
        </div>
        <div style={{ marginTop: 6, fontSize: 13, color: "var(--ink-3)", lineHeight: 1.5 }}>
          Drop a pin or draw the boundary. We use this to send you weather alerts and find vets near you.
        </div>

        {/* Map card */}
        <Card pad={0} style={{ marginTop: 16, overflow: "hidden" }}>
          <div style={{
            height: 220, position: "relative",
            background: `linear-gradient(135deg, oklch(82% 0.040 145) 0%, oklch(74% 0.060 145) 60%, oklch(70% 0.080 130) 100%)`,
          }}>
            {/* mock map grid */}
            <svg width="100%" height="100%" viewBox="0 0 360 220" preserveAspectRatio="none" style={{ position: "absolute", inset: 0, opacity: 0.4 }}>
              <defs>
                <pattern id="g" width="30" height="30" patternUnits="userSpaceOnUse">
                  <path d="M30 0H0v30" fill="none" stroke="oklch(50% 0.05 145)" strokeWidth="0.5"/>
                </pattern>
              </defs>
              <rect width="360" height="220" fill="url(#g)"/>
              <path d="M40 80 Q120 60 180 90 T340 100 L340 220 L40 220 Z" fill="oklch(60% 0.08 145)" opacity="0.4"/>
              <path d="M40 140 Q140 120 220 150 T340 160" fill="none" stroke="oklch(95% 0.020 95)" strokeWidth="1.5" opacity="0.6" strokeDasharray="4 4"/>
            </svg>
            {/* polygon */}
            <svg width="100%" height="100%" viewBox="0 0 360 220" preserveAspectRatio="none" style={{ position: "absolute", inset: 0 }}>
              <path d="M120 80 L240 70 L260 150 L130 160 Z" fill="var(--primary)" fillOpacity="0.25" stroke="var(--primary)" strokeWidth="2"/>
              <circle cx="120" cy="80" r="4" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2"/>
              <circle cx="240" cy="70" r="4" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2"/>
              <circle cx="260" cy="150" r="4" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2"/>
              <circle cx="130" cy="160" r="4" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2"/>
            </svg>
            <div style={{
              position: "absolute", left: 12, top: 12,
              padding: "5px 10px", background: "color-mix(in oklch, var(--surface) 92%, transparent)",
              borderRadius: 999, fontSize: 11, fontWeight: 600,
              display: "flex", alignItems: "center", gap: 4,
            }}>
              <IcLocation size={11}/> Kwoi, Kaduna · 9.67°N 7.95°E
            </div>
            <div style={{
              position: "absolute", right: 12, bottom: 12,
              padding: "6px 12px", background: "var(--primary)", color: "var(--primary-ink)",
              borderRadius: 999, fontSize: 12, fontWeight: 700,
            }} className="tnum">
              2.4 ha
            </div>
          </div>
          <div style={{ padding: 12, display: "flex", gap: 8 }}>
            <Pill tone="primary" soft size="sm"><IcLocation size={11}/>Drop pin</Pill>
            <Pill tone="neutral" soft size="sm">Draw boundary</Pill>
            <Pill tone="neutral" soft size="sm">Type address</Pill>
          </div>
        </Card>

        {/* Voice helper */}
        <Card pad={12} style={{ marginTop: 12, background: "var(--voice-soft, var(--primary-soft))", border: "0.5px solid color-mix(in oklch, var(--voice, var(--primary)) 30%, transparent)" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div style={{
              width: 32, height: 32, borderRadius: 999,
              background: "var(--voice, var(--primary))", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcMic size={16}/></div>
            <div style={{ flex: 1, fontSize: 12, color: "var(--ink-2)" }}>
              <b>Can't find your place?</b> Tap and say where you are — we'll find it.
            </div>
          </div>
        </Card>
      </div>

      {/* Footer */}
      <div style={{ padding: "24px 18px 0" }}>
        <Btn full size="lg" onClick={() => setStep(Math.min(steps.length - 1, step + 1))}
             icon={<IcChev dir="right" size={18}/>}>Confirm location · 2.4 ha</Btn>
        <div style={{ marginTop: 8, textAlign: "center", fontSize: 11, color: "var(--ink-3)" }}>
          ⏱ About 90 seconds left
        </div>
      </div>
    </PhoneScroll>
  );
}

// ─────────── Sync / offline state screen ───────────
function SyncScreen({ online = false }) {
  return (
    <PhoneScroll>
      <TopBar title="Sync"/>
      <div style={{ padding: "0 18px" }}>
        <Card pad={20} style={{
          background: online ? "var(--good-soft)" : "var(--warn-soft)",
          border: `0.5px solid color-mix(in oklch, ${online ? "var(--good)" : "var(--warn)"} 30%, transparent)`,
        }}>
          <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
            <div style={{
              width: 56, height: 56, borderRadius: 16,
              background: online ? "var(--good)" : "var(--warn)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}>{online ? <IcCheck size={28}/> : <IcWifiOff size={26}/>}</div>
            <div>
              <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>
                {online ? "All saved" : "Offline mode"}
              </div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 22, lineHeight: 1.1, letterSpacing: -0.4 }}>
                {online ? "Everything is up to date" : "Working without internet"}
              </div>
            </div>
          </div>
          <div style={{ marginTop: 14, fontSize: 12.5, color: "var(--ink-2)", lineHeight: 1.45 }}>
            {online
              ? "Last sync just now — 312 records, 18 photos, 4 budgets, 2 enterprises."
              : "You can keep recording. Your work saves on this phone and uploads automatically when you're back online."}
          </div>
        </Card>
      </div>

      {/* Pending */}
      <div style={{ padding: "16px 18px 0" }}>
        <SectionHead title={online ? "Just synced" : "Saved on this phone"} sub={online ? "Last hour" : "Waiting for connection"}/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <PendingRow icon={<IcMic size={18}/>}   label="Feed · 120kg grower"   at="06:32" status={online ? "synced" : "pending"}/>
          <PendingRow icon={<IcWarn size={18}/>}  label="Mortality · 2 birds"    at="06:15" status={online ? "synced" : "pending"} photo/>
          <PendingRow icon={<IcSeed size={18}/>}  label="Top-dress · Block A"    at="08:12" status={online ? "synced" : "pending"} photo/>
          <PendingRow icon={<IcReceipt size={18}/>} label="Vet visit · ₦8,000"   at="Yesterday" status={online ? "synced" : "pending"}/>
          <PendingRow icon={<IcTeam size={18}/>}  label="Casual labour · 4 ppl" at="Yesterday" status={online ? "synced" : "pending"} last/>
        </Card>
      </div>

      {/* Sync rules */}
      <div style={{ padding: "16px 18px 0" }}>
        <SectionHead title="How sync works"/>
        <Card pad={14}>
          <SyncRule icon={<IcCheck size={16}/>} title="Auto-sync on Wi-Fi"     detail="Big uploads (photos, videos) wait for Wi-Fi"/>
          <SyncRule icon={<IcSync size={16}/>}  title="Critical records first" detail="Vaccines, mortality, harvests sync ahead of routine logs"/>
          <SyncRule icon={<IcWarn size={16}/>}  title="Conflicts"              detail="If two people edit the same record, we ask who's right" last/>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function PendingRow({ icon, label, at, status, photo, last }) {
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 30, height: 30, borderRadius: 8,
        background: "var(--surface-sunk)", color: "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 13, fontWeight: 600 }}>{label}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{at}{photo ? " · 1 photo" : ""}</div>
      </div>
      {status === "synced" ? (
        <Pill tone="good" size="sm"><IcCheck size={10}/>Saved</Pill>
      ) : (
        <Pill tone="warn" size="sm"><IcWifiOff size={10}/>Pending</Pill>
      )}
    </div>
  );
}

function SyncRule({ icon, title, detail, last }) {
  return (
    <div style={{ display: "flex", gap: 10, padding: "10px 0", borderBottom: last ? 0 : "0.5px solid var(--hairline)" }}>
      <div style={{
        width: 28, height: 28, borderRadius: 8,
        background: "var(--primary-soft)", color: "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div>
        <div style={{ fontSize: 12.5, fontWeight: 600 }}>{title}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{detail}</div>
      </div>
    </div>
  );
}

// ─────────── Block design (the canonical farm geometry layer) ───────────
function BlockDesignScreen() {
  return (
    <PhoneScroll>
      <TopBar title="Block A · Layout" right={<Pill tone="primary" size="sm" soft><IcPlus size={11}/>Block</Pill>}/>
      <div style={{ padding: "0 18px" }}>
        {/* Block visualization */}
        <Card pad={0} style={{ overflow: "hidden" }}>
          <div style={{ height: 260, position: "relative", background: "oklch(94% 0.020 145)" }}>
            <svg width="100%" height="100%" viewBox="0 0 360 260" style={{ position: "absolute", inset: 0 }}>
              {/* Block A1 */}
              <rect x="20" y="20" width="150" height="100" rx="6" fill="var(--good-soft)" stroke="var(--good)" strokeWidth="1.5"/>
              <text x="95" y="58" textAnchor="middle" fontSize="11" fill="var(--good)" fontWeight="700">Block A1</text>
              <text x="95" y="74" textAnchor="middle" fontSize="9" fill="var(--ink-3)">0.6 ha · Maize</text>
              {/* obstacles in A1 (4) */}
              {[[40,90],[60,100],[120,40],[140,110]].map(([x,y],i) => <circle key={i} cx={x} cy={y} r="3" fill="var(--ink-3)"/>)}

              {/* Block A2 */}
              <rect x="190" y="20" width="150" height="100" rx="6" fill="var(--good-soft)" stroke="var(--good)" strokeWidth="1.5"/>
              <text x="265" y="58" textAnchor="middle" fontSize="11" fill="var(--good)" fontWeight="700">Block A2</text>
              <text x="265" y="74" textAnchor="middle" fontSize="9" fill="var(--ink-3)">0.5 ha · Maize</text>
              <circle cx="220" cy="100" r="3" fill="var(--ink-3)"/>

              {/* Block A3 (with obstacle cluster) */}
              <rect x="20" y="140" width="320" height="100" rx="6" fill="var(--warn-soft)" stroke="var(--warn)" strokeWidth="1.5"/>
              <text x="180" y="180" textAnchor="middle" fontSize="11" fill="var(--warn)" fontWeight="700">Block A3 · 7 obstacles</text>
              <text x="180" y="196" textAnchor="middle" fontSize="9" fill="var(--ink-3)">0.5 ha · Maize · net 0.42 ha usable</text>
              {[[60,210],[90,220],[130,200],[180,215],[240,200],[280,220],[320,210]].map(([x,y],i) => <circle key={i} cx={x} cy={y} r="3" fill="var(--ink-2)"/>)}
            </svg>
          </div>
          <div style={{ padding: 12, display: "flex", justifyContent: "space-between", borderTop: "0.5px solid var(--hairline)" }}>
            <Stat label="Total" value="1.6 ha" sub="3 blocks"/>
            <Stat label="Usable" value="1.42 ha" sub="12 obstacles"/>
            <Stat label="Plant pop." value="56,800" sub="40k/ha"/>
            <Stat label="Expected" value="8.0 t" sub="5 t/ha"/>
          </div>
        </Card>

        {/* Block list with edit */}
        <div style={{ marginTop: 14, display: "grid", gap: 8 }}>
          {(ENTERPRISES["crop-maize-blockA"].blocks || []).map(b => (
            <BlockRow key={b.name} block={b}/>
          ))}
        </div>

        {/* Population helper */}
        <Card pad={14} style={{ marginTop: 14 }}>
          <SectionHead title="Per-block planting"/>
          <div style={{ display: "grid", gap: 10 }}>
            <PlantField label="Ridges" planned={120} expected={120}/>
            <PlantField label="Spacing" value="75 × 25 cm"/>
            <PlantField label="Plants per hole" value="2"/>
            <PlantField label="Expected pop." value="56,800" muted/>
          </div>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function BlockRow({ block }) {
  const usable = (block.size - block.obstacles * 0.005).toFixed(2);
  const tone = block.obstacles > 5 ? "warn" : "good";
  return (
    <Card pad={12}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <div style={{
          width: 32, height: 32, borderRadius: 8,
          background: tone === "good" ? "var(--good-soft)" : "var(--warn-soft)",
          color: tone === "good" ? "var(--good)" : "var(--warn)",
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}><IcLayers size={18}/></div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 13, fontWeight: 700 }}>{block.name}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{block.size} ha · {block.crop} · {block.obstacles} obstacles → {usable} ha net</div>
        </div>
        <Pill tone={tone} size="sm" soft>{tone === "good" ? "Good" : "Check"}</Pill>
      </div>
    </Card>
  );
}

function PlantField({ label, value, planned, expected, muted }) {
  return (
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", padding: "6px 0", borderBottom: "0.5px solid var(--hairline)" }}>
      <span style={{ fontSize: 12, color: "var(--ink-3)", fontWeight: 600 }}>{label}</span>
      <span className="tnum" style={{ fontSize: 13, fontWeight: 700, color: muted ? "var(--primary)" : "var(--ink)" }}>
        {value || planned}
        {expected && expected !== planned ? <span style={{ color: "var(--ink-3)", fontWeight: 500, marginLeft: 4 }}>/ {expected} target</span> : null}
      </span>
    </div>
  );
}

// ─────────── Enterprises list ───────────
function EnterprisesScreen() {
  const list = [
    ENTERPRISES["crop-maize-blockA"],
    ENTERPRISES["crop-maize-blockB"],
    ENTERPRISES["crop-cassava-blockC"],
    ENTERPRISES["poultry-pen3"],
    ENTERPRISES["poultry-pen4-layers"],
  ];
  return (
    <PhoneScroll>
      <TopBar title="My enterprises" right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>New</Pill>
      }/>
      <div style={{ padding: "0 18px" }}>
        {/* Filter chips */}
        <div style={{ display: "flex", gap: 6, marginBottom: 12 }}>
          {["All · 5", "Crop · 3", "Poultry · 2"].map((c, i) => (
            <Pill key={c} tone={i === 0 ? "primary" : "neutral"} soft={i !== 0}>{c}</Pill>
          ))}
        </div>
        <div style={{ display: "grid", gap: 8 }}>
          {list.map(e => <EnterpriseTile key={e.id} e={e}/>)}
        </div>

        {/* Add card */}
        <button style={{
          marginTop: 14, width: "100%", padding: 18,
          background: "transparent", border: "1.5px dashed var(--border)",
          borderRadius: "var(--r-md)", color: "var(--ink-2)",
          display: "flex", alignItems: "center", justifyContent: "center", gap: 8,
          fontSize: 13, fontWeight: 600,
        }}>
          <IcPlus size={16}/>
          Add an enterprise (crop, poultry, fish, herd…)
        </button>
      </div>
    </PhoneScroll>
  );
}

Object.assign(window, {
  InventoryScreen, NotificationsScreen, OnboardingScreen, SyncScreen,
  BlockDesignScreen, EnterprisesScreen, KpiBox, NotifCard,
  MoreScreen, MoreLink,
});

// ─────────── "More" landing screen for mobile (deep links) ───────────
function MoreScreen({ onPick, persona }) {
  const items = [
    { id: "enterprises", icon: <IcLayers size={22}/>,  label: "Enterprises",    sub: "Crops, flocks, herds" },
    { id: "livestock",   icon: <IcCow size={22}/>,     label: "Livestock",      sub: "Flocks · herds · ponds · 6 active" },
    { id: "blocks",      icon: <IcMap size={22}/>,     label: "Block design",   sub: "Farm geometry · obstacles" },
    { id: "inventory",   icon: <IcStore size={22}/>,   label: "Stores",         sub: "Inputs · feed · supplies" },
    { id: "notif",       icon: <IcBell size={22}/>,    label: "Notifications",  sub: "3 unread" },
    { id: "sync",        icon: <IcSync size={22}/>,    label: "Sync",           sub: "All saved · 312 records" },
  ];
  return (
    <PhoneScroll>
      <TopBar title="More"/>
      <div style={{ padding: "0 18px" }}>
        <Card pad={14} style={{ background: "linear-gradient(135deg, var(--surface) 0%, var(--primary-soft) 100%)" }}>
          <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
            <Avatar name={persona === "smallholder" ? "Musa Abubakar" : "Lekan Adesina"} size={50}/>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 15, fontWeight: 700 }}>
                {persona === "smallholder" ? "Musa Abubakar" : persona === "fieldofficer" ? "Sani Hassan" : "Lekan Adesina"}
              </div>
              <div style={{ fontSize: 11, color: "var(--ink-3)" }}>
                {persona === "smallholder" ? "Smallholder · Kwoi · since 2024" :
                 persona === "fieldofficer" ? "Field officer · Kwoi co-op · 12 farms" :
                 "Owner · 84 ha · 5 enterprises"}
              </div>
              <div style={{ marginTop: 6, display: "flex", gap: 6 }}>
                <Pill size="sm" tone="good"><IcCheckShield size={10}/>NIN verified</Pill>
                <Pill size="sm" tone="neutral" soft>English · YO</Pill>
              </div>
            </div>
          </div>
        </Card>

        <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10 }}>
          {items.map(it => (
            <button key={it.id} onClick={() => onPick && onPick(it.id)} style={{
              padding: 14, background: "var(--surface)",
              border: "0.5px solid var(--border)", borderRadius: "var(--r-md)",
              textAlign: "left", display: "flex", flexDirection: "column", gap: 6,
              minHeight: 96, cursor: "pointer",
            }}>
              <div style={{
                width: 38, height: 38, borderRadius: 10,
                background: "var(--primary-soft)", color: "var(--primary)",
                display: "flex", alignItems: "center", justifyContent: "center",
              }}>{it.icon}</div>
              <div>
                <div style={{ fontSize: 13, fontWeight: 700 }}>{it.label}</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{it.sub}</div>
              </div>
            </button>
          ))}
        </div>

        <div style={{ marginTop: 14 }}>
          <Card pad={0} style={{ overflow: "hidden" }}>
            <MoreLink icon={<IcVet size={18}/>}      label="Extension officer / vet"  sub="Tunde A. · 9 km away"/>
            <MoreLink icon={<IcGlobe size={18}/>}    label="Language"                 sub="English"/>
            <MoreLink icon={<IcUser size={18}/>}     label="My team"                  sub="3 staff · 1 supervisor"/>
            <MoreLink icon={<IcSettings size={18}/>} label="Settings & privacy" last/>
          </Card>
        </div>
      </div>
    </PhoneScroll>
  );
}

function MoreLink({ icon, label, sub, last }) {
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 30, height: 30, borderRadius: 8,
        background: "var(--surface-sunk)", color: "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 13, fontWeight: 600 }}>{label}</div>
        {sub && <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{sub}</div>}
      </div>
      <IcChev dir="right" size={14} color="var(--ink-4)"/>
    </div>
  );
}
