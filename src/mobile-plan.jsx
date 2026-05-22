// mobile-plan.jsx — Plan phase: budget builder, cropping calendar, expected ROI.
// PRD §5.1 — auto-calculated totals, expected profit, status colors.

const { useState: useStatePln } = React;

function PlanScreen({ enterprise = "crop", lang = "en", initialTab = "budget" }) {
  const [tab, setTab] = useStatePln(initialTab); // budget | calendar | yield
  const e = enterprise === "crop" ? ENTERPRISES["crop-maize-blockA"] : ENTERPRISES["poultry-pen3"];

  return (
    <PhoneScroll>
      <TopBar title="Plan a season" right={
        <Pill tone="primary" size="sm" soft>{enterprise === "crop" ? "Crop" : "Poultry"}</Pill>
      }/>

      {/* Hero — money summary */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={18} style={{
          background: "linear-gradient(150deg, var(--surface) 0%, var(--primary-soft) 100%)",
        }}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>
            {enterprise === "crop" ? "Block A · 1.6 ha · SAMMAZ 15" : "Pen 3 · Cobb 500 · 1,000 birds"}
          </div>
          <div style={{ fontFamily: "var(--font-serif)", fontSize: 28, lineHeight: 1.1, letterSpacing: -0.6, marginTop: 6 }}>
            {enterprise === "crop" ? "Maize · 2026 Wet Season" : "Broilers · Batch 17"}
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 10 }}>
            <MoneyLabel small label={gt(lang, "moneyToSpend")} amount={e.budget}/>
            <MoneyLabel small label={gt(lang, "moneyExpected")} amount={e.expectedRevenue}/>
            <MoneyLabel small label={gt(lang, "expectedProfit")} amount={e.expectedProfit} tone="good"/>
          </div>
          <div style={{ marginTop: 14, padding: "10px 12px", background: "var(--surface)", borderRadius: 12 }}>
            <div style={{ display: "flex", justifyContent: "space-between", fontSize: 11, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>
              <span>Break-even price</span>
              <span>Return on Investment</span>
            </div>
            <div style={{ marginTop: 4, display: "flex", justifyContent: "space-between" }}>
              <span className="tnum" style={{ fontSize: 18, fontWeight: 700, letterSpacing: -0.3 }}>
                {enterprise === "crop" ? "₦206/kg" : "₦1,560/bird"}
              </span>
              <Pill tone="good">
                <IcTrendUp size={11}/>
                <span className="tnum">{enterprise === "crop" ? "133%" : "54%"}</span>
              </Pill>
            </div>
          </div>
        </Card>
      </div>

      {/* Tabs */}
      <div style={{ padding: "16px 18px 0", display: "flex", gap: 6 }}>
        {[{ id: "budget", l: "Budget" }, { id: "calendar", l: "Calendar" }, { id: "yield", l: "Expected" }].map(x => (
          <button key={x.id} onClick={() => setTab(x.id)} style={{
            padding: "7px 14px", borderRadius: 999, border: 0,
            background: tab === x.id ? "var(--ink)" : "var(--surface)",
            color: tab === x.id ? "var(--surface)" : "var(--ink-2)",
            fontSize: 12, fontWeight: 600, letterSpacing: -0.1,
            boxShadow: tab === x.id ? "none" : "0 0 0 0.5px var(--border)",
          }}>{x.l}</button>
        ))}
      </div>

      {/* Budget tab */}
      {tab === "budget" && (
        <div style={{ padding: "14px 18px 0" }}>
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "12px 14px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Cost breakdown</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>10 categories · per hectare ₦{Math.round(e.budget / 1.6).toLocaleString()}</div>
              </div>
              <button style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>
                <IcPlus size={11}/> Add
              </button>
            </div>
            {CROP_BUDGET_LINES.slice(0, 7).map((l, i) => (
              <BudgetLine key={l.id} line={l} total={e.budget} last={i === 6}/>
            ))}
            <button style={{
              width: "100%", padding: "10px 14px", textAlign: "left",
              background: "transparent", border: 0, color: "var(--primary)",
              fontSize: 12, fontWeight: 600, borderTop: "0.5px solid var(--hairline)",
            }}>Show 3 more categories →</button>
          </Card>

          <Card pad={14} style={{ marginTop: 12 }}>
            <SectionHead title="Expected revenue" sub="Yield × unit price"/>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}>
              <Stat label="Yield expected" value={enterprise === "crop" ? `${e.expectedYieldT} t` : `${e.expectedWeightKg} kg/bird`}
                    sub={enterprise === "crop" ? `${(e.expectedYieldT / 1.6).toFixed(1)} t/ha` : `× ${e.birdCount.toLocaleString()} birds`}/>
              <Stat label="Unit price" value={enterprise === "crop" ? "₦480/kg" : "₦4,800/bird"}
                    sub={enterprise === "crop" ? "Iseyin market avg." : "Sayedero contract"}/>
            </div>
          </Card>

          <Card pad={14} style={{ marginTop: 12, background: "var(--good-soft)", border: "0.5px solid color-mix(in oklch, var(--good) 30%, transparent)" }}>
            <div style={{ display: "flex", gap: 10, alignItems: "flex-start" }}>
              <div style={{
                width: 32, height: 32, borderRadius: 8,
                background: "var(--good)", color: "#fff",
                display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
              }}><IcSpark size={18}/></div>
              <div style={{ fontSize: 12.5, color: "var(--ink-2)", lineHeight: 1.4 }}>
                <b style={{ color: "var(--good)" }}>Profitable plan.</b> At these prices and yield you'd make{" "}
                <span className="tnum"><b>{NGN(e.expectedProfit)}</b></span> profit. Maize prices fell 12% last season — break-even still safe.
              </div>
            </div>
          </Card>
        </div>
      )}

      {tab === "calendar" && <PlanCalendar enterprise={enterprise} />}
      {tab === "yield" && <PlanYield enterprise={enterprise} e={e}/>}

      {/* CTA */}
      <div style={{ padding: "20px 18px 0" }}>
        <Btn full size="lg" icon={<IcCheck size={18}/>}>Lock plan · Generate {enterprise === "crop" ? "28-task calendar" : "56-task calendar"}</Btn>
        <div style={{ marginTop: 8, textAlign: "center", fontSize: 11, color: "var(--ink-3)" }}>
          You can adjust the plan any time — variance is tracked in Evaluate.
        </div>
      </div>
    </PhoneScroll>
  );
}

function BudgetLine({ line, total, last }) {
  const pct = (line.planned / total) * 100;
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 32, height: 32, borderRadius: 8,
        background: "var(--surface-sunk)", color: "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>
        <ActivityIcon name={line.icon} size={16}/>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline" }}>
          <span style={{ fontSize: 13, fontWeight: 600 }}>{line.label}</span>
          <span className="tnum" style={{ fontSize: 13, fontWeight: 700 }}>{NGN(line.planned)}</span>
        </div>
        <div style={{ display: "flex", alignItems: "center", gap: 8, marginTop: 4 }}>
          <div style={{ flex: 1, height: 3, background: "var(--surface-sunk)", borderRadius: 999 }}>
            <div style={{ width: `${pct}%`, height: "100%", background: "var(--primary)", borderRadius: 999 }}/>
          </div>
          <span className="tnum" style={{ fontSize: 10, color: "var(--ink-3)", minWidth: 30, textAlign: "right" }}>{pct.toFixed(0)}%</span>
        </div>
      </div>
    </div>
  );
}

// ─────────── Calendar tab (Today / This week / Season) ───────────
function PlanCalendar({ enterprise }) {
  const acts = enterprise === "crop" ? [
    { day: 0, label: "Land prep — Block A1", who: "Sani · ₦60k", icon: "tractor", done: true },
    { day: 12, label: "Plant SAMMAZ 15", who: "Family · ₦35k", icon: "sprout", done: true },
    { day: 18, label: "Pre-emergence herbicide", who: "Sani · ₦18k", icon: "leaf", done: true },
    { day: 30, label: "1st fertilizer · NPK", who: "Sani · ₦92k", icon: "seed", done: true },
    { day: 38, label: "Weeding round 1", who: "Casual ×4 · ₦22k", icon: "leaf", done: true },
    { day: 49, label: "Top-dress · Urea", who: "Sani · ₦92k", icon: "seed", done: false, today: true },
    { day: 56, label: "Scout for fall armyworm", who: "Sani", icon: "leaf", done: false },
    { day: 64, label: "2nd weeding", who: "Casual ×4 · ₦22k", icon: "leaf", done: false },
    { day: 100, label: "Harvest Block A1", who: "Casual ×6 · ₦80k", icon: "tractor", done: false },
    { day: 105, label: "Threshing & bagging", who: "Sani · ₦40k", icon: "bag", done: false },
    { day: 110, label: "Sell to Iseyin market", who: "Lekan", icon: "cart", done: false },
  ] : [
    { day: 1,  label: "Day 1 — Marek vaccine", who: "Vet · ₦8k",     icon: "syringe", done: true },
    { day: 7,  label: "Day 7 — Newcastle (drink)", who: "You",        icon: "syringe", done: true },
    { day: 14, label: "Day 14 — Gumboro D1",      who: "You",        icon: "syringe", done: true },
    { day: 18, label: "Day 18 — Newcastle (eye)", who: "Vet · ₦8k",  icon: "syringe", done: false, today: true, critical: true },
    { day: 21, label: "Day 21 — Gumboro D2",      who: "You",        icon: "syringe", done: false },
    { day: 28, label: "Weigh sample (10 birds)",  who: "You",        icon: "scale", done: false },
    { day: 35, label: "Switch to finisher feed",  who: "You",        icon: "chicken", done: false },
    { day: 42, label: "Weigh sample (10 birds)",  who: "You",        icon: "scale", done: false },
    { day: 49, label: "Withdraw medications",     who: "Vet · ₦4k",  icon: "vet", done: false },
    { day: 56, label: "Depopulate / sell",        who: "Crew · ₦40k", icon: "cart", done: false },
  ];

  return (
    <div style={{ padding: "14px 18px 0" }}>
      {/* Next 14 days mini calendar */}
      <Card pad={12}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginBottom: 10 }}>
          <div style={{ fontSize: 13, fontWeight: 700 }}>Next 14 days</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>May 13 – 26</div>
        </div>
        <div style={{ display: "grid", gridTemplateColumns: "repeat(7, 1fr)", gap: 4 }}>
          {CALENDAR_14.map(d => (
            <div key={d.date} style={{
              padding: "6px 4px", textAlign: "center", borderRadius: 8,
              background: d.today ? "var(--primary)" : d.highlight ? "var(--warn-soft)" : "var(--surface-sunk)",
              color: d.today ? "var(--primary-ink)" : d.highlight ? "var(--warn)" : "var(--ink-2)",
              border: d.today ? 0 : "0.5px solid var(--border)",
              minHeight: 50, display: "flex", flexDirection: "column", justifyContent: "space-between",
            }}>
              <div style={{ fontSize: 9, fontWeight: 600, opacity: 0.85 }}>{d.date.split(" ")[0]}</div>
              <div className="tnum" style={{ fontSize: 14, fontWeight: 700 }}>{d.date.split(" ")[1]}</div>
              <div style={{ fontSize: 9 }}>
                {d.tasks === 0 ? "·" : `${d.tasks} task${d.tasks > 1 ? "s" : ""}`}
              </div>
            </div>
          ))}
        </div>
      </Card>

      {/* Full activity timeline */}
      <Card pad={0} style={{ marginTop: 12, overflow: "hidden" }}>
        <div style={{ padding: "12px 14px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
          <div>
            <div style={{ fontSize: 14, fontWeight: 700 }}>Full season · {acts.length} activities</div>
            <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Auto-generated from budget + variety</div>
          </div>
          <Pill tone="primary" size="sm" soft>Day {enterprise === "crop" ? 49 : 18}</Pill>
        </div>
        <div style={{ padding: "0 14px" }}>
          {acts.map((a, i) => <ActivityRow key={i} act={a} last={i === acts.length - 1}/>)}
        </div>
      </Card>
    </div>
  );
}

function ActivityRow({ act, last }) {
  const fg = act.today ? "var(--primary)" : act.done ? "var(--ink-3)" : "var(--ink)";
  return (
    <div style={{ display: "flex", gap: 12, padding: "10px 0", position: "relative", borderBottom: last ? 0 : "0.5px solid var(--hairline)" }}>
      {/* Day pill */}
      <div className="tnum" style={{
        width: 38, flexShrink: 0,
        fontSize: 11, fontWeight: 700, textAlign: "center",
        padding: "8px 0", borderRadius: 8,
        background: act.today ? "var(--primary-soft)" : "var(--surface-sunk)",
        color: act.today ? "var(--primary)" : "var(--ink-3)",
        alignSelf: "flex-start", letterSpacing: -0.1,
      }}>
        D{act.day}
      </div>
      <div style={{
        width: 30, height: 30, borderRadius: 8, flexShrink: 0,
        background: act.done ? "var(--surface-sunk)" : "var(--primary-soft)",
        color: act.done ? "var(--ink-3)" : "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center",
        alignSelf: "flex-start", marginTop: 2,
      }}>
        {act.done ? <IcCheck size={16}/> : <ActivityIcon name={act.icon} size={14}/>}
      </div>
      <div style={{ flex: 1, minWidth: 0, alignSelf: "center" }}>
        <div style={{
          fontSize: 13, fontWeight: 600, color: fg,
          textDecoration: act.done ? "line-through" : "none",
          letterSpacing: -0.1, lineHeight: 1.25,
        }}>{act.label}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2, display: "flex", alignItems: "center", gap: 6 }}>
          <span>{act.who}</span>
          {act.critical && <Pill tone="bad" size="sm" soft>Critical</Pill>}
          {act.today && <Pill tone="primary" size="sm" soft>Today</Pill>}
        </div>
      </div>
    </div>
  );
}

// ─────────── Expected yield breakdown ───────────
function PlanYield({ enterprise, e }) {
  return (
    <div style={{ padding: "14px 18px 0" }}>
      {enterprise === "crop" ? (
        <Card pad={14}>
          <SectionHead title="Block-by-block expected yield"/>
          {(e.blocks || []).map(b => (
            <div key={b.name} style={{ display: "flex", alignItems: "center", gap: 10, padding: "10px 0", borderBottom: "0.5px solid var(--hairline)" }}>
              <div style={{
                width: 32, height: 32, borderRadius: 8, background: "var(--good-soft)",
                color: "var(--good)", display: "flex", alignItems: "center", justifyContent: "center",
              }}><IcSprout size={18}/></div>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 13, fontWeight: 600 }}>{b.name}</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{b.size} ha · {b.crop} · {b.obstacles} obstacles</div>
              </div>
              <div style={{ textAlign: "right" }}>
                <div className="tnum" style={{ fontSize: 13, fontWeight: 700 }}>{(b.size * 5).toFixed(1)} t</div>
                <div style={{ fontSize: 10, color: "var(--ink-3)" }}>5 t/ha target</div>
              </div>
            </div>
          ))}
          <Btn size="sm" tone="ghost" style={{ marginTop: 8 }} icon={<IcMap size={14}/>}>Edit block layout</Btn>
        </Card>
      ) : (
        <Card pad={14}>
          <SectionHead title="Pen-level expected output"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10 }}>
            <Stat label="Target FCR" value={e.expectedFCR} sub="kg feed / kg gain"/>
            <Stat label="Target mortality" value={`${e.expectedMortality}%`} sub="industry 5-6%"/>
            <Stat label="Days on feed" value={`${e.targetDaysOnFeed} d`} sub="from stocking"/>
            <Stat label="Market weight" value={`${e.expectedWeightKg} kg`} sub="per bird"/>
          </div>
        </Card>
      )}

      {/* ROI scenarios */}
      <Card pad={14} style={{ marginTop: 12 }}>
        <SectionHead title="What if prices change?"/>
        <div style={{ display: "grid", gap: 8 }}>
          {[{ shift: "-15%", profit: e.expectedProfit * 0.55, tone: "warn" },
            { shift: "Base",  profit: e.expectedProfit,        tone: "good" },
            { shift: "+10%",  profit: e.expectedProfit * 1.30, tone: "good" }].map(s => (
            <div key={s.shift} style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <span style={{ fontSize: 11, fontWeight: 600, width: 44 }}>{s.shift}</span>
              <div style={{ flex: 1, height: 8, background: "var(--surface-sunk)", borderRadius: 4, overflow: "hidden" }}>
                <div style={{
                  width: `${Math.max(8, (s.profit / (e.expectedProfit * 1.30)) * 100)}%`,
                  height: "100%",
                  background: s.tone === "good" ? "var(--good)" : "var(--warn)",
                }}/>
              </div>
              <span className="tnum" style={{ fontSize: 12, fontWeight: 700, width: 86, textAlign: "right" }}>{NGN(s.profit)}</span>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}

Object.assign(window, { PlanScreen, PlanCalendar });
