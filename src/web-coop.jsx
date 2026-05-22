// web-coop.jsx — Cooperative / out-grower / NGO portal (PRD §6 M6).
// Multi-farm roster, scorecards, supervisor approval, aggregate reports.

const { useState: useStateCoop } = React;

function CoopDashboard() {
  return (
    <WebShell persona="coop" sub="Kwoi Maize Cooperative · 2026 Wet Season · 52 farmers"
              title="Roster · scorecards · approvals">
      {/* KPI strip */}
      <div style={{ display: "grid", gridTemplateColumns: "repeat(5, 1fr)", gap: 12, marginBottom: 18 }}>
        <KpiCard label="Active farmers"  value="52" delta="+4 this week" tone="good"/>
        <KpiCard label="Area planted"    value="86.4 ha" sub="vs 80 ha plan"
                 progress={<Progress value={86.4} max={92} height={4} tone="good"/>}/>
        <KpiCard label="Records this week" value="412" delta="↑ 18% vs last" tone="good"
                 spark={<Sparkline values={[320, 360, 380, 350, 412]} w={100} h={26} tone="good"/>}/>
        <KpiCard label="Awaiting approval" value="14" sub="3 flagged" tone="warn"/>
        <KpiCard label="Avg. completion"   value="79%" sub="protocol adherence"
                 progress={<Progress value={79} height={4} tone="primary"/>}/>
      </div>

      {/* Two columns */}
      <div style={{ display: "grid", gridTemplateColumns: "1.7fr 1fr", gap: 16 }}>
        <div style={{ display: "grid", gap: 14 }}>
          {/* Roster table */}
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "14px 18px", display: "flex", alignItems: "center", justifyContent: "space-between", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Farmer roster</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Sorted by performance score</div>
              </div>
              <div style={{ display: "flex", gap: 6 }}>
                <div style={{ padding: "6px 10px", background: "var(--surface)", borderRadius: 8, border: "0.5px solid var(--border)", fontSize: 11, color: "var(--ink-3)", display: "flex", alignItems: "center", gap: 6 }}>
                  <IcSearch size={12}/> Search 52
                </div>
                <Pill size="sm" tone="neutral" soft><IcFilter size={11}/>3 villages</Pill>
                <Pill size="sm" tone="primary"><IcPlus size={11}/>Onboard</Pill>
              </div>
            </div>
            <div style={{
              display: "grid", gridTemplateColumns: "2fr 1fr 0.9fr 1.4fr 1.4fr 0.5fr",
              padding: "10px 18px", fontSize: 10, fontWeight: 600, letterSpacing: 0.05, textTransform: "uppercase",
              color: "var(--ink-3)", borderBottom: "0.5px solid var(--hairline)",
            }}>
              <div>Farmer</div>
              <div>Village</div>
              <div>Size</div>
              <div>Activity completion</div>
              <div>Budget variance</div>
              <div/>
            </div>
            {COOP_ROSTER.map(f => <RosterRow key={f.id} f={f}/>)}
            <button style={{
              width: "100%", padding: 12, background: "transparent",
              border: 0, borderTop: "0.5px solid var(--hairline)",
              color: "var(--primary)", fontSize: 12, fontWeight: 600,
            }}>Show 44 more farmers</button>
          </Card>

          {/* Aggregate season chart */}
          <Card pad={18}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: 10 }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Aggregate season progress</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Cumulative across 52 farmers · 86.4 ha</div>
              </div>
              <div style={{ display: "flex", gap: 6 }}>
                <Pill size="sm" tone="neutral" soft>Activities</Pill>
                <Pill size="sm" tone="primary" soft>Spend</Pill>
                <Pill size="sm" tone="neutral" soft>Expected yield</Pill>
              </div>
            </div>
            <AggregateChart/>
            <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 12 }}>
              <Stat label="Total spent"    value="₦8.42m" sub="vs ₦9.6m plan"/>
              <Stat label="Avg / farmer"  value="₦162k"  sub="₦94/m² avg"/>
              <Stat label="Expected yield" value="262 t" sub="3.0 t/ha avg"/>
              <Stat label="Records logged" value="3,412" sub="65 / farmer"/>
            </div>
          </Card>
        </div>

        <div style={{ display: "grid", gap: 14 }}>
          {/* Approval queue */}
          <Card pad={0} style={{ overflow: "hidden" }}>
            <div style={{ padding: "14px 18px", display: "flex", justifyContent: "space-between", alignItems: "center", borderBottom: "0.5px solid var(--hairline)" }}>
              <div>
                <div style={{ fontSize: 14, fontWeight: 700 }}>Approval queue</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Field officer submissions</div>
              </div>
              <Pill tone="bad" size="sm">14</Pill>
            </div>
            {APPROVAL_QUEUE.map((a, i) => <ApprovalRow key={a.id} a={a} last={i === APPROVAL_QUEUE.length - 1}/>)}
          </Card>

          {/* Protocol distribution */}
          <Card pad={14}>
            <SectionHead title="Protocol push" sub="Standardized cropping calendar"/>
            <div style={{ display: "grid", gap: 8 }}>
              <ProtocolRow label="SAMMAZ 15 · 1ha bundle" pushed={52} done={47}/>
              <ProtocolRow label="Soya protocol · 2026"  pushed={18} done={14}/>
              <ProtocolRow label="Maize aphid response"  pushed={52} done={31} urgent/>
            </div>
          </Card>

          {/* Outliers */}
          <Card pad={14}>
            <SectionHead title="Needs attention"/>
            <OutlierRow farmer="Ruth Daniel" reason="No records for 9 days" tone="bad"/>
            <OutlierRow farmer="Grace Okeke" reason="24% over budget · fertilizer" tone="warn"/>
            <OutlierRow farmer="Esther John" reason="2 records flagged · no photo" tone="warn" last/>
          </Card>
        </div>
      </div>

      {/* Aggregate funder export strip */}
      <Card pad={16} style={{ marginTop: 16, background: "linear-gradient(135deg, var(--surface) 0%, var(--primary-soft) 100%)" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
          <div style={{
            width: 48, height: 48, borderRadius: 12,
            background: "var(--primary)", color: "var(--primary-ink)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcShare size={24}/></div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 15, fontWeight: 700, letterSpacing: -0.2 }}>Aggregate report for funders</div>
            <div style={{ fontSize: 12, color: "var(--ink-3)" }}>
              52 farms · 86.4 ha total · 262 t expected yield · traceability summary · all signed with farmer consent
            </div>
          </div>
          <Btn icon={<IcPdf size={16}/>}>Generate PDF</Btn>
          <Btn tone="ghost" icon={<IcDownload size={16}/>}>CSV</Btn>
        </div>
      </Card>
    </WebShell>
  );
}

function RosterRow({ f }) {
  const tone = f.status === "good" ? "good" : f.status === "warn" ? "warn" : "bad";
  return (
    <div style={{
      display: "grid", gridTemplateColumns: "2fr 1fr 0.9fr 1.4fr 1.4fr 0.5fr",
      padding: "12px 18px", alignItems: "center", gap: 8,
      borderBottom: "0.5px solid var(--hairline)",
    }}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <Avatar name={f.name} size={32}/>
        <div>
          <div style={{ fontSize: 13, fontWeight: 700 }}>{f.name}</div>
          <div style={{ fontSize: 10.5, color: "var(--ink-3)" }}>{f.crop} · since 2024</div>
        </div>
      </div>
      <div style={{ fontSize: 12 }}>{f.village}</div>
      <div className="tnum" style={{ fontSize: 12, fontWeight: 600 }}>{f.sizeHa} ha</div>
      <div>
        <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 4 }}>
          <span className="tnum" style={{ fontSize: 11.5, fontWeight: 700, color: tone === "good" ? "var(--good)" : tone === "warn" ? "var(--warn)" : "var(--bad)" }}>{f.completion}%</span>
          <span style={{ fontSize: 10, color: "var(--ink-3)" }}>{f.completion >= 85 ? "Excellent" : f.completion >= 70 ? "Good" : "Behind"}</span>
        </div>
        <Progress value={f.completion} height={3} tone={tone}/>
      </div>
      <div>
        <span className="tnum" style={{
          fontSize: 12.5, fontWeight: 700,
          color: f.budgetVariance > 20 ? "var(--bad)" : f.budgetVariance > 10 ? "var(--warn)" : f.budgetVariance < -5 ? "var(--good)" : "var(--ink)",
        }}>
          {f.budgetVariance > 0 ? "+" : ""}{f.budgetVariance}%
        </span>
        <div style={{ fontSize: 10, color: "var(--ink-3)" }}>{f.budgetVariance > 0 ? "over" : "under"} budget</div>
      </div>
      <button style={{ background: "transparent", border: 0, color: "var(--ink-3)", display: "flex", justifyContent: "flex-end" }}>
        <IcChev dir="right" size={14}/>
      </button>
    </div>
  );
}

function ProtocolRow({ label, pushed, done, urgent }) {
  const pct = (done / pushed) * 100;
  return (
    <div>
      <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 4 }}>
        <div style={{ display: "flex", gap: 6, alignItems: "center" }}>
          <span style={{ fontSize: 12, fontWeight: 600 }}>{label}</span>
          {urgent && <Pill tone="bad" size="sm" soft>Urgent</Pill>}
        </div>
        <span className="tnum" style={{ fontSize: 11, color: "var(--ink-3)" }}>{done}/{pushed}</span>
      </div>
      <Progress value={done} max={pushed} height={4} tone={urgent ? "warn" : "primary"}/>
    </div>
  );
}

function OutlierRow({ farmer, reason, tone, last }) {
  return (
    <div style={{ display: "flex", gap: 10, alignItems: "center", padding: "10px 0", borderBottom: last ? 0 : "0.5px solid var(--hairline)" }}>
      <Avatar name={farmer} size={28}/>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 12.5, fontWeight: 600 }}>{farmer}</div>
        <div style={{ fontSize: 11, color: tone === "bad" ? "var(--bad)" : "var(--warn)" }}>{reason}</div>
      </div>
      <Pill tone={tone} size="sm">Visit</Pill>
    </div>
  );
}

// ─────────── Aggregate chart ───────────
function AggregateChart() {
  // Simple cumulative spend area chart across the season
  const data = [
    { w: 1, plan: 0.5, actual: 0.4 },
    { w: 2, plan: 1.4, actual: 1.1 },
    { w: 3, plan: 2.8, actual: 2.3 },
    { w: 4, plan: 4.2, actual: 3.9 },
    { w: 5, plan: 5.4, actual: 5.0 },
    { w: 6, plan: 6.6, actual: 6.4 },
    { w: 7, plan: 8.0, actual: 7.7 },
    { w: 8, plan: 9.0, actual: 8.42 },
    { w: 9, plan: 9.4, actual: null },
    { w: 10, plan: 9.6, actual: null },
  ];
  const max = 10;
  const H = 160, W = 720;
  const xs = (i) => 30 + (i * (W - 50)) / (data.length - 1);
  const ys = (v) => H - 10 - ((v / max) * (H - 20));

  const planPath = data.map((d, i) => `${i === 0 ? "M" : "L"}${xs(i)},${ys(d.plan)}`).join(" ");
  const actualData = data.filter(d => d.actual != null);
  const actualPath = actualData.map((d, i) => `${i === 0 ? "M" : "L"}${xs(data.indexOf(d))},${ys(d.actual)}`).join(" ");
  const lastActualX = xs(data.indexOf(actualData[actualData.length - 1]));
  const lastActualY = ys(actualData[actualData.length - 1].actual);

  const fill = `${actualPath} L${lastActualX},${H - 10} L${xs(0)},${H - 10} Z`;

  return (
    <svg width="100%" height={H + 20} viewBox={`0 0 ${W} ${H + 20}`}>
      {/* gridlines */}
      {[0, 2, 4, 6, 8, 10].map(y => (
        <g key={y}>
          <line x1="30" y1={ys(y)} x2={W - 10} y2={ys(y)} stroke="var(--hairline)" strokeWidth="0.5"/>
          <text x="0" y={ys(y) + 3} fontSize="9" fill="var(--ink-3)">{y}m</text>
        </g>
      ))}
      {/* fill */}
      <path d={fill} fill="var(--primary)" opacity="0.12"/>
      {/* plan dashed */}
      <path d={planPath} fill="none" stroke="var(--ink-3)" strokeWidth="1.5" strokeDasharray="4 4"/>
      {/* actual solid */}
      <path d={actualPath} fill="none" stroke="var(--primary)" strokeWidth="2"/>
      {/* last actual dot */}
      <circle cx={lastActualX} cy={lastActualY} r="5" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2"/>
      {/* annotation */}
      <g transform={`translate(${lastActualX + 8}, ${lastActualY - 14})`}>
        <rect x="0" y="0" width="76" height="22" rx="4" fill="var(--ink)"/>
        <text x="38" y="14" textAnchor="middle" fontSize="10" fill="#fff" fontWeight="700">₦8.42m · w8</text>
      </g>
      {/* x labels */}
      {data.map((d, i) => i % 2 === 0 && (
        <text key={i} x={xs(i)} y={H + 12} textAnchor="middle" fontSize="9" fill="var(--ink-3)" fontWeight="600">Week {d.w}</text>
      ))}
      {/* legend */}
      <g transform={`translate(${W - 200}, 4)`}>
        <line x1="0" y1="6" x2="14" y2="6" stroke="var(--ink-3)" strokeWidth="1.5" strokeDasharray="3 3"/>
        <text x="20" y="10" fontSize="10" fill="var(--ink-2)">Plan (cumulative)</text>
        <line x1="100" y1="6" x2="114" y2="6" stroke="var(--primary)" strokeWidth="2"/>
        <text x="120" y="10" fontSize="10" fill="var(--ink-2)">Actual</text>
      </g>
    </svg>
  );
}

// ─────────── Per-farmer scorecard (drill-in) ───────────
function FarmerScorecard({ farmer }) {
  const f = farmer || COOP_ROSTER[1];
  return (
    <WebShell persona="coop" sub="Roster › Farmer" title={f.name}>
      <div style={{ display: "grid", gridTemplateColumns: "1.4fr 1fr", gap: 16 }}>
        <Card pad={18}>
          <div style={{ display: "flex", gap: 14 }}>
            <Avatar name={f.name} size={64}/>
            <div>
              <div style={{ fontSize: 18, fontWeight: 700 }}>{f.name}</div>
              <div style={{ fontSize: 12, color: "var(--ink-3)" }}>{f.village} · 9.67°N 7.95°E · since 2024 · {f.crop} · {f.sizeHa} ha</div>
              <div style={{ marginTop: 8, display: "flex", gap: 6 }}>
                <Pill tone="good" size="sm">SAMMAZ 15 protocol</Pill>
                <Pill tone="neutral" size="sm" soft>NIN verified</Pill>
                <Pill tone="neutral" size="sm" soft>3 photos</Pill>
              </div>
            </div>
            <div style={{ marginLeft: "auto", textAlign: "right" }}>
              <div style={{ fontSize: 10, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>Score</div>
              <div className="tnum" style={{ fontFamily: "var(--font-serif)", fontSize: 44, lineHeight: 1, color: "var(--good)" }}>88</div>
              <div style={{ fontSize: 11, color: "var(--good)", fontWeight: 600 }}>↑ +6 this season</div>
            </div>
          </div>
        </Card>

        <Card pad={18}>
          <SectionHead title="Track record"/>
          <div style={{ display: "grid", gap: 8 }}>
            <ScoreRow label="Records completeness" value={94}/>
            <ScoreRow label="Activity completion"  value={f.completion}/>
            <ScoreRow label="Budget adherence"     value={92}/>
            <ScoreRow label="Yield achievement"    value={86}/>
            <ScoreRow label="Repayment history"    value={100}/>
          </div>
        </Card>
      </div>

      {/* Detail strip */}
      <Card pad={0} style={{ marginTop: 16, overflow: "hidden" }}>
        <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)" }}>
          <ScorecardKpi label="This season spend" value="₦187,400" sub="of ₦175k plan · +7%"/>
          <ScorecardKpi label="Activities" value="38/42" sub="3 done late · 1 missed" tone="warn"/>
          <ScorecardKpi label="Expected yield" value="12.4 t" sub="5.2 t/ha · vs 5 target" tone="good"/>
          <ScorecardKpi label="Last record"  value="2h ago" sub="Voice · GPS stamped"/>
        </div>
      </Card>

      {/* Recent activity log */}
      <Card pad={0} style={{ marginTop: 16, overflow: "hidden" }}>
        <div style={{ padding: "14px 18px", borderBottom: "0.5px solid var(--hairline)" }}>
          <div style={{ fontSize: 14, fontWeight: 700 }}>Recent activity</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Last 14 days · all GPS-verified</div>
        </div>
        {[
          { day: "Today",     time: "08:12", act: "Fertilizer · Urea · 4 bags · ₦92,000", flag: "approved" },
          { day: "Today",     time: "07:45", act: "Voice note · weather observation",     flag: "approved" },
          { day: "Yesterday", time: "16:20", act: "Spray · Lambda-cyhalothrin · 1L",       flag: "approved" },
          { day: "Yesterday", time: "08:00", act: "Casual labour · 4 ppl · ₦16,000",       flag: "flagged",  reason: "No photo" },
          { day: "Sat May 16", time: "10:30", act: "Photo · Block A scouting · no pests",  flag: "approved" },
          { day: "Fri May 15", time: "14:10", act: "Skipped · 2nd weeding",                flag: "missed" },
        ].map((r, i, arr) => <FarmerActivityRow key={i} r={r} last={i === arr.length - 1}/>)}
      </Card>
    </WebShell>
  );
}

function ScoreRow({ label, value }) {
  const tone = value >= 85 ? "good" : value >= 70 ? "primary" : "warn";
  return (
    <div>
      <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 4 }}>
        <span style={{ fontSize: 12, color: "var(--ink-2)" }}>{label}</span>
        <span className="tnum" style={{ fontSize: 12, fontWeight: 700, color: tone === "good" ? "var(--good)" : "var(--ink)" }}>{value}</span>
      </div>
      <Progress value={value} height={3} tone={tone}/>
    </div>
  );
}

function ScorecardKpi({ label, value, sub, tone = "neutral" }) {
  const colorMap = { good: "var(--good)", warn: "var(--warn)", bad: "var(--bad)", neutral: "var(--ink-3)" };
  return (
    <div style={{ padding: 18, borderRight: "0.5px solid var(--hairline)" }}>
      <div style={{ fontSize: 10.5, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>{label}</div>
      <div className="tnum" style={{ fontSize: 22, fontWeight: 700, letterSpacing: -0.5, marginTop: 4 }}>{value}</div>
      <div style={{ fontSize: 11, color: colorMap[tone] }}>{sub}</div>
    </div>
  );
}

function FarmerActivityRow({ r, last }) {
  return (
    <div style={{
      padding: "12px 18px", display: "flex", alignItems: "center", gap: 12,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ width: 80, fontSize: 10.5, color: "var(--ink-3)" }}>
        <div style={{ fontWeight: 600 }}>{r.day}</div>
        <div className="tnum">{r.time}</div>
      </div>
      <Dot tone={r.flag === "approved" ? "good" : r.flag === "flagged" ? "warn" : "bad"}/>
      <div style={{ flex: 1, fontSize: 13, fontWeight: 500 }}>
        {r.act}
        {r.reason && <span style={{ fontSize: 11, color: "var(--warn)", marginLeft: 8 }}>· {r.reason}</span>}
      </div>
      <Pill tone={r.flag === "approved" ? "good" : r.flag === "flagged" ? "warn" : "bad"} size="sm" soft>
        {r.flag === "approved" ? "Approved" : r.flag === "flagged" ? "Flagged" : "Missed"}
      </Pill>
    </div>
  );
}

// ─────────── Supervisor approval (detail view) ───────────
function ApprovalDetailView() {
  const a = APPROVAL_QUEUE[0];
  return (
    <WebShell persona="coop" sub="Approvals · Sani Hassan" title="Fertilizer · Urea · 4 bags">
      <div style={{ display: "grid", gridTemplateColumns: "1.4fr 1fr", gap: 16 }}>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <div style={{ padding: "14px 18px", display: "flex", alignItems: "center", gap: 10, borderBottom: "0.5px solid var(--hairline)" }}>
            <Avatar name="Sani Hassan" size={36}/>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 14, fontWeight: 700 }}>Sani Hassan</div>
              <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Field officer · Kwoi route · 12 farms</div>
            </div>
            <Pill tone="neutral" size="sm" soft>10 min ago</Pill>
          </div>

          {/* Photo */}
          <PhotoPlaceholder label="urea · 4 bags · sani's hand" style={{ height: 280 }}/>

          {/* Detail rows */}
          <div style={{ padding: 18 }}>
            <DetailRow label="Activity"   value="Fertilizer application · top dressing"/>
            <DetailRow label="Farmer"     value="Musa Abubakar · Kwoi"/>
            <DetailRow label="Enterprise" value="Block A · Maize · SAMMAZ 15"/>
            <DetailRow label="Inputs"     value="Urea · 4 bags (200 kg)"/>
            <DetailRow label="Cost"       value="₦92,000" mono/>
            <DetailRow label="Time"       value="Tue, May 19 · 08:12"/>
            <DetailRow label="GPS"        value="9.6712° N · 7.9543° E (in Block A · 23m off centre)" mono/>
            <DetailRow label="Voice note" value="“Top-dressing Block A with three bags of NPK. Wait — four bags. Total ninety-two thousand naira.”" italic last/>
          </div>
        </Card>

        <div style={{ display: "grid", gap: 12, alignContent: "start" }}>
          {/* Action panel */}
          <Card pad={16}>
            <SectionHead title="Approve this record?"/>
            <div style={{ fontSize: 12, color: "var(--ink-3)", marginBottom: 14, lineHeight: 1.5 }}>
              Approved records lock the inventory movement, the financial ledger entry, and the budget variance for this enterprise.
            </div>
            <div style={{ display: "grid", gap: 8 }}>
              <Btn size="lg" tone="primary" icon={<IcCheck size={18}/>}>Approve as-is</Btn>
              <Btn size="md" icon={<IcSettings size={16}/>}>Edit then approve</Btn>
              <Btn size="md" tone="ghost" style={{ color: "var(--bad)" }}>Reject · ask Sani for clarification</Btn>
            </div>
          </Card>

          {/* Auto-checks */}
          <Card pad={16}>
            <SectionHead title="Auto checks"/>
            <CheckRow ok label="Voice transcript matches inputs"/>
            <CheckRow ok label="Photo geotag inside Block A"/>
            <CheckRow ok label="Inventory sufficient (12 bags on hand)"/>
            <CheckRow warn label="Cost 7% above last farm avg" detail="₦23k/bag vs avg ₦21.5k — supplier price changed"/>
            <CheckRow ok last label="Field officer authorised for farm"/>
          </Card>

          {/* History */}
          <Card pad={16}>
            <SectionHead title="Recent from Sani"/>
            <div style={{ fontSize: 11.5, color: "var(--ink-3)", lineHeight: 1.6 }}>
              4 records today · 42 this week · 98% approval rate · no rejections last 30 days
            </div>
          </Card>
        </div>
      </div>
    </WebShell>
  );
}

function DetailRow({ label, value, mono, italic, last }) {
  return (
    <div style={{
      padding: "10px 0", display: "flex", gap: 16,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ width: 110, fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", flexShrink: 0 }}>{label}</div>
      <div className={mono ? "tnum" : ""} style={{
        flex: 1, fontSize: 13, color: "var(--ink)", fontWeight: 500,
        fontFamily: mono ? "var(--font-mono)" : "inherit",
        fontStyle: italic ? "italic" : "normal",
      }}>{value}</div>
    </div>
  );
}

function CheckRow({ ok, warn, label, detail, last }) {
  return (
    <div style={{ display: "flex", gap: 10, padding: "8px 0", borderBottom: last ? 0 : "0.5px solid var(--hairline)" }}>
      <div style={{
        width: 18, height: 18, borderRadius: 999, flexShrink: 0,
        background: ok ? "var(--good)" : "var(--warn)",
        color: "#fff", display: "flex", alignItems: "center", justifyContent: "center",
      }}>{ok ? <IcCheck size={11}/> : <IcWarn size={10}/>}</div>
      <div>
        <div style={{ fontSize: 12, fontWeight: 600 }}>{label}</div>
        {detail && <div style={{ fontSize: 10.5, color: "var(--ink-3)", marginTop: 1 }}>{detail}</div>}
      </div>
    </div>
  );
}

Object.assign(window, { CoopDashboard, FarmerScorecard, ApprovalDetailView, RosterRow, AggregateChart });
