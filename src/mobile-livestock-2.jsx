// mobile-livestock-2.jsx — Cattle herd, single animal profile, breeding,
// fish pond, health log, feed plan.

const { useState: useStateLv2 } = React;

// ═══════════════════════════════════════════════════════════
// 6. CATTLE HERD — individual animal cards
// ═══════════════════════════════════════════════════════════
function CattleHerdScreen({ onBack, onOpenAnimal }) {
  const [filter, setFilter] = useStateLv2("all");
  const filters = [
    { id: "all",       label: "All",        count: CATTLE.length },
    { id: "Lactating", label: "Lactating",  count: CATTLE.filter(c => c.status === "Lactating").length },
    { id: "Pregnant",  label: "Pregnant",   count: CATTLE.filter(c => c.status === "Pregnant").length },
    { id: "In heat",   label: "In heat",    count: CATTLE.filter(c => c.status === "In heat").length },
    { id: "Sick",      label: "Sick",       count: CATTLE.filter(c => c.status === "Sick").length },
    { id: "Calf",      label: "Calves",     count: CATTLE.filter(c => c.status === "Calf").length },
  ];
  const list = filter === "all" ? CATTLE : CATTLE.filter(c => c.status === filter);
  const e = ENTERPRISES["cattle-herd-1"];

  return (
    <PhoneScroll>
      <TopBar title="Cattle herd" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>Animal</Pill>
      }/>

      {/* Hero KPIs */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={16} style={{
          background: "linear-gradient(150deg, var(--voice-soft, var(--primary-soft)) 0%, var(--surface) 100%)",
        }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>{e.breed} · Sayedero</div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 22, lineHeight: 1.1, letterSpacing: -0.4, marginTop: 4 }}>
                {e.head} head · rotational
              </div>
            </div>
            <div style={{
              width: 52, height: 52, borderRadius: 14, flexShrink: 0,
              background: "var(--voice, var(--primary))", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcCow size={26}/></div>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Lactating"   value={e.lactating} sub="produces milk"/>
            <Stat label="Milk / day"   value={`${e.todaysMilkL} L`}/>
            <Stat label="Avg weight"  value={`${e.avgWeightKg} kg`}/>
            <Stat label="Next calving" value={e.nextCalving.split(" ").slice(0, 2).join(" ")} sub="Gloria"/>
          </div>
        </Card>
      </div>

      {/* Filter chips */}
      <div style={{ padding: "12px 18px 0", display: "flex", gap: 6, overflowX: "auto" }}>
        {filters.map(f => (
          <button key={f.id} onClick={() => setFilter(f.id)} style={{
            padding: "6px 12px", borderRadius: 999, border: 0, flexShrink: 0,
            background: filter === f.id ? "var(--ink)" : "var(--surface)",
            color: filter === f.id ? "var(--surface)" : "var(--ink-2)",
            fontSize: 11.5, fontWeight: 600, whiteSpace: "nowrap",
            boxShadow: filter === f.id ? "none" : "0 0 0 0.5px var(--border)",
          }}>{f.label} · {f.count}</button>
        ))}
      </div>

      {/* Search */}
      <div style={{ padding: "12px 18px 0" }}>
        <div style={{
          padding: "8px 12px", background: "var(--surface)", borderRadius: 10,
          border: "0.5px solid var(--border)",
          display: "flex", alignItems: "center", gap: 6,
        }}>
          <IcSearch size={14} color="var(--ink-3)"/>
          <span style={{ fontSize: 12.5, color: "var(--ink-3)" }}>Search by tag or name</span>
          <Pill tone="voice" size="sm" style={{ marginLeft: "auto" }}><IcMic size={9}/></Pill>
        </div>
      </div>

      {/* Animal cards */}
      <div style={{ padding: "14px 18px 0", display: "grid", gap: 8 }}>
        {list.map(c => <AnimalCard key={c.tag} a={c} onOpen={() => onOpenAnimal?.(c.tag)}/>)}
      </div>
    </PhoneScroll>
  );
}

function AnimalCard({ a, onOpen }) {
  const status = a.status;
  const tone =
    status === "Sick" ? "bad" :
    status === "In heat" ? "warn" :
    status === "Pregnant" ? "primary" :
    status === "Lactating" ? "good" :
    "neutral";
  return (
    <Card pad={12} onClick={onOpen} style={{ cursor: "pointer" }}>
      <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
        {/* Photo placeholder with deterministic hue */}
        <div style={{
          width: 48, height: 48, borderRadius: 12, flexShrink: 0,
          background: `oklch(82% 0.040 ${(a.photo * 30) % 360})`,
          color: `oklch(36% 0.060 ${(a.photo * 30) % 360})`,
          display: "flex", alignItems: "center", justifyContent: "center", overflow: "hidden",
          position: "relative",
        }}>
          <IcCow size={26}/>
          {/* sex glyph */}
          <span style={{
            position: "absolute", bottom: 2, right: 3,
            fontSize: 10, fontWeight: 700,
            color: a.sex === "F" ? "var(--bad)" : "var(--info, var(--primary))",
          }}>{a.sex === "F" ? "♀" : "♂"}</span>
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <span className="tnum" style={{ fontSize: 11, fontWeight: 700, color: "var(--ink-3)" }}>{a.tag}</span>
            <span style={{ fontSize: 14, fontWeight: 700, letterSpacing: -0.2 }}>· {a.name}</span>
          </div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>
            {a.breed} · {Math.floor(a.ageMonths / 12)}y {a.ageMonths % 12}m · <span className="tnum">{a.weightKg} kg</span>
          </div>
        </div>
        <div style={{ textAlign: "right" }}>
          <Pill tone={tone} size="sm">{status}</Pill>
          {a.milkL != null && (
            <div style={{ fontSize: 10.5, color: "var(--ink-3)", marginTop: 4 }}>
              <span className="tnum">{a.milkL} L</span>/day
            </div>
          )}
          {a.pregDays != null && (
            <div style={{ fontSize: 10.5, color: "var(--ink-3)", marginTop: 4 }}>
              Day <span className="tnum">{a.pregDays}</span>/280
            </div>
          )}
        </div>
      </div>
    </Card>
  );
}

// ═══════════════════════════════════════════════════════════
// 7. ANIMAL PROFILE — single cow lifetime card
// ═══════════════════════════════════════════════════════════
function AnimalProfileScreen({ onBack, tag = "NG-2304" }) {
  const a = CATTLE.find(c => c.tag === tag) || CATTLE[3];
  const [tab, setTab] = useStateLv2("overview");
  return (
    <PhoneScroll padBottom={32}>
      <TopBar title={a.tag} onBack={onBack} right={
        <button style={{ width: 32, height: 32, borderRadius: 999, background: "var(--surface)", border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <IcShare size={15}/>
        </button>
      }/>

      {/* Hero */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={16}>
          <div style={{ display: "flex", gap: 14, alignItems: "center" }}>
            <div style={{
              width: 72, height: 72, borderRadius: 18,
              background: `oklch(82% 0.040 ${(a.photo * 30) % 360})`,
              color: `oklch(36% 0.060 ${(a.photo * 30) % 360})`,
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcCow size={40}/></div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>
                <span className="tnum">{a.tag}</span> · {a.sex === "F" ? "Female ♀" : "Male ♂"}
              </div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 30, lineHeight: 1.05, letterSpacing: -0.5 }}>{a.name}</div>
              <div style={{ fontSize: 11.5, color: "var(--ink-3)", marginTop: 2 }}>{a.breed} · {Math.floor(a.ageMonths / 12)}y {a.ageMonths % 12}m</div>
            </div>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Weight"   value={`${a.weightKg} kg`} sub="+12 vs Q1"/>
            <Stat label="Milk"     value={a.milkL ? `${a.milkL} L` : "—"} sub={a.milkL ? "247 days in milk" : "dry"}/>
            <Stat label="Status"   value={a.status}/>
          </div>
        </Card>
      </div>

      {/* Tabs */}
      <div style={{ padding: "14px 18px 0", display: "flex", gap: 6 }}>
        {[
          { id: "overview", l: "Lifetime" },
          { id: "production", l: "Production" },
          { id: "health", l: "Health" },
        ].map(x => (
          <button key={x.id} onClick={() => setTab(x.id)} style={{
            padding: "7px 14px", borderRadius: 999, border: 0,
            background: tab === x.id ? "var(--ink)" : "var(--surface)",
            color: tab === x.id ? "var(--surface)" : "var(--ink-2)",
            fontSize: 12, fontWeight: 600,
            boxShadow: tab === x.id ? "none" : "0 0 0 0.5px var(--border)",
          }}>{x.l}</button>
        ))}
      </div>

      {/* Lifetime timeline */}
      {tab === "overview" && (
        <div style={{ padding: "14px 18px 0" }}>
          <SectionHead title="Lifetime timeline" sub={`${COW_TIMELINE.length} events · since Apr 2023`}/>
          <Card pad={14} style={{ position: "relative" }}>
            {/* Spine line */}
            <div style={{
              position: "absolute", left: 33, top: 24, bottom: 24,
              width: 2, background: "var(--border)",
            }}/>
            {COW_TIMELINE.map((e, i) => (
              <TimelineEvent key={i} e={e} last={i === COW_TIMELINE.length - 1}/>
            ))}
          </Card>
        </div>
      )}

      {/* Production */}
      {tab === "production" && (
        <div style={{ padding: "14px 18px 0" }}>
          <Card pad={14}>
            <SectionHead title="Weight history" sub="Quarterly · post-calving dip in Q3·25"/>
            <CowWeightChart/>
          </Card>
          <Card pad={14} style={{ marginTop: 10 }}>
            <SectionHead title="Milk production · current lactation" sub="Week 1 → 14"/>
            <MilkChart/>
            <div style={{ marginTop: 10, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
              <Stat label="Peak yield" value="12.0 L" sub="Week 5"/>
              <Stat label="Total" value="2,140 L" sub="247 days"/>
              <Stat label="Avg / day" value="8.7 L"/>
            </div>
          </Card>
        </div>
      )}

      {/* Health */}
      {tab === "health" && (
        <div style={{ padding: "14px 18px 0" }}>
          <Card pad={14}>
            <SectionHead title="Vaccination record"/>
            <CompactRow icon={<IcSyringe size={14}/>} title="FMD"  date="Mar 22 · 2026" tone="good" pill="Done"/>
            <CompactRow icon={<IcSyringe size={14}/>} title="CBPP" date="Mar 22 · 2026" tone="good" pill="Done"/>
            <CompactRow icon={<IcSyringe size={14}/>} title="7-in-1" date="May 10 · 2023" tone="good" pill="Done"/>
            <CompactRow icon={<IcSyringe size={14}/>} title="Anthrax" date="Sep 06" tone="primary" pill="Upcoming" last/>
          </Card>
          <Card pad={14} style={{ marginTop: 10 }}>
            <SectionHead title="Incidents (lifetime · 1)"/>
            <CompactRow icon={<IcWarn size={14}/>} title="Ketosis" date="Nov 10 · 2025" tone="warn" pill="Resolved" last/>
          </Card>
        </div>
      )}

      <div style={{ padding: "20px 18px 0", display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
        <Btn size="md" icon={<IcMic size={16}/>}>Record event</Btn>
        <Btn size="md" tone="ghost" icon={<IcVet size={16}/>}>Call vet</Btn>
      </div>
    </PhoneScroll>
  );
}

function TimelineEvent({ e, last }) {
  const palette = {
    good:    { bg: "var(--good)", fg: "#fff" },
    warn:    { bg: "var(--warn)", fg: "#fff" },
    bad:     { bg: "var(--bad)", fg: "#fff" },
    primary: { bg: "var(--primary)", fg: "#fff" },
    neutral: { bg: "var(--ink-4)", fg: "#fff" },
  }[e.tone] || { bg: "var(--ink-4)", fg: "#fff" };
  return (
    <div style={{ display: "flex", gap: 14, padding: "8px 0" }}>
      <div style={{
        width: 32, height: 32, borderRadius: 999, flexShrink: 0,
        background: palette.bg, color: palette.fg,
        display: "flex", alignItems: "center", justifyContent: "center",
        position: "relative", zIndex: 2,
      }}>
        <ActivityIcon name={e.icon} size={14}/>
      </div>
      <div style={{ flex: 1, paddingTop: 2 }}>
        <div style={{ display: "flex", alignItems: "baseline", justifyContent: "space-between", gap: 8 }}>
          <span style={{ fontSize: 13, fontWeight: 700 }}>{e.title}</span>
          <span style={{ fontSize: 10.5, color: "var(--ink-3)", whiteSpace: "nowrap" }}>{e.date}</span>
        </div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{e.sub}</div>
      </div>
    </div>
  );
}

function CompactRow({ icon, title, date, tone = "neutral", pill, last }) {
  const c = { good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)", primary: "var(--primary)", neutral: "var(--ink-3)" }[tone];
  return (
    <div style={{
      padding: "10px 0", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ width: 24, height: 24, borderRadius: 6, background: `color-mix(in oklch, ${c} 15%, var(--surface))`, color: c,
                    display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}>{icon}</div>
      <span style={{ flex: 1, fontSize: 12.5, fontWeight: 600 }}>{title}</span>
      <span style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{date}</span>
      <Pill tone={tone === "neutral" ? "neutral" : tone} size="sm">{pill}</Pill>
    </div>
  );
}

function CowWeightChart() {
  const d = COW_WEIGHTS;
  const W = 320, H = 130;
  const padL = 28, padR = 6, padT = 8, padB = 22;
  const min = 200, max = 500;
  const xs = (i) => padL + (i / (d.length - 1)) * (W - padL - padR);
  const ys = (v) => padT + ((max - v) / (max - min)) * (H - padT - padB);
  const path = d.map((p, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(p.w)}`).join(" ");
  return (
    <svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`}>
      {[250, 350, 450].map(y => (
        <g key={y}>
          <line x1={padL} y1={ys(y)} x2={W - padR} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x={0} y={ys(y) + 3} fontSize="9" fill="var(--ink-3)" className="tnum">{y}kg</text>
        </g>
      ))}
      <path d={path} fill="none" stroke="var(--voice, var(--primary))" strokeWidth="2"/>
      {d.map((p, i) => (
        <circle key={i} cx={xs(i)} cy={ys(p.w)} r="2.5" fill="var(--surface)" stroke="var(--voice, var(--primary))" strokeWidth="1.6"/>
      ))}
      {d.map((p, i) => i % 2 === 0 && (
        <text key={"l" + i} x={xs(i)} y={H - 6} textAnchor="middle" fontSize="9" fill="var(--ink-3)" fontWeight="600">{p.d}</text>
      ))}
    </svg>
  );
}

function MilkChart() {
  const d = COW_MILK_WEEKS;
  const W = 320, H = 110;
  const padL = 28, padR = 6, padT = 8, padB = 16;
  const max = 14;
  const xs = (i) => padL + (i / (d.length - 1)) * (W - padL - padR);
  const ys = (v) => padT + ((max - v) / max) * (H - padT - padB);
  const path = d.map((v, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(v)}`).join(" ");
  const fill = `${path} L${xs(d.length - 1)},${H - padB} L${xs(0)},${H - padB} Z`;
  return (
    <svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`}>
      {[4, 8, 12].map(y => (
        <g key={y}>
          <line x1={padL} y1={ys(y)} x2={W - padR} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x={0} y={ys(y) + 3} fontSize="9" fill="var(--ink-3)" className="tnum">{y}L</text>
        </g>
      ))}
      <path d={fill} fill="var(--primary)" opacity="0.14"/>
      <path d={path} fill="none" stroke="var(--primary)" strokeWidth="2"/>
      {d.map((v, i) => i % 3 === 0 && (
        <text key={i} x={xs(i)} y={H - 4} textAnchor="middle" fontSize="9" fill="var(--ink-3)" fontWeight="600">W{i + 1}</text>
      ))}
    </svg>
  );
}

// ═══════════════════════════════════════════════════════════
// 8. BREEDING CALENDAR — heat, mating, gestation, calving
// ═══════════════════════════════════════════════════════════
function BreedingCalendarScreen({ onBack }) {
  return (
    <PhoneScroll>
      <TopBar title="Breeding" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>Log heat</Pill>
      }/>

      {/* This week */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={14} style={{
          background: "linear-gradient(150deg, var(--warn-soft) 0%, var(--surface) 100%)",
        }}>
          <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
            <div style={{
              width: 38, height: 38, borderRadius: 10, background: "var(--warn)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcSpark size={18}/></div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 13.5, fontWeight: 700 }}>Ronke (NG-2305) in standing heat</div>
              <div style={{ fontSize: 11, color: "var(--ink-2)" }}>Observed 06:40 today · service window 6-30 hours</div>
            </div>
            <Pill tone="bad" size="sm">Today</Pill>
          </div>
        </Card>
      </div>

      {/* Stages */}
      <div style={{ padding: "16px 18px 0" }}>
        <SectionHead title="Breeding pipeline" sub={`${BREEDING_EVENTS.length} active animals`}/>
        <div style={{ display: "grid", gap: 8 }}>
          {BREEDING_EVENTS.map(b => <BreedingRow key={b.tag} b={b}/>)}
        </div>
      </div>

      {/* Calving forecast */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Next 90 days · expected calvings"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <ForecastRow date="Mon Jun 8"  animal="Gloria · NG-2301"   detail="Late gestation · day 240/280 · move to calving pen this week" tone="good"/>
          <ForecastRow date="Tue Jun 16" animal="Lily · NG-2308 (heifer)" detail="Heifer · first calving · monitor carefully" tone="warn"/>
          <ForecastRow date="Thu Jul 24" animal="Mama Joy · NG-2303"  detail="Mid gestation · day 198/280" tone="good" last/>
        </Card>
      </div>

      {/* AI / mating records */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Recent services" sub="AI + natural"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <ServiceRow date="Today · pending" animal="Ronke · NG-2305" detail="AI · Friesian straw · ₦12,000" status="planned"/>
          <ServiceRow date="May 02"          animal="Halima · NG-2312" detail="AI · Sokoto Gudali · day 38 confirmed" status="done"/>
          <ServiceRow date="Mar 14"          animal="Adele · NG-2302" detail="Natural · Sunday (sire) · day 142 confirmed" status="done" last/>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function BreedingRow({ b }) {
  const tone = b.tone;
  return (
    <Card pad={12}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <Avatar name={b.animal} size={36}/>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 700 }}>{b.animal}</span>
            <span className="tnum" style={{ fontSize: 10.5, color: "var(--ink-3)" }}>· {b.tag}</span>
          </div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{b.note}</div>
        </div>
        <div style={{ textAlign: "right" }}>
          <Pill tone={tone === "neutral" ? "neutral" : tone} size="sm">{b.stage}</Pill>
          {b.total > 0 && (
            <div className="tnum" style={{ fontSize: 10.5, color: "var(--ink-3)", marginTop: 4 }}>
              Day {b.day}/{b.total}
            </div>
          )}
        </div>
      </div>
      {b.total > 0 && (
        <div style={{ marginTop: 8 }}>
          <Progress value={b.day} max={b.total} height={3} tone={tone === "warn" ? "warn" : "primary"}/>
        </div>
      )}
      <div style={{ marginTop: 8, fontSize: 11, color: "var(--ink-2)", display: "flex", alignItems: "center", gap: 4 }}>
        <Dot tone={tone}/>{b.dueOrAction}
      </div>
    </Card>
  );
}

function ForecastRow({ date, animal, detail, tone, last }) {
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ width: 56, textAlign: "center" }}>
        <div className="tnum" style={{ fontSize: 12, fontWeight: 700, lineHeight: 1.1 }}>{date.split(" ")[1]} {date.split(" ")[2]}</div>
        <div style={{ fontSize: 9.5, color: "var(--ink-3)", fontWeight: 600 }}>{date.split(" ")[0]}</div>
      </div>
      <div style={{ width: 30, height: 30, borderRadius: 8, background: tone === "warn" ? "var(--warn-soft)" : "var(--good-soft)",
                    color: tone === "warn" ? "var(--warn)" : "var(--good)",
                    display: "flex", alignItems: "center", justifyContent: "center" }}>
        <IcSpark size={16}/>
      </div>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 12.5, fontWeight: 700 }}>{animal}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{detail}</div>
      </div>
    </div>
  );
}

function ServiceRow({ date, animal, detail, status, last }) {
  return (
    <div style={{
      padding: "10px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <Dot tone={status === "done" ? "good" : "warn"}/>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 12, fontWeight: 600 }}>{animal}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{detail}</div>
      </div>
      <span style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{date}</span>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// 9. FISH POND DETAIL — water quality, density, FCR, harvest
// ═══════════════════════════════════════════════════════════
function FishPondScreen({ onBack }) {
  const e = ENTERPRISES["fish-pond-2"];
  const wq = e.waterQuality;
  return (
    <PhoneScroll>
      <TopBar title="Pond 2 · Catfish" onBack={onBack} right={
        <Pill tone="warn" size="sm" soft>Day 69 of 180</Pill>
      }/>

      {/* Hero */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={16} style={{
          background: "linear-gradient(150deg, var(--info-soft, var(--primary-soft)) 0%, var(--surface) 100%)",
        }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
            <div>
              <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>{e.breed} · earthen pond</div>
              <div style={{ fontFamily: "var(--font-serif)", fontSize: 26, lineHeight: 1.1, letterSpacing: -0.4, marginTop: 4 }}>
                3,000 stocked · 75/m³
              </div>
            </div>
            <div style={{
              width: 56, height: 56, borderRadius: 16,
              background: "var(--info, var(--primary))", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcFish size={28}/></div>
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Avg weight" value={`${e.avgWeightG} g`} sub={`target ${(e.expectedHarvestKg * 1000 / e.head).toFixed(0)} g`}/>
            <Stat label="FCR"        value={e.actualFCR} sub={`target ${e.expectedFCR}`}/>
            <Stat label="Mortality"  value={`${e.actualMortality}%`} sub={`target ${e.expectedMortality}%`}/>
            <Stat label="Harvest"    value={`${e.expectedHarvestKg} kg`} sub="Sep 10"/>
          </div>
        </Card>
      </div>

      {/* Water quality */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Water quality · this morning"
            action={<Pill size="sm" tone="primary"><IcWater size={11}/>Log new</Pill>}/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr 1fr", gap: 8 }}>
            <WqGauge label="DO"   value={wq.do}   unit="mg/L"  min={4} max={8}    ok={wq.do >= 5}/>
            <WqGauge label="pH"   value={wq.ph}   unit=""      min={6} max={9}    ok={wq.ph >= 6.5 && wq.ph <= 8.5}/>
            <WqGauge label="Temp" value={wq.temp} unit="°C"    min={25} max={32}  ok={wq.temp >= 26 && wq.temp <= 30}/>
            <WqGauge label="NH₃"  value={wq.ammonia} unit="ppm" min={0} max={1}   ok={wq.ammonia < 0.25}/>
          </div>
        </Card>
      </div>

      {/* DO chart */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="DO trend · 14 days" sub="Critical at &lt; 5 mg/L · aerator status: ON · 06:00–18:00"/>
          <DoChart/>
        </Card>
      </div>

      {/* Feed today */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Feeding · 65 kg/day · 3 feedings"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <FeedingSlot t="06:30" qty="22 kg" done/>
            <FeedingSlot t="12:00" qty="22 kg" done/>
            <FeedingSlot t="17:00" qty="21 kg" due/>
          </div>
          <div style={{ marginTop: 10, padding: 10, background: "var(--surface-sunk)", borderRadius: 8, fontSize: 11, color: "var(--ink-3)" }}>
            Float pellet · 4 mm · 2 days of stock left · reorder 600 kg from Coppens
          </div>
        </Card>
      </div>

      {/* Sampling */}
      <div style={{ padding: "14px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Last sampling · May 12" sub="20 fish · range 380–600 g"/>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <Stat label="Avg weight" value="480 g" sub="+12% in 14d"/>
            <Stat label="K factor"   value="0.92"  sub="growth shape"/>
            <Stat label="Next sample" value="Sun May 26"/>
          </div>
        </Card>
      </div>

      <div style={{ padding: "20px 18px 0", display: "grid", gap: 8 }}>
        <Btn full size="lg" icon={<IcWater size={18}/>}>Log water quality</Btn>
        <Btn full size="md" tone="ghost" icon={<IcScale size={16}/>}>Sample weighing</Btn>
      </div>
    </PhoneScroll>
  );
}

function WqGauge({ label, value, unit, ok }) {
  const c = ok ? "var(--good)" : "var(--warn)";
  return (
    <div style={{
      padding: "10px 8px", background: ok ? "var(--good-soft)" : "var(--warn-soft)",
      borderRadius: 10, border: `0.5px solid color-mix(in oklch, ${c} 25%, var(--border))`,
    }}>
      <div style={{ fontSize: 9.5, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase" }}>{label}</div>
      <div className="tnum" style={{ fontSize: 16, fontWeight: 700, color: c, marginTop: 2 }}>
        {value}<span style={{ fontSize: 9, color: "var(--ink-3)", fontWeight: 500, marginLeft: 2 }}>{unit}</span>
      </div>
      <div style={{ fontSize: 9, color: c, fontWeight: 600, marginTop: 1 }}>{ok ? "OK" : "Watch"}</div>
    </div>
  );
}

function FeedingSlot({ t, qty, done, due }) {
  return (
    <div style={{
      padding: "10px 8px", borderRadius: 10,
      background: done ? "var(--good-soft)" : due ? "var(--warn-soft)" : "var(--surface)",
      border: `0.5px solid ${done ? "color-mix(in oklch, var(--good) 25%, transparent)" : due ? "color-mix(in oklch, var(--warn) 25%, transparent)" : "var(--border)"}`,
    }}>
      <div className="tnum" style={{ fontSize: 11, fontWeight: 700 }}>{t}</div>
      <div className="tnum" style={{ fontSize: 14, fontWeight: 700, marginTop: 2 }}>{qty}</div>
      <div style={{ marginTop: 4 }}>
        {done && <Pill tone="good" size="sm"><IcCheck size={9}/>Fed</Pill>}
        {due && <Pill tone="warn" size="sm">Due</Pill>}
        {!done && !due && <Pill tone="neutral" size="sm" soft>Planned</Pill>}
      </div>
    </div>
  );
}

function DoChart() {
  const d = POND_WQ;
  const W = 320, H = 110;
  const padL = 26, padR = 6, padT = 8, padB = 18;
  const min = 4, max = 7;
  const xs = (i) => padL + (i / (d.length - 1)) * (W - padL - padR);
  const ys = (v) => padT + ((max - v) / (max - min)) * (H - padT - padB);
  const path = d.map((p, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(p.do)}`).join(" ");
  return (
    <svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`}>
      {[4, 5, 6, 7].map(y => (
        <g key={y}>
          <line x1={padL} y1={ys(y)} x2={W - padR} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x={0} y={ys(y) + 3} fontSize="9" fill="var(--ink-3)" className="tnum">{y}</text>
        </g>
      ))}
      {/* critical line at 5 */}
      <line x1={padL} y1={ys(5)} x2={W - padR} y2={ys(5)} stroke="var(--bad)" strokeWidth="1" strokeDasharray="3 3" opacity="0.6"/>
      <text x={W - padR - 30} y={ys(5) - 3} fontSize="8" fill="var(--bad)" fontWeight="700">CRITICAL</text>
      <path d={path} fill="none" stroke="var(--info, var(--primary))" strokeWidth="2"/>
      {d.map((p, i) => (
        <circle key={i} cx={xs(i)} cy={ys(p.do)} r="2" fill="var(--info, var(--primary))"/>
      ))}
      {d.map((p, i) => i % 3 === 0 && (
        <text key={"l" + i} x={xs(i)} y={H - 4} textAnchor="middle" fontSize="8.5" fill="var(--ink-3)" fontWeight="600">{p.d.split(" ")[1]}</text>
      ))}
    </svg>
  );
}

// ═══════════════════════════════════════════════════════════
// 10. HEALTH & MEDICATION LOG
// ═══════════════════════════════════════════════════════════
function HealthLogScreen({ onBack }) {
  return (
    <PhoneScroll>
      <TopBar title="Health & medication" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft><IcPlus size={11}/>Log</Pill>
      }/>

      {/* KPIs */}
      <div style={{ padding: "0 18px" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
          <KpiBox label="Open cases" value="1" tone="warn" sub="mastitis"/>
          <KpiBox label="Withdrawals" value="2" sub="ends this week"/>
          <KpiBox label="Vet spend YTD" value="₦142k"/>
        </div>
      </div>

      {/* Filter chips */}
      <div style={{ padding: "12px 18px 0", display: "flex", gap: 6, overflowX: "auto" }}>
        {["All · 5", "Open · 1", "Cattle", "Poultry", "Fish", "Pigs"].map((c, i) => (
          <Pill key={c} tone={i === 0 ? "primary" : "neutral"} soft={i !== 0}>{c}</Pill>
        ))}
      </div>

      {/* Incident list */}
      <div style={{ padding: "12px 18px 0" }}>
        <div style={{ display: "grid", gap: 8 }}>
          {HEALTH_INCIDENTS.map(h => <HealthRow key={h.id} h={h}/>)}
        </div>
      </div>

      {/* Withdrawal periods */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Active withdrawal periods" sub="Do not sell milk / meat / eggs"/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <WithdrawalRow product="Milk · Patience" until="May 24" daysLeft={5} tone="bad"/>
          <WithdrawalRow product="Meat · Pond 2 catfish" until="May 24" daysLeft={5} tone="warn" last/>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function HealthRow({ h }) {
  const palette = {
    bad: { bg: "var(--bad-soft)", fg: "var(--bad)" },
    warn: { bg: "var(--warn-soft)", fg: "var(--warn)" },
    good: { bg: "var(--good-soft)", fg: "var(--good)" },
    neutral: { bg: "var(--surface-sunk)", fg: "var(--ink-2)" },
  }[h.tone];
  return (
    <Card pad={12}>
      <div style={{ display: "flex", gap: 10 }}>
        <div style={{
          width: 36, height: 36, borderRadius: 10, flexShrink: 0,
          background: palette.bg, color: palette.fg,
          display: "flex", alignItems: "center", justifyContent: "center",
        }}><IcVet size={18}/></div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", justifyContent: "space-between", gap: 6 }}>
            <span style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.15 }}>{h.issue}</span>
            <Pill tone={h.status === "ongoing" ? "bad" : h.status === "resolved" ? "good" : "warn"} size="sm" soft>
              {h.status}
            </Pill>
          </div>
          <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{h.animal}</div>
          <div style={{ fontSize: 11, color: "var(--ink-2)", marginTop: 4 }}>
            <b>Treatment:</b> {h.treatment}
          </div>
          {h.withdrawalEnd !== "—" && (
            <div style={{ fontSize: 10.5, color: "var(--warn)", marginTop: 2 }}>
              ⚠ Withdrawal ends {h.withdrawalEnd}
            </div>
          )}
          <div style={{ marginTop: 6, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <span style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{h.at}</span>
            {h.cost > 0 && <span className="tnum" style={{ fontSize: 11, fontWeight: 600 }}>{NGN(h.cost)}</span>}
          </div>
        </div>
      </div>
    </Card>
  );
}

function WithdrawalRow({ product, until, daysLeft, tone, last }) {
  const c = tone === "bad" ? "var(--bad)" : "var(--warn)";
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 30, height: 30, borderRadius: 8, background: `color-mix(in oklch, ${c} 15%, var(--surface))`, color: c,
        display: "flex", alignItems: "center", justifyContent: "center",
      }}><IcWarn size={16}/></div>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 12.5, fontWeight: 700 }}>{product}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Until {until}</div>
      </div>
      <Pill tone={tone} size="sm"><span className="tnum">{daysLeft}d left</span></Pill>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// 11. FEED PLAN — daily needs vs stock, reorder
// ═══════════════════════════════════════════════════════════
function FeedPlanScreen({ onBack }) {
  return (
    <PhoneScroll>
      <TopBar title="Feed plan" onBack={onBack} right={
        <Pill tone="primary" size="sm" soft><IcCart size={11}/>Reorder</Pill>
      }/>

      {/* Hero */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={14} style={{ background: "var(--bad-soft)", border: "0.5px solid color-mix(in oklch, var(--bad) 25%, var(--border))" }}>
          <div style={{ display: "flex", gap: 10 }}>
            <div style={{
              width: 36, height: 36, borderRadius: 10, background: "var(--bad)", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
            }}><IcWarn size={18}/></div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 13.5, fontWeight: 700 }}>2 feeds running out this week</div>
              <div style={{ fontSize: 11, color: "var(--ink-2)" }}>Cattle (2 days) · Catfish (2 days) · order now to avoid gap</div>
            </div>
          </div>
        </Card>
      </div>

      {/* Per-enterprise feed plan */}
      <div style={{ padding: "16px 18px 0" }}>
        <SectionHead title="Daily feed need vs stock"/>
        <div style={{ display: "grid", gap: 8 }}>
          {FEED_PLAN.map((f, i) => <FeedPlanRow key={i} f={f}/>)}
        </div>
      </div>

      {/* Reorder cart */}
      <div style={{ padding: "20px 18px 0" }}>
        <Card pad={14}>
          <SectionHead title="Reorder cart" sub="3 items · ₦612k · multi-supplier"/>
          <ReorderItem name="Cottonseed cake + maize bran" qty="800 kg" cost={184000} supplier="Local agro-dealer · Iseyin" days="2d gap risk"/>
          <ReorderItem name="Floating pellet 4 mm"          qty="600 kg" cost={228000} supplier="Coppens · Lagos"          days="2d gap risk"/>
          <ReorderItem name="Finisher (broiler)"            qty="1500 kg" cost={200000} supplier="Vital Feeds · Iseyin"     days="5d gap risk" last/>
          <div style={{ marginTop: 12, display: "flex", justifyContent: "space-between", alignItems: "center", padding: "10px 12px", background: "var(--surface-sunk)", borderRadius: 10 }}>
            <span style={{ fontSize: 12, fontWeight: 600 }}>Total</span>
            <span className="tnum" style={{ fontSize: 16, fontWeight: 700 }}>₦612,000</span>
          </div>
          <div style={{ marginTop: 10 }}>
            <Btn full size="lg" icon={<IcCart size={16}/>}>Send orders</Btn>
          </div>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function FeedPlanRow({ f }) {
  const low = f.daysLeft < 5;
  const verylow = f.daysLeft < 3;
  const c = verylow ? "var(--bad)" : low ? "var(--warn)" : "var(--good)";
  return (
    <Card pad={12}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 8 }}>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 12.5, fontWeight: 700 }}>{f.enterprise}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{f.type} · {f.supplier}</div>
        </div>
        <div style={{ textAlign: "right" }}>
          <div className="tnum" style={{ fontSize: 14, fontWeight: 700, color: c }}>{f.daysLeft}d</div>
          <div style={{ fontSize: 10, color: "var(--ink-3)" }}>of stock</div>
        </div>
      </div>
      <div style={{ marginTop: 8, display: "flex", gap: 6, alignItems: "center" }}>
        <div style={{ flex: 1, height: 6, background: "var(--surface-sunk)", borderRadius: 999, overflow: "hidden" }}>
          <div style={{ width: `${Math.min(100, f.daysLeft * 5)}%`, height: "100%", background: c }}/>
        </div>
        <span className="tnum" style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{f.stockKg} kg · {f.dailyKg}/day</span>
      </div>
      {f.reorder > 0 && (
        <div style={{ marginTop: 8, display: "flex", alignItems: "center", justifyContent: "space-between" }}>
          <span style={{ fontSize: 11, color: "var(--ink-3)" }}>Suggested reorder</span>
          <Pill tone={verylow ? "bad" : "warn"} size="sm">+ {f.reorder} kg</Pill>
        </div>
      )}
    </Card>
  );
}

function ReorderItem({ name, qty, cost, supplier, days, last }) {
  return (
    <div style={{
      padding: "10px 0", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ width: 28, height: 28, borderRadius: 8, background: "var(--primary-soft)", color: "var(--primary)",
                    display: "flex", alignItems: "center", justifyContent: "center" }}>
        <IcBag size={14}/>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12.5, fontWeight: 600 }}>{name}</div>
        <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{supplier} · <span style={{ color: "var(--warn)" }}>{days}</span></div>
      </div>
      <div style={{ textAlign: "right" }}>
        <div className="tnum" style={{ fontSize: 12, fontWeight: 700 }}>{qty}</div>
        <div className="tnum" style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{NGN(cost)}</div>
      </div>
    </div>
  );
}

Object.assign(window, {
  CattleHerdScreen, AnimalCard, AnimalProfileScreen, TimelineEvent, CompactRow,
  CowWeightChart, MilkChart,
  BreedingCalendarScreen, BreedingRow, ForecastRow, ServiceRow,
  FishPondScreen, WqGauge, FeedingSlot, DoChart,
  HealthLogScreen, HealthRow, WithdrawalRow,
  FeedPlanScreen, FeedPlanRow, ReorderItem,
});
