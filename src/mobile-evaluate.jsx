// mobile-evaluate.jsx — Evaluate phase. Plain-language summary + detailed view.
// PRD §5.4 — "This is the killer feature."

function EvaluateScreen({ enterprise = "crop", lang = "en" }) {
  const e = enterprise === "crop" ? ENTERPRISES["crop-maize-blockA"] : ENTERPRISES["poultry-pen3"];
  const isCrop = enterprise === "crop";

  return (
    <PhoneScroll>
      <TopBar title="How did it go?" right={
        <button style={{ width: 32, height: 32, borderRadius: 999, background: "var(--surface)", border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <IcShare size={16}/>
        </button>
      }/>

      {/* Hero — story summary in serif */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={20} style={{
          background: "linear-gradient(160deg, var(--surface) 0%, var(--good-soft) 100%)",
          border: "0.5px solid color-mix(in oklch, var(--good) 25%, var(--border))",
        }}>
          <Pill tone="good" size="sm">Season complete · {isCrop ? "Block A · Maize" : "Pen 3 · Batch 17"}</Pill>
          <div style={{
            marginTop: 14, fontFamily: "var(--font-serif)", fontSize: 24,
            lineHeight: 1.25, letterSpacing: -0.3, color: "var(--ink)",
          }}>
            You planned to make <span className="tnum">{NGN(e.expectedProfit)}</span>. <br/>
            You actually made <b className="tnum">{NGN(e.actualProfit)}</b>.<br/>
            <span style={{ color: "var(--warn)", fontStyle: "italic" }}>
              {NGN(e.expectedProfit - e.actualProfit)} under target.
            </span>
          </div>
        </Card>
      </div>

      {/* Plan vs actual — 4 plain-language rows */}
      <div style={{ padding: "16px 18px 0" }}>
        <SectionHead title="The whole story"
          sub={`${isCrop ? "108-day season" : "8-week batch"} · ${e.activitiesDone} of ${e.activitiesPlanned} activities completed`}/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <PlanActualRow
            label={gt(lang, "moneyToSpend")}
            planned={e.budget} actual={e.spent}
            invert
            icon={<IcMoney size={18}/>}
          />
          {isCrop ? (
            <PlanActualRow
              label="Harvest"
              planned={e.expectedYieldT} actual={e.actualYieldT}
              unit="t" decimals={1}
              icon={<IcTractor size={18}/>}
            />
          ) : (
            <PlanActualRow
              label="Bird weight at sale"
              planned={e.expectedWeightKg} actual={e.actualWeightKg}
              unit="kg/bird" decimals={2}
              icon={<IcScale size={18}/>}
            />
          )}
          <PlanActualRow
            label={gt(lang, "moneyExpected")}
            planned={e.expectedRevenue} actual={e.actualRevenue}
            icon={<IcCoins size={18}/>}
          />
          <PlanActualRow
            label="Profit"
            planned={e.expectedProfit} actual={e.actualProfit}
            highlight last
            icon={<IcTrendUp size={18}/>}
          />
        </Card>
      </div>

      {/* Why it went off — flagged variances */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Why it went off track"/>
        <div style={{ display: "grid", gap: 8 }}>
          {isCrop ? (
            <>
              <VarianceCard tone="bad" icon={<IcRain size={20}/>}
                title="Dry spell in week 6 cut yield"
                detail="3 weeks no rain · top-dress fertilizer underused · final yield 12% below target"
                amount={-280_000}/>
              <VarianceCard tone="warn" icon={<IcLeaf size={20}/>}
                title="Fall armyworm pressure"
                detail="Extra spray round added · ₦18,500 not budgeted · scouted 4 times instead of 3"
                amount={-18_500}/>
              <VarianceCard tone="good" icon={<IcCart size={20}/>}
                title="Sold above expected price"
                detail="Iseyin market hit ₦510/kg in week 14 · sold 60% of crop there"
                amount={+105_000}/>
            </>
          ) : (
            <>
              <VarianceCard tone="warn" icon={<IcThermo size={20}/>}
                title="Heat stress at day 28"
                detail="3 days >34°C · mortality jumped to 5.2% · added electrolytes (₦4,500)"
                amount={-65_000}/>
              <VarianceCard tone="warn" icon={<IcChicken size={20}/>}
                title="FCR worse than target"
                detail="Actual 1.72 vs target 1.65 · feed usage up 4.2% · check feeder spillage"
                amount={-58_000}/>
              <VarianceCard tone="good" icon={<IcSyringe size={20}/>}
                title="No disease outbreaks"
                detail="All 4 vaccinations on schedule · zero medication beyond plan"
                amount={+22_000}/>
            </>
          )}
        </div>
      </div>

      {/* Activity timeline summary */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Activity timeline" sub={`${e.activitiesDone} done · ${e.activitiesDelayed} late · ${e.activitiesPlanned - e.activitiesDone} skipped`}/>
        <Card pad={14}>
          <ActivityTimelineBar planned={e.activitiesPlanned} done={e.activitiesDone} late={e.activitiesDelayed}/>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 8 }}>
            <TimelineLegend tone="good"    label="Done on time" value={e.activitiesDone - e.activitiesDelayed}/>
            <TimelineLegend tone="warn"    label="Done late"    value={e.activitiesDelayed}/>
            <TimelineLegend tone="neutral" label="Skipped"      value={e.activitiesPlanned - e.activitiesDone}/>
          </div>
        </Card>
      </div>

      {/* Export */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Share this report"/>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
          <PictureTile icon={<IcPdf size={22}/>} label="PDF" sub="For bank/MFI" tone="primary"/>
          <PictureTile icon={<IcWhatsApp size={22}/>} label="WhatsApp" sub="Send to anyone" tone="good"/>
          <PictureTile icon={<IcDownload size={22}/>} label="CSV" sub="Spreadsheet" tone="neutral"/>
        </div>
      </div>

      {/* AI co-pilot */}
      <div style={{ padding: "20px 18px 0" }}>
        <Card pad={14} style={{ background: "var(--surface)", border: "0.5px solid var(--border)" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div style={{
              width: 36, height: 36, borderRadius: 12,
              background: "linear-gradient(135deg, var(--voice, var(--primary)) 0%, var(--primary) 100%)",
              color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcSpark size={20}/></div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 13, fontWeight: 700 }}>Ask Gitako</div>
              <div style={{ fontSize: 11, color: "var(--ink-3)" }}>"Why is my FCR worse than last batch?"</div>
            </div>
            <IcChev dir="right" size={14}/>
          </div>
        </Card>
      </div>
    </PhoneScroll>
  );
}

function PlanActualRow({ label, planned, actual, unit, decimals = 0, invert = false, highlight = false, last, icon }) {
  const diff = actual - planned;
  // "invert" means MORE is bad (e.g. money spent)
  const tone = diff === 0 ? "neutral" :
               (invert ? diff > 0 : diff < 0) ? "bad" :
               (invert ? diff < 0 : diff > 0) ? "good" : "neutral";
  const fmt = (n) => unit
    ? `${n.toFixed(decimals)} ${unit}`
    : NGN(n);
  return (
    <div style={{
      padding: "14px 16px",
      background: highlight ? "var(--good-soft)" : "transparent",
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
      display: "flex", alignItems: "center", gap: 12,
    }}>
      <div style={{
        width: 36, height: 36, borderRadius: 10,
        background: tone === "bad" ? "var(--bad-soft)" : tone === "good" ? "var(--good-soft)" : "var(--surface-sunk)",
        color: tone === "bad" ? "var(--bad)" : tone === "good" ? "var(--good)" : "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 12, fontWeight: 600, color: "var(--ink-3)" }}>{label}</div>
        <div style={{ display: "flex", alignItems: "baseline", gap: 8, marginTop: 2 }}>
          <span className="tnum" style={{ fontSize: 17, fontWeight: 700, letterSpacing: -0.3 }}>{fmt(actual)}</span>
          <span className="tnum" style={{ fontSize: 11, color: "var(--ink-3)" }}>
            plan {fmt(planned)}
          </span>
        </div>
      </div>
      <Pill tone={tone === "neutral" ? "neutral" : tone} size="sm">
        {tone === "bad" ? <IcArrowDown size={9}/> : tone === "good" ? <IcArrowUp size={9}/> : null}
        <span className="tnum">
          {unit ? `${diff > 0 ? "+" : ""}${diff.toFixed(decimals)}${unit}` : `${diff > 0 ? "+" : "−"}${NGN(diff)}`}
        </span>
      </Pill>
    </div>
  );
}

function VarianceCard({ tone, icon, title, detail, amount }) {
  return (
    <Card pad={14}>
      <div style={{ display: "flex", gap: 12 }}>
        <div style={{
          width: 40, height: 40, borderRadius: 10, flexShrink: 0,
          background: tone === "bad" ? "var(--bad-soft)" : tone === "warn" ? "var(--warn-soft)" : "var(--good-soft)",
          color: tone === "bad" ? "var(--bad)" : tone === "warn" ? "var(--warn)" : "var(--good)",
          display: "flex", alignItems: "center", justifyContent: "center",
        }}>{icon}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: "flex", justifyContent: "space-between", gap: 8 }}>
            <div style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.15 }}>{title}</div>
            <span className="tnum" style={{
              fontSize: 12, fontWeight: 700,
              color: amount > 0 ? "var(--good)" : "var(--bad)",
              whiteSpace: "nowrap",
            }}>{amount > 0 ? "+" : "−"}{NGN(amount)}</span>
          </div>
          <div style={{ fontSize: 11.5, color: "var(--ink-3)", marginTop: 4, lineHeight: 1.4 }}>{detail}</div>
        </div>
      </div>
    </Card>
  );
}

function ActivityTimelineBar({ planned, done, late }) {
  const onTime = done - late;
  const skipped = planned - done;
  return (
    <div style={{ display: "flex", height: 10, borderRadius: 999, overflow: "hidden", background: "var(--surface-sunk)" }}>
      <div style={{ width: `${(onTime / planned) * 100}%`, background: "var(--good)" }}/>
      <div style={{ width: `${(late / planned) * 100}%`,  background: "var(--warn)" }}/>
      <div style={{ width: `${(skipped / planned) * 100}%`, background: "var(--ink-4)", opacity: 0.5 }}/>
    </div>
  );
}

function TimelineLegend({ tone, label, value }) {
  return (
    <div>
      <div style={{ display: "flex", alignItems: "center", gap: 5 }}>
        <Dot tone={tone === "neutral" ? "neutral" : tone} size={7}/>
        <span style={{ fontSize: 10.5, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>{label}</span>
      </div>
      <div className="tnum" style={{ fontSize: 16, fontWeight: 700, marginTop: 2 }}>{value}</div>
    </div>
  );
}

Object.assign(window, { EvaluateScreen, PlanActualRow, VarianceCard });
