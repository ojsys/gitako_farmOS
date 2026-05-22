// mobile-livestock.jsx — Livestock module screens.
// Hub + poultry (broiler/layer) + cattle + pigs + fish + workflows
// (daily routine, vaccinations, breeding, health, feed).

const { useState: useStateLv } = React;

// ═══════════════════════════════════════════════════════════
// 1. LIVESTOCK HUB — landing screen for everything live
// ═══════════════════════════════════════════════════════════
function LivestockHubScreen({ onOpen }) {
  // Aggregate KPIs across all live enterprises
  const totalAnimals = 1_000 + 2_200 + 32 + 48 + 18 + 3_000;
  return (
    <PhoneScroll>
      <TopBar title="Livestock" right={
        <button style={{ width: 32, height: 32, borderRadius: 999, background: "var(--surface)", border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <IcPlus size={16}/>
        </button>
      }/>

      {/* Aggregate hero */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={18} style={{ background: "linear-gradient(160deg, var(--surface) 0%, var(--accent-soft) 100%)" }}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>
            Across all enterprises
          </div>
          <div className="tnum" style={{
            marginTop: 6, fontFamily: "var(--font-serif)", fontSize: 38,
            letterSpacing: -1, lineHeight: 1.05,
          }}>
            {totalAnimals.toLocaleString()} <span style={{ fontSize: 14, color: "var(--ink-3)", fontFamily: "var(--font-display)", fontWeight: 500 }}>animals · 6 enterprises</span>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <MicroKpi label="Eggs / day"     value="1,850" sub="HDP 84%"/>
            <MicroKpi label="Milk / day"      value="70.4 L" sub="11 in milk"/>
            <MicroKpi label="Avg FCR"         value="1.72" tone="warn" sub="target 1.65"/>
            <MicroKpi label="Health alerts"   value="3"     tone="bad" sub="see below"/>
          </div>
        </Card>
      </div>

      {/* Quick routine */}
      <div style={{ padding: "14px 18px 0" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
          <PictureTile icon={<IcMic size={20}/>}     label="Daily routine" tone="voice" onClick={() => onOpen?.("routine")}/>
          <PictureTile icon={<IcSyringe size={20}/>} label="Vaccinations" tone="primary" badge="1" onClick={() => onOpen?.("vax")}/>
          <PictureTile icon={<IcVet size={20}/>}     label="Health log"   tone="warn" onClick={() => onOpen?.("health")}/>
          <PictureTile icon={<IcBag size={20}/>}     label="Feed plan"    tone="accent" onClick={() => onOpen?.("feed")}/>
        </div>
      </div>

      {/* Health alerts */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Needs your attention" sub="Today · across all animals"/>
        <div style={{ display: "grid", gap: 8 }}>
          <AlertRow tone="bad"  ic={<IcVet size={18}/>}     title="Patience · NG-2311 · mastitis day 2"
                    sub="Milk withdrawal ends May 24 · cefquinome cont."/>
          <AlertRow tone="warn" ic={<IcSyringe size={18}/>} title="Newcastle vaccine due in Pen 3"
                    sub="Day-18 dose · Vet Tunde confirmed 10 am"/>
          <AlertRow tone="warn" ic={<IcBag size={18}/>}     title="Cattle feed low — 2 days left"
                    sub="Reorder 800 kg cottonseed cake from local agro-dealer"/>
        </div>
      </div>

      {/* Enterprises */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Enterprises" sub="Tap any to drill in"/>
        <div style={{ display: "grid", gap: 8 }}>
          <LvCard ent={ENTERPRISES["poultry-pen3"]}        onOpen={onOpen} category="poultry"/>
          <LvCard ent={ENTERPRISES["poultry-pen4-layers"]} onOpen={onOpen} category="poultry-layer"/>
          <LvCard ent={ENTERPRISES["cattle-herd-1"]}       onOpen={onOpen} category="cattle"/>
          <LvCard ent={ENTERPRISES["pig-batch-7"]}         onOpen={onOpen} category="pig"/>
          <LvCard ent={ENTERPRISES["smallrum-goats"]}      onOpen={onOpen} category="goat"/>
          <LvCard ent={ENTERPRISES["fish-pond-2"]}         onOpen={onOpen} category="fish"/>
        </div>
      </div>

      {/* Add enterprise */}
      <div style={{ padding: "14px 18px 0" }}>
        <button style={{
          width: "100%", padding: 14, background: "transparent",
          border: "1.5px dashed var(--border)", borderRadius: "var(--r-md)",
          color: "var(--ink-2)", display: "flex", alignItems: "center", justifyContent: "center", gap: 8,
          fontSize: 13, fontWeight: 600,
        }}>
          <IcPlus size={16}/> Add a flock, herd, pond, or batch
        </button>
      </div>
    </PhoneScroll>
  );
}

function MicroKpi({ label, value, sub, tone = "neutral" }) {
  const c = { neutral: "var(--ink)", good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)" }[tone] || "var(--ink)";
  return (
    <div style={{ padding: "10px 8px", background: "var(--surface)", borderRadius: 10, border: "0.5px solid var(--border)" }}>
      <div style={{ fontSize: 9.5, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase" }}>{label}</div>
      <div className="tnum" style={{ fontSize: 16, fontWeight: 700, color: c, marginTop: 2, letterSpacing: -0.3 }}>{value}</div>
      <div style={{ fontSize: 9.5, color: "var(--ink-3)" }}>{sub}</div>
    </div>
  );
}

function AlertRow({ tone, ic, title, sub }) {
  const palette = {
    bad:  { bg: "var(--bad-soft)", fg: "var(--bad)" },
    warn: { bg: "var(--warn-soft)", fg: "var(--warn)" },
  }[tone];
  return (
    <Card pad={12} style={{ borderLeft: `3px solid ${palette.fg}` }}>
      <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
        <div style={{
          width: 32, height: 32, borderRadius: 8, background: palette.bg, color: palette.fg,
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>{ic}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.15 }}>{title}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 1 }}>{sub}</div>
        </div>
        <IcChev dir="right" size={14} color="var(--ink-3)"/>
      </div>
    </Card>
  );
}

const LV_ICONS = {
  poultry:       { ic: <IcChicken size={22}/>, tone: "accent" },
  "poultry-layer": { ic: <IcEgg size={22}/>,    tone: "accent" },
  cattle:        { ic: <IcCow size={22}/>,      tone: "voice" },
  pig:           { ic: <IcChicken size={22}/>,  tone: "primary" }, // reusing icon
  goat:          { ic: <IcChicken size={22}/>,  tone: "warn" },
  fish:          { ic: <IcFish size={22}/>,     tone: "info" },
};

function LvCard({ ent, onOpen, category }) {
  const meta = LV_ICONS[category];
  const palette = {
    accent:  { bg: "var(--accent-soft)", fg: "var(--accent-ink)" },
    primary: { bg: "var(--primary-soft)", fg: "var(--primary)" },
    voice:   { bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))" },
    warn:    { bg: "var(--warn-soft)", fg: "var(--warn)" },
    info:    { bg: "var(--info-soft, var(--primary-soft))", fg: "var(--info, var(--primary))" },
  }[meta?.tone] || { bg: "var(--surface-sunk)", fg: "var(--ink-2)" };

  // Status info by category
  let stats;
  if (category === "poultry") {
    stats = [
      { l: "Birds alive", v: `${(ent.birdCount - Math.round(ent.birdCount * ent.actualMortality / 100)).toLocaleString()}` },
      { l: "FCR", v: ent.actualFCR, tone: ent.actualFCR > ent.expectedFCR ? "warn" : "good" },
      { l: "Day", v: `${ent.daysOnFeed}/${ent.targetDaysOnFeed}` },
    ];
  } else if (category === "poultry-layer") {
    stats = [
      { l: "Birds", v: ent.birdCount.toLocaleString() },
      { l: "HDP", v: `${ent.actualHDP}%` },
      { l: "Today eggs", v: ent.eggsToday.toLocaleString() },
    ];
  } else if (category === "cattle") {
    stats = [
      { l: "Head", v: ent.head },
      { l: "Lactating", v: ent.lactating },
      { l: "Milk / day", v: `${ent.todaysMilkL} L` },
    ];
  } else if (category === "pig") {
    stats = [
      { l: "Head", v: ent.head },
      { l: "Avg weight", v: `${ent.avgWeightKg} kg` },
      { l: "FCR", v: ent.actualFCR, tone: ent.actualFCR > ent.expectedFCR ? "warn" : "good" },
    ];
  } else if (category === "goat") {
    stats = [
      { l: "Head", v: ent.head },
      { l: "Kids", v: ent.kids },
      { l: "Avg weight", v: `${ent.avgWeightKg} kg` },
    ];
  } else if (category === "fish") {
    stats = [
      { l: "Stocked", v: ent.head.toLocaleString() },
      { l: "Avg weight", v: `${ent.avgWeightG} g` },
      { l: "FCR", v: ent.actualFCR, tone: ent.actualFCR > ent.expectedFCR ? "warn" : "good" },
    ];
  }

  return (
    <Card pad={14} onClick={() => onOpen?.(category, ent.id)} style={{ cursor: "pointer" }}>
      <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
        <div style={{
          width: 44, height: 44, borderRadius: 12,
          background: palette.bg, color: palette.fg,
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>{meta?.ic}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 13.5, fontWeight: 700, letterSpacing: -0.15 }}>{ent.label}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{ent.breed}</div>
        </div>
        <Pill tone={ent.status === "good" ? "good" : ent.status === "warn" ? "warn" : "bad"} size="sm">
          {ent.status === "good" ? "Good" : ent.status === "warn" ? "Watch" : "Off"}
        </Pill>
      </div>
      <div style={{ marginTop: 12, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
        {stats.map((s, i) => (
          <div key={i}>
            <div style={{ fontSize: 9.5, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>{s.l}</div>
            <div className="tnum" style={{
              fontSize: 13, fontWeight: 700, marginTop: 2,
              color: s.tone === "warn" ? "var(--warn)" : s.tone === "bad" ? "var(--bad)" : s.tone === "good" ? "var(--good)" : "var(--ink)",
            }}>{s.v}</div>
          </div>
        ))}
      </div>
    </Card>
  );
}

// ═══════════════════════════════════════════════════════════
// 2. POULTRY · BROILER FLOCK DETAIL
// ═══════════════════════════════════════════════════════════
function PoultryFlockScreen({ onOpen, onBack }) {
  const e = ENTERPRISES["poultry-pen3"];
  const alive = e.birdCount - Math.round(e.birdCount * e.actualMortality / 100);
  return (
    <PhoneScroll>
      <TopBar title="Pen 3 · Batch 17" onBack={onBack} right={
        <Pill tone="warn" size="sm" soft>Day {e.daysOnFeed}/{e.targetDaysOnFeed}</Pill>
      }/>

      {/* Hero — batch stats */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={16} style={{
          background: "linear-gradient(150deg, var(--accent-soft) 0%, var(--surface) 100%)",
          border: "0.5px solid var(--border)",
        }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
            <div>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>{e.breed} · stocked Apr 2</div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 26, lineHeight: 1.1, letterSpacing: -0.4, marginTop: 4 }}>
                Broilers · 8-week batch
              </div>
            </div>
            <div style={{
              width: 56, height: 56, borderRadius: 16,
              background: "var(--accent)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcChicken size={28}/></div>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Alive"  value={alive.toLocaleString()} sub={`of ${e.birdCount.toLocaleString()}`}/>
            <Stat label="Mortal." value={`${e.actualMortality}%`} sub={`target ${e.expectedMortality}%`}/>
            <Stat label="FCR"     value={e.actualFCR} sub={`target ${e.expectedFCR}`}/>
            <Stat label="Avg wt"  value={`${e.actualWeightKg} kg`} sub={`target ${e.expectedWeightKg}`}/>
          </div>
        </Card>
      </div>

      {/* Projected outcome */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Where this batch is heading"
            sub="Based on current performance"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}>
            <MoneyLabel small label="Projected revenue" amount={e.actualRevenue} tone="warn"/>
            <MoneyLabel small label="Projected profit"  amount={e.actualProfit}  tone="warn"/>
          </div>
          <div style={{ marginTop: 10, fontSize: 11.5, color: "var(--ink-3)", lineHeight: 1.45 }}>
            ⚠ FCR running 4% above target — at this trajectory you'll lose ₦125k vs plan.
          </div>
        </Card>
      </div>

      {/* Weight curve */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Weight curve" sub="Actual vs target · weekly samples"
            action={<Pill size="sm" tone="primary" soft>+ Weigh today</Pill>}/>
          <WeightChart/>
        </Card>
      </div>

      {/* Today's routine */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Today's routine" sub="Day 48 · 8 of 8 tasks"
          action={<button onClick={() => onOpen?.("routine")} style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>Open →</button>}/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          {FLOCK_ROUTINE.slice(0, 5).map((r, i) => <RoutineRow key={i} r={r} last={i === 4}/>)}
        </Card>
      </div>

      {/* Vax */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Vaccination program" sub="3 of 6 doses done"
          action={<button onClick={() => onOpen?.("vax")} style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>Full schedule →</button>}/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          {POULTRY_VAX_SCHEDULE.slice(0, 5).map((v, i) => <VaxRow key={i} v={v} last={i === 4}/>)}
        </Card>
      </div>

      {/* Action */}
      <div style={{ padding: "20px 18px 0", display: "grid", gap: 8 }}>
        <Btn full size="lg" icon={<IcMic size={18}/>}>Record today's data</Btn>
        <Btn full size="md" tone="ghost">Plan depopulation · day 56</Btn>
      </div>
    </PhoneScroll>
  );
}

function RoutineRow({ r, last }) {
  const done = r.status === "done";
  const due = r.status === "due";
  return (
    <div style={{
      padding: "11px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 22, height: 22, borderRadius: 999, flexShrink: 0,
        background: done ? "var(--good)" : "var(--surface)",
        border: done ? 0 : `2px solid ${due ? "var(--warn)" : "var(--ink-4)"}`,
        display: "flex", alignItems: "center", justifyContent: "center",
      }}>{done && <IcCheck size={11} color="#fff"/>}</div>
      <div style={{ width: 30, height: 30, borderRadius: 8, background: "var(--surface-sunk)", color: "var(--ink-2)",
                    display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}>
        <ActivityIcon name={r.icon} size={16}/>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12.5, fontWeight: 600, color: done ? "var(--ink-3)" : "var(--ink)", textDecoration: done ? "line-through" : "none" }}>{r.task}</div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{r.time} · {r.who}{r.count ? ` · ${r.count}` : ""}</div>
      </div>
      {r.critical && <Pill tone="bad" size="sm" soft>Critical</Pill>}
    </div>
  );
}

function VaxRow({ v, last }) {
  const done = v.status === "done";
  const today = v.status === "due-today";
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
      background: today ? "var(--warn-soft)" : "transparent",
    }}>
      <div className="tnum" style={{
        width: 42, textAlign: "center", padding: "6px 0", borderRadius: 7,
        background: done ? "var(--good-soft)" : today ? "var(--warn)" : "var(--surface-sunk)",
        color: done ? "var(--good)" : today ? "#fff" : "var(--ink-3)",
        fontSize: 10, fontWeight: 700, letterSpacing: -0.1,
      }}>
        D{v.day}
      </div>
      <div style={{
        width: 30, height: 30, borderRadius: 8,
        background: today ? "var(--bad)" : done ? "var(--surface-sunk)" : "var(--primary-soft)",
        color: today ? "#fff" : done ? "var(--ink-3)" : "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{done ? <IcCheck size={14}/> : <IcSyringe size={14}/>}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12.5, fontWeight: 700, letterSpacing: -0.1 }}>{v.name}</div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{v.route} · {v.who} · {v.date}</div>
      </div>
      {v.cost > 0 && <span className="tnum" style={{ fontSize: 11.5, fontWeight: 600, color: "var(--ink-3)" }}>{NGN(v.cost)}</span>}
    </div>
  );
}

// Weight chart — broiler weight curve vs target
function WeightChart() {
  const d = WEIGHT_HISTORY_BROILER;
  const W = 320, H = 140;
  const padL = 28, padR = 8, padT = 8, padB = 22;
  const maxW = 2.5;
  const xs = (i) => padL + (i / (d.length - 1)) * (W - padL - padR);
  const ys = (w) => padT + (1 - w / maxW) * (H - padT - padB);
  const targetPath = d.map((p, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(p.target)}`).join(" ");
  const actualPath = d.map((p, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(p.avg)}`).join(" ");
  const last = d[d.length - 1];
  return (
    <svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`}>
      {/* gridlines */}
      {[0, 0.5, 1.0, 1.5, 2.0, 2.5].map(y => (
        <g key={y}>
          <line x1={padL} y1={ys(y)} x2={W - padR} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x={0} y={ys(y) + 3} fontSize="9" fill="var(--ink-3)" className="tnum">{y.toFixed(1)}</text>
        </g>
      ))}
      {/* target dashed */}
      <path d={targetPath} fill="none" stroke="var(--ink-3)" strokeWidth="1.4" strokeDasharray="4 4"/>
      {/* actual area */}
      <path d={`${actualPath} L${xs(d.length - 1)},${H - padB} L${xs(0)},${H - padB} Z`} fill="var(--accent)" opacity="0.14"/>
      <path d={actualPath} fill="none" stroke="var(--accent)" strokeWidth="2"/>
      {/* last point */}
      <circle cx={xs(d.length - 1)} cy={ys(last.avg)} r="4" fill="var(--surface)" stroke="var(--accent)" strokeWidth="2"/>
      <g transform={`translate(${xs(d.length - 1) - 70}, ${ys(last.avg) - 18})`}>
        <rect width="62" height="18" rx="4" fill="var(--ink)"/>
        <text x="31" y="12" textAnchor="middle" fontSize="10" fill="#fff" fontWeight="700" className="tnum">
          {last.avg.toFixed(2)} kg
        </text>
      </g>
      {/* x labels */}
      {d.map((p, i) => (
        <text key={i} x={xs(i)} y={H - 6} textAnchor="middle" fontSize="9" fill="var(--ink-3)" fontWeight="600">D{p.day}</text>
      ))}
      {/* legend */}
      <g transform={`translate(${W - 110}, ${padT + 4})`}>
        <rect x="0" y="-6" width="10" height="3" fill="var(--accent)" rx="1.5"/>
        <text x="14" y="-2" fontSize="9" fill="var(--ink-2)">Actual</text>
        <line x1="48" y1="-4" x2="58" y2="-4" stroke="var(--ink-3)" strokeWidth="1.4" strokeDasharray="3 3"/>
        <text x="62" y="-2" fontSize="9" fill="var(--ink-2)">Target</text>
      </g>
    </svg>
  );
}

// ═══════════════════════════════════════════════════════════
// 3. LAYER FLOCK DETAIL — egg-production focused
// ═══════════════════════════════════════════════════════════
function LayerFlockScreen({ onOpen, onBack }) {
  const e = ENTERPRISES["poultry-pen4-layers"];
  const todays = LAYER_EGGS_14[LAYER_EGGS_14.length - 1];
  return (
    <PhoneScroll>
      <TopBar title="Pen 4 · Layers" onBack={onBack} right={
        <Pill tone="good" size="sm" soft>Week 36</Pill>
      }/>

      {/* Hero */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={16} style={{
          background: "linear-gradient(150deg, var(--accent-soft) 0%, var(--surface) 100%)",
        }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
            <div>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>
                {e.breed} · {e.birdCount.toLocaleString()} hens
              </div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 26, lineHeight: 1.1, letterSpacing: -0.4, marginTop: 4 }}>
                Layers · in production
              </div>
            </div>
            <div style={{
              width: 56, height: 56, borderRadius: 16,
              background: "var(--accent)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcEgg size={28}/></div>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Today eggs" value={todays.eggs.toLocaleString()} sub={`broken ${todays.broken}`}/>
            <Stat label="HDP"        value={`${todays.hdp}%`} sub={`target ${e.expectedHDP}%`}/>
            <Stat label="Hens"       value={e.birdCount.toLocaleString()} sub="in lay"/>
            <Stat label="Crates"     value={`${Math.floor(todays.eggs / 30)}`} sub="of 30"/>
          </div>
        </Card>
      </div>

      {/* Today collection */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Today's collection · log it"
            action={<Pill size="sm" tone="primary"><IcMic size={11}/>Voice</Pill>}/>
          <div style={{ display: "grid", gridTemplateColumns: "repeat(2, 1fr)", gap: 8 }}>
            <EggSlot grade="Extra large" count={420}/>
            <EggSlot grade="Large"       count={1100}/>
            <EggSlot grade="Medium"      count={310}/>
            <EggSlot grade="Cracked"     count={20} tone="warn"/>
          </div>
          <div style={{ marginTop: 12, display: "flex", justifyContent: "space-between", alignItems: "center", padding: "10px 12px", background: "var(--surface-sunk)", borderRadius: 10 }}>
            <span style={{ fontSize: 12, fontWeight: 600 }}>Total collected</span>
            <span className="tnum" style={{ fontSize: 16, fontWeight: 700 }}>1,850 eggs · 61.6 crates</span>
          </div>
        </Card>
      </div>

      {/* HDP trend */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Hen-day production · 14 days"
            sub={`Avg ${(LAYER_EGGS_14.reduce((s, d) => s + d.hdp, 0) / LAYER_EGGS_14.length).toFixed(1)}% · target ${e.expectedHDP}%`}/>
          <LayerHdpChart/>
        </Card>
      </div>

      {/* Feed & costs */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Feed today" action={<Pill size="sm" tone="primary" soft>Layer mash</Pill>}/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Given" value="264 kg" sub="0.12 kg/hen"/>
            <Stat label="Stock left" value="4,400 kg" sub="17 days"/>
            <Stat label="Cost / egg" value="₦92"/>
          </div>
        </Card>
      </div>

      {/* Actions */}
      <div style={{ padding: "20px 18px 0", display: "grid", gap: 8 }}>
        <Btn full size="lg" icon={<IcMic size={18}/>}>Save today's collection</Btn>
        <Btn full size="md" tone="ghost" icon={<IcSyringe size={16}/>}>Schedule molting</Btn>
      </div>
    </PhoneScroll>
  );
}

function EggSlot({ grade, count, tone = "neutral" }) {
  return (
    <div style={{
      padding: "10px 12px", background: tone === "warn" ? "var(--warn-soft)" : "var(--surface)",
      border: `0.5px solid ${tone === "warn" ? "color-mix(in oklch, var(--warn) 30%, transparent)" : "var(--border)"}`,
      borderRadius: 10,
    }}>
      <div style={{ fontSize: 10.5, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase" }}>{grade}</div>
      <div className="tnum" style={{ fontSize: 18, fontWeight: 700, marginTop: 2, color: tone === "warn" ? "var(--warn)" : "var(--ink)" }}>{count.toLocaleString()}</div>
    </div>
  );
}

function LayerHdpChart() {
  const d = LAYER_EGGS_14;
  const W = 320, H = 110;
  const padL = 26, padR = 6, padT = 8, padB = 18;
  const min = 80, max = 90;
  const xs = (i) => padL + (i / (d.length - 1)) * (W - padL - padR);
  const ys = (v) => padT + ((max - v) / (max - min)) * (H - padT - padB);
  const path = d.map((p, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(p.hdp)}`).join(" ");
  const fill = `${path} L${xs(d.length - 1)},${H - padB} L${xs(0)},${H - padB} Z`;
  return (
    <svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`}>
      {[82, 85, 88].map(y => (
        <g key={y}>
          <line x1={padL} y1={ys(y)} x2={W - padR} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x={0} y={ys(y) + 3} fontSize="9" fill="var(--ink-3)" className="tnum">{y}%</text>
        </g>
      ))}
      {/* target line */}
      <line x1={padL} y1={ys(88)} x2={W - padR} y2={ys(88)} stroke="var(--good)" strokeWidth="1" strokeDasharray="3 3" opacity="0.6"/>
      <path d={fill} fill="var(--accent)" opacity="0.14"/>
      <path d={path} fill="none" stroke="var(--accent)" strokeWidth="2"/>
      {d.map((p, i) => i % 3 === 0 && (
        <text key={i} x={xs(i)} y={H - 4} textAnchor="middle" fontSize="8.5" fill="var(--ink-3)" fontWeight="600">{p.day.split(" ")[0]}</text>
      ))}
    </svg>
  );
}

// ═══════════════════════════════════════════════════════════
// 4. DAILY ROUTINE — fast batched recording sheet
// ═══════════════════════════════════════════════════════════
function DailyRoutineScreen({ onBack }) {
  return (
    <PhoneScroll>
      <TopBar title="Daily routine · Pen 3" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft>Day 48</Pill>
      }/>

      <div style={{ padding: "0 18px" }}>
        <Card pad={14} style={{ background: "var(--voice-soft, var(--primary-soft))", border: "0.5px solid color-mix(in oklch, var(--voice, var(--primary)) 30%, transparent)" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div style={{
              width: 38, height: 38, borderRadius: 999, background: "var(--voice, var(--primary))", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcMic size={18}/></div>
            <div style={{ flex: 1, fontSize: 12, color: "var(--ink-2)" }}>
              <b>Speak it all at once.</b> "Fed 120kg grower, 2 mortalities, water clean, vents open."
            </div>
            <IcChev dir="right" size={14}/>
          </div>
        </Card>
      </div>

      {/* Feed row */}
      <div style={{ padding: "14px 18px 0" }}>
        <RecordTile icon={<IcChicken size={20}/>} title="Feed"
          fields={[
            { l: "Morning", v: "120 kg", placeholder: "kg" },
            { l: "Evening", v: "", placeholder: "kg" },
            { l: "Type",    v: "Grower" },
          ]}/>
        <RecordTile icon={<IcWater size={20}/>} title="Water"
          fields={[
            { l: "Drinker count", v: "16" },
            { l: "Clean",         v: "Yes", chip: true },
            { l: "Issues",        v: "None" },
          ]}/>
        <RecordTile icon={<IcWarn size={20}/>} title="Mortality" tone="warn"
          fields={[
            { l: "Count today", v: "2" },
            { l: "Cause",       v: "Lameness · yesterday's flagged birds" },
            { l: "Photo",       v: "1 added", chip: true },
          ]}/>
        <RecordTile icon={<IcThermo size={20}/>} title="Environment"
          fields={[
            { l: "Temp", v: "31° / 22°" },
            { l: "Humidity", v: "78%" },
            { l: "Vents", v: "Open AM, half PM" },
          ]}/>
        <RecordTile icon={<IcScale size={20}/>} title="Weighing" sub="Day-48 sample"
          fields={[
            { l: "Sample size", v: "10 birds" },
            { l: "Avg weight",  v: "2.31 kg" },
            { l: "Range",       v: "2.05 – 2.58" },
          ]}/>
      </div>

      <div style={{ padding: "20px 18px 0", display: "grid", gap: 8 }}>
        <Btn full size="lg" icon={<IcCheck size={18}/>}>Save day's routine · 5 records</Btn>
        <div style={{ textAlign: "center", fontSize: 11, color: "var(--ink-3)" }}>Auto-links inventory · feed stock will drop by 120 kg</div>
      </div>
    </PhoneScroll>
  );
}

function RecordTile({ icon, title, sub, tone = "neutral", fields }) {
  return (
    <Card pad={14} style={{ marginBottom: 10 }}>
      <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 10 }}>
        <div style={{
          width: 34, height: 34, borderRadius: 9,
          background: tone === "warn" ? "var(--warn-soft)" : "var(--primary-soft)",
          color: tone === "warn" ? "var(--warn)" : "var(--primary)",
          display: "flex", alignItems: "center", justifyContent: "center",
        }}>{icon}</div>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 13.5, fontWeight: 700 }}>{title}</div>
          {sub && <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{sub}</div>}
        </div>
        <Pill tone="voice" size="sm"><IcMic size={9}/></Pill>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 6 }}>
        {fields.map((f, i) => (
          <div key={i} style={{
            padding: "8px 10px", background: "var(--surface-sunk)", borderRadius: 8,
          }}>
            <div style={{ fontSize: 9.5, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>{f.l}</div>
            <div style={{ marginTop: 2, fontSize: 12.5, fontWeight: 600, color: f.v ? "var(--ink)" : "var(--ink-4)" }}>
              {f.v || f.placeholder}
            </div>
          </div>
        ))}
      </div>
    </Card>
  );
}

// ═══════════════════════════════════════════════════════════
// 5. VACCINATION SCHEDULE — full schedule with vet visits
// ═══════════════════════════════════════════════════════════
function VaccinationScheduleScreen({ onBack }) {
  return (
    <PhoneScroll>
      <TopBar title="Vaccination schedule" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>Schedule</Pill>
      }/>

      <div style={{ padding: "0 18px" }}>
        <Card pad={14} style={{ background: "var(--warn-soft)", border: "0.5px solid color-mix(in oklch, var(--warn) 30%, transparent)" }}>
          <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
            <div style={{
              width: 38, height: 38, borderRadius: 10, background: "var(--bad)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcSyringe size={18}/></div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 13.5, fontWeight: 700 }}>Newcastle La Sota — today, 10:00</div>
              <div style={{ fontSize: 11, color: "var(--ink-2)" }}>Vet Tunde · ₦8,000 · Eye drop · 1,000 birds</div>
            </div>
            <Pill tone="bad" size="sm">Today</Pill>
          </div>
        </Card>
      </div>

      <div style={{ padding: "14px 18px 0" }}>
        <SectionHead title="Pen 3 · Broilers · Batch 17" sub="Cobb 500 · 56-day program"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          {POULTRY_VAX_SCHEDULE.map((v, i) => <VaxFullRow key={i} v={v} last={i === POULTRY_VAX_SCHEDULE.length - 1}/>)}
        </Card>
      </div>

      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Cattle herd · annual program" sub="Next: FMD booster Jun 12"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <VaxFullRow v={{ day: "Done", name: "CBPP", route: "S/C · all adults", cost: 84000, who: "Vet Tunde", status: "done", date: "Mar 22 · 2026" }} last={false}/>
          <VaxFullRow v={{ day: "Done", name: "Brucellosis · heifers", route: "S/C", cost: 28000, who: "Vet Tunde", status: "done", date: "Apr 04 · 2026" }} last={false}/>
          <VaxFullRow v={{ day: "Jun 12", name: "FMD booster", route: "S/C · 32 head", cost: 64000, who: "Vet Tunde", status: "upcoming", date: "Fri Jun 12" }} last={false}/>
          <VaxFullRow v={{ day: "Sep 06", name: "Anthrax", route: "S/C · 32 head", cost: 32000, who: "Vet Tunde", status: "upcoming", date: "Sun Sep 6" }} last/>
        </Card>
      </div>

      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Vet visits" sub="Booked + history"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <VetVisit name="Vet Tunde Adebayo" date="Today · 10 am" reason="Newcastle vaccination (Pen 3)" status="confirmed"/>
          <VetVisit name="Vet Tunde Adebayo" date="Sat May 24"   reason="Mastitis follow-up · Patience" status="confirmed"/>
          <VetVisit name="Vet Tunde Adebayo" date="Sat May 17"   reason="Mastitis treatment day 1"      status="done" last/>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function VaxFullRow({ v, last }) {
  const done = v.status === "done";
  const today = v.status === "due-today";
  return (
    <div style={{
      padding: "13px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
      background: today ? "var(--warn-soft)" : "transparent",
    }}>
      <div className="tnum" style={{
        width: 46, textAlign: "center", padding: "8px 0", borderRadius: 8,
        background: done ? "var(--good-soft)" : today ? "var(--bad)" : "var(--surface-sunk)",
        color: done ? "var(--good)" : today ? "#fff" : "var(--ink-3)",
        fontSize: 10.5, fontWeight: 700, letterSpacing: -0.1, lineHeight: 1,
      }}>
        {typeof v.day === "number" ? `D${v.day}` : v.day}
      </div>
      <div style={{
        width: 32, height: 32, borderRadius: 8,
        background: today ? "var(--bad)" : done ? "var(--good)" : "var(--primary-soft)",
        color: today ? "#fff" : done ? "#fff" : "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{done ? <IcCheck size={15}/> : <IcSyringe size={15}/>}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.1 }}>{v.name}</div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{v.route} · {v.who} · {v.date}</div>
      </div>
      {v.cost > 0 && <span className="tnum" style={{ fontSize: 12, fontWeight: 700, color: "var(--ink)" }}>{NGN(v.cost)}</span>}
    </div>
  );
}

function VetVisit({ name, date, reason, status, last }) {
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <Avatar name={name} size={32}/>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12.5, fontWeight: 700 }}>{name}</div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{date} · {reason}</div>
      </div>
      <Pill tone={status === "done" ? "good" : "primary"} size="sm">{status === "done" ? "Done" : "Confirmed"}</Pill>
    </div>
  );
}

Object.assign(window, {
  LivestockHubScreen, MicroKpi, AlertRow, LvCard,
  PoultryFlockScreen, LayerFlockScreen, DailyRoutineScreen, VaccinationScheduleScreen,
  RoutineRow, VaxRow, WeightChart, LayerHdpChart, EggSlot, RecordTile, VaxFullRow, VetVisit,
});
