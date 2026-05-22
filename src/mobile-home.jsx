// mobile-home.jsx — Today's Farm Work (the daily-user home screen).
// PRD §7 M7: "Today's Farm Work as the default home screen for field officers
// and smallholders (not a dashboard, not a list of menus — just 'what to do today')"

const { useState: useStateHome, useMemo: useMemoHome } = React;

// ─────────── Weather strip ───────────
function WeatherStrip({ lang = "en" }) {
  return (
    <div style={{
      display: "flex", alignItems: "center", gap: 12,
      padding: "10px 14px",
      background: "var(--surface)",
      border: "0.5px solid var(--border)",
      borderRadius: "var(--r-md)",
    }}>
      <div style={{
        width: 38, height: 38, borderRadius: 12,
        background: "var(--warn-soft)", color: "var(--warn)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}><IcSun size={22} /></div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 14, fontWeight: 600, color: "var(--ink)" }}>32° · partly cloudy</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 1 }}>
          <span style={{ color: "var(--bad)", fontWeight: 600 }}>Rain expected 5 pm</span> — delay spraying
        </div>
      </div>
      <div style={{ textAlign: "right", fontSize: 11, color: "var(--ink-3)", lineHeight: 1.3 }}>
        <div className="tnum" style={{ fontWeight: 600, color: "var(--ink)" }}>26 → 33°</div>
        <div>Humid 78%</div>
      </div>
    </div>
  );
}

// ─────────── Today summary ribbon ───────────
function TodayRibbon({ tasks }) {
  const done = tasks.filter(t => t.status === "done").length;
  const total = tasks.length;
  const pct = Math.round((done / total) * 100);
  return (
    <Card pad={16} style={{
      background: "linear-gradient(160deg, var(--primary) 0%, var(--primary-2) 100%)",
      color: "var(--primary-ink)",
      border: 0, position: "relative", overflow: "hidden",
    }}>
      {/* Subtle leaf glyph in corner */}
      <div style={{ position: "absolute", right: -20, top: -20, opacity: 0.10 }}>
        <IcLeaf size={140} stroke={1.2} />
      </div>
      <div style={{ position: "relative", display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
        <div style={{ minWidth: 0 }}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.06, textTransform: "uppercase", opacity: 0.7 }}>
            Today's Farm Work
          </div>
          <div className="tnum" style={{
            fontFamily: "var(--font-serif)", fontSize: 44, lineHeight: 1, marginTop: 6,
            letterSpacing: -1.5, fontWeight: 400,
          }}>
            {done}<span style={{ opacity: 0.55, fontSize: 28 }}>/{total}</span>
          </div>
          <div style={{ fontSize: 12, marginTop: 6, opacity: 0.85, whiteSpace: "nowrap" }}>
            {done} done · <span className="tnum">{pct}%</span> complete
          </div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-end", gap: 8 }}>
          <Pill tone="neutral" soft style={{
            background: "color-mix(in oklch, #fff 15%, transparent)",
            color: "var(--primary-ink)",
          }}>
            <IcMoney size={11}/>
            <span className="tnum">₦16,800 today</span>
          </Pill>
          <div style={{ fontSize: 11, opacity: 0.7, textAlign: "right" }}>
            <Dot tone="warn" size={6} style={{ marginRight: 4 }}/>
            1 critical vaccine
          </div>
        </div>
      </div>
      {/* progress dots */}
      <div style={{ marginTop: 14, display: "flex", gap: 4 }}>
        {tasks.map((t, i) => (
          <div key={t.id} style={{
            flex: 1, height: 4, borderRadius: 2,
            background: t.status === "done" ? "var(--primary-ink)" :
                        t.status === "due"  ? "color-mix(in oklch, #fff 50%, transparent)" :
                                              "color-mix(in oklch, #fff 18%, transparent)",
          }}/>
        ))}
      </div>
    </Card>
  );
}

// ─────────── Quick action row (4 big tiles) ───────────
function QuickActions({ onNav, lang = "en" }) {
  const items = [
    { id: "record", label: gt(lang, "recordActivity"), icon: <IcMic size={22} />,    tone: "voice" },
    { id: "expense", label: gt(lang, "addExpense"),    icon: <IcReceipt size={22} />, tone: "accent" },
    { id: "harvest", label: gt(lang, "addHarvest"),    icon: <IcTractor size={22}/>, tone: "good" },
    { id: "report", label: gt(lang, "viewReport"),     icon: <IcChart size={22} />,   tone: "primary" },
  ];
  return (
    <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
      {items.map(it => (
        <PictureTile key={it.id} icon={it.icon} label={it.label} tone={it.tone}
                     onClick={() => onNav?.(it.id)} />
      ))}
    </div>
  );
}

// ─────────── Task row ───────────
function TaskRow({ task, onToggle }) {
  const done = task.status === "done";
  const due  = task.status === "due";
  return (
    <div style={{
      display: "flex", alignItems: "flex-start", gap: 10, padding: "12px 0",
      borderBottom: "0.5px solid var(--hairline)",
    }}>
      <button onClick={onToggle} style={{
        width: 24, height: 24, borderRadius: 999, marginTop: 1,
        background: done ? "var(--good)" : "var(--surface)",
        border: done ? 0 : `2px solid ${due ? "var(--warn)" : "var(--ink-4)"}`,
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>
        {done && <IcCheck size={14} color="#fff" />}
      </button>
      <div style={{
        width: 32, height: 32, borderRadius: 8,
        background: done ? "var(--surface-sunk)" : "var(--primary-soft)",
        color: done ? "var(--ink-4)" : "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>
        <ActivityIcon name={task.icon} size={18}/>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{
          fontSize: 14, fontWeight: 600, color: done ? "var(--ink-3)" : "var(--ink)",
          textDecoration: done ? "line-through" : "none",
          letterSpacing: -0.15, lineHeight: 1.25,
        }}>{task.title}</div>
        <div style={{ fontSize: 11.5, color: "var(--ink-3)", marginTop: 3, display: "flex", alignItems: "center", gap: 6 }}>
          <span style={{ fontWeight: 600 }}>{task.enterprise}</span>
          {task.quantity && (<><span>·</span><span>{task.quantity}</span></>)}
        </div>
        <div style={{ marginTop: 6, display: "flex", alignItems: "center", gap: 6, flexWrap: "wrap" }}>
          <Pill tone={done ? "neutral" : due ? "warn" : "neutral"} size="sm">
            <span className="tnum">{task.time}</span>
          </Pill>
          <Pill tone="neutral" size="sm" soft><IcUser size={9}/>{task.who}</Pill>
          {task.critical && <Pill tone="bad" size="sm" soft><IcWarn size={9}/>Critical</Pill>}
          {task.weatherFlag === "rain" && <Pill tone="info" size="sm" soft><IcRain size={9}/>Rain risk</Pill>}
        </div>
      </div>
    </div>
  );
}

// ─────────── Today's Farm Work screen ───────────
function HomeScreen({ persona = "smallholder", lang = "en", online = true, onNav }) {
  const farm = persona === "smallholder" ? FARMS.smallholder : FARMS.commercial;
  const [tasks, setTasks] = useStateHome(TODAYS_TASKS);
  const done = tasks.filter(t => t.status === "done").length;
  const totalSpend = 16_800; // demo

  const toggle = (id) => setTasks(ts => ts.map(t =>
    t.id === id ? { ...t, status: t.status === "done" ? "due" : "done" } : t
  ));

  const headerName = persona === "smallholder" ? "Musa" : "Lekan";
  const farmName = persona === "smallholder" ? "Musa's Farm" : "Lekan Adesina Farms";

  return (
    <PhoneScroll>
      {/* Header */}
      <div style={{ padding: "60px 18px 6px" }}>
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
          <GitakoLogo size={18} />
          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <SyncBanner online={online} pending={online ? 0 : 3} />
            <button style={{
              width: 32, height: 32, borderRadius: 999, background: "var(--surface)",
              border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center",
              position: "relative",
            }}>
              <IcBell size={16}/>
              <span style={{
                position: "absolute", top: 4, right: 4, width: 7, height: 7,
                borderRadius: 999, background: "var(--bad)",
                boxShadow: "0 0 0 1.5px var(--surface)",
              }}/>
            </button>
          </div>
        </div>
        <div style={{ marginTop: 14, display: "flex", alignItems: "center", gap: 12 }}>
          <Avatar name={headerName} size={40}/>
          <div>
            <div style={{ fontSize: 12, color: "var(--ink-3)", fontWeight: 500 }}>
              Good morning, {headerName}
            </div>
            <div style={{ fontSize: 18, fontWeight: 700, letterSpacing: -0.4, lineHeight: 1.1 }}>
              {farmName}
            </div>
            <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 1, display: "flex", alignItems: "center", gap: 4 }}>
              <IcLocation size={10}/>{farm.location} · {farm.season}
            </div>
          </div>
        </div>
      </div>

      {/* Today ribbon */}
      <div style={{ padding: "16px 18px 0" }}>
        <TodayRibbon tasks={tasks}/>
      </div>

      {/* Quick actions */}
      <div style={{ padding: "14px 18px 0" }}>
        <QuickActions onNav={onNav} lang={lang}/>
      </div>

      {/* Weather */}
      <div style={{ padding: "14px 18px 0" }}>
        <WeatherStrip lang={lang}/>
      </div>

      {/* Tasks list */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead
          title={`${gt(lang, "todaysFarmWork")} · Tue, May 19`}
          sub={`${done} of ${tasks.length} done · ${gt(lang, "todaysSpending")} ${NGN(totalSpend)}`}
          action={<Pill tone="primary" size="sm" soft>This week</Pill>}
        />
        <div>
          {tasks.map(t => (
            <TaskRow key={t.id} task={t} onToggle={() => toggle(t.id)} />
          ))}
        </div>
      </div>

      {/* Enterprise glance */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="My enterprises"
                     action={<button style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>See all</button>} />
        <div style={{ display: "grid", gap: 10 }}>
          <EnterpriseTile e={ENTERPRISES["crop-maize-blockA"]} />
          <EnterpriseTile e={ENTERPRISES["poultry-pen3"]} />
        </div>
      </div>

      {/* Loop overview teaser */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="The farm loop" sub="Plan → Do → Record → Evaluate"/>
        <Card pad={14} style={{ background: "var(--surface)" }}>
          <LoopMini phase="do" />
        </Card>
      </div>
    </PhoneScroll>
  );
}

// ─────────── Enterprise tile (used on Home + Plan + Evaluate) ───────────
function EnterpriseTile({ e }) {
  const isCrop = e.type === "crop";
  const bvar = ((e.spent - e.budget) / e.budget) * 100;
  const tone = e.status === "good" ? "good" : e.status === "warn" ? "warn" : "bad";
  return (
    <Card pad={14}>
      <div style={{ display: "flex", alignItems: "flex-start", gap: 12 }}>
        <div style={{
          width: 44, height: 44, borderRadius: 12,
          background: isCrop ? "var(--good-soft)" : "var(--accent-soft)",
          color: isCrop ? "var(--good)" : "var(--accent-ink)",
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>
          {isCrop ? <IcSprout size={24}/> : <IcChicken size={24}/>}
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", alignItems: "flex-start", justifyContent: "space-between", gap: 8 }}>
            <div>
              <div style={{ fontSize: 14, fontWeight: 700, letterSpacing: -0.2, lineHeight: 1.2 }}>{e.label}</div>
              <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 1 }}>
                {isCrop ? `${e.variety} · ${e.blockSizeHa} ha` : `${e.breed} · ${e.birdCount.toLocaleString()} birds`}
              </div>
            </div>
            <Pill tone={tone} size="sm">
              {tone === "good" ? "On track" : tone === "warn" ? "Watch" : "Off track"}
            </Pill>
          </div>
          {/* metrics */}
          <div style={{ marginTop: 10, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Spent" value={NGN(e.spent)} sub={`of ${NGN(e.budget)}`} />
            <Stat label="Activities" value={`${e.activitiesDone}/${e.activitiesPlanned}`} sub={e.activitiesDelayed ? `${e.activitiesDelayed} late` : "on time"} />
            {isCrop
              ? <Stat label="Yield" value={e.actualYieldT ? `${e.actualYieldT} t` : `${e.expectedYieldT} t exp.`} sub={e.actualYieldT ? "actual" : "expected"} />
              : <Stat label={e.expectedFCR ? "FCR" : "HDP"} value={e.actualFCR ? `${e.actualFCR}` : `${e.actualHDP ?? e.expectedHDP}%`} sub={e.expectedFCR ? `target ${e.expectedFCR}` : "today"} />}
          </div>
          <div style={{ marginTop: 10 }}>
            <Progress value={e.spent} max={e.budget} tone={tone === "bad" ? "bad" : tone === "warn" ? "warn" : "good"} expected={e.budget * 0.9} />
          </div>
        </div>
      </div>
    </Card>
  );
}

function Stat({ label, value, sub }) {
  return (
    <div>
      <div style={{ fontSize: 9.5, fontWeight: 600, letterSpacing: 0.05, textTransform: "uppercase", color: "var(--ink-3)" }}>{label}</div>
      <div className="tnum" style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.2, marginTop: 2, color: "var(--ink)" }}>{value}</div>
      {sub && <div style={{ fontSize: 10, color: "var(--ink-3)", marginTop: 1 }}>{sub}</div>}
    </div>
  );
}

// ─────────── Mini loop indicator (4 dots: plan→do→record→evaluate) ───────────
function LoopMini({ phase = "do" }) {
  const phases = [
    { id: "plan",     label: "Plan",     icon: <IcCalendar size={16}/>, desc: "Budget & calendar" },
    { id: "do",       label: "Do",       icon: <IcSun size={16}/>,      desc: "Today's work" },
    { id: "record",   label: "Record",   icon: <IcMic size={16}/>,      desc: "Voice & photo" },
    { id: "evaluate", label: "Evaluate", icon: <IcChart size={16}/>,    desc: "Plan vs actual" },
  ];
  const activeIdx = phases.findIndex(p => p.id === phase);
  return (
    <div>
      <div style={{ display: "flex", alignItems: "center", gap: 4 }}>
        {phases.map((p, i) => (
          <React.Fragment key={p.id}>
            <div style={{ flex: 1, textAlign: "center" }}>
              <div style={{
                width: 36, height: 36, borderRadius: 12, margin: "0 auto",
                background: i === activeIdx ? "var(--primary)" : i < activeIdx ? "var(--primary-soft)" : "var(--surface-sunk)",
                color: i === activeIdx ? "var(--primary-ink)" : i < activeIdx ? "var(--primary)" : "var(--ink-3)",
                display: "flex", alignItems: "center", justifyContent: "center",
              }}>{p.icon}</div>
              <div style={{ fontSize: 11, fontWeight: 600, marginTop: 4, color: i === activeIdx ? "var(--ink)" : "var(--ink-3)" }}>
                {p.label}
              </div>
            </div>
            {i < phases.length - 1 && (
              <div style={{ width: 18, height: 1, background: "var(--hairline)", marginBottom: 16 }}/>
            )}
          </React.Fragment>
        ))}
      </div>
      <div style={{ marginTop: 8, fontSize: 11.5, color: "var(--ink-3)", textAlign: "center" }}>
        You're in <b style={{ color: "var(--primary)" }}>{phases[activeIdx].label}</b> — {phases[activeIdx].desc}
      </div>
    </div>
  );
}

Object.assign(window, { HomeScreen, EnterpriseTile, LoopMini, Stat, WeatherStrip, TodayRibbon, QuickActions, TaskRow });
