// mobile-money.jsx — Finance & bookkeeping (PRD §6 M5)
// Per-enterprise P&L, multi-account, cash position.

function MoneyScreen({ lang = "en" }) {
  const totalIn  = 4_750_000;
  const totalOut = 3_948_500;
  const cash     = 1_846_200;
  return (
    <PhoneScroll>
      <TopBar title="Money" right={
        <button style={{ width: 32, height: 32, borderRadius: 999, background: "var(--surface)", border: "0.5px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <IcFilter size={16}/>
        </button>
      }/>

      {/* Hero — cash position */}
      <div style={{ padding: "0 18px" }}>
        <Card pad={18} style={{
          background: "linear-gradient(160deg, var(--surface) 0%, var(--accent-soft) 100%)",
        }}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>
            Cash on farm
          </div>
          <div className="tnum" style={{ marginTop: 6, fontSize: 36, fontWeight: 700, letterSpacing: -1, lineHeight: 1 }}>
            <span style={{ fontSize: "0.55em", marginRight: 2, color: "var(--ink-3)" }}>₦</span>
            {cash.toLocaleString("en-NG")}
          </div>
          <div style={{ marginTop: 14, display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <AcctTile icon={<IcCoins size={14}/>} label="Cash"        amount={420_000}/>
            <AcctTile icon={<IcBank size={14}/>}  label="Zenith Bank" amount={1_185_200}/>
            <AcctTile icon={<IcMoney size={14}/>} label="Opay"        amount={241_000}/>
          </div>
        </Card>
      </div>

      {/* This month strip */}
      <div style={{ padding: "16px 18px 0" }}>
        <Card pad={14}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 10 }}>
            <div style={{ fontSize: 13, fontWeight: 700 }}>This month — May</div>
            <Pill tone="good" size="sm" soft><IcTrendUp size={11}/>+₦126k vs April</Pill>
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}>
            <div>
              <div style={{ fontSize: 11, color: "var(--ink-3)", fontWeight: 600 }}>Money in</div>
              <div className="tnum" style={{ fontSize: 18, fontWeight: 700, color: "var(--good)" }}>+{NGN(totalIn)}</div>
              <Sparkline values={[2.2, 2.8, 3.1, 4.0, 3.6, 4.2, 4.75]} w={120} h={22} tone="good"/>
            </div>
            <div>
              <div style={{ fontSize: 11, color: "var(--ink-3)", fontWeight: 600 }}>Money out</div>
              <div className="tnum" style={{ fontSize: 18, fontWeight: 700, color: "var(--bad)" }}>−{NGN(totalOut)}</div>
              <Sparkline values={[3.2, 3.5, 3.0, 4.1, 3.4, 3.8, 3.95]} w={120} h={22} tone="bad"/>
            </div>
          </div>
        </Card>
      </div>

      {/* P&L per enterprise */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="P&L per enterprise"
          action={<Pill tone="primary" size="sm" soft>This season</Pill>}/>
        <div style={{ display: "grid", gap: 8 }}>
          <PLRow e={ENTERPRISES["crop-maize-blockA"]} icon={<IcSprout size={20}/>}/>
          <PLRow e={ENTERPRISES["poultry-pen3"]}     icon={<IcChicken size={20}/>}/>
          <PLRow e={ENTERPRISES["poultry-pen4-layers"]} icon={<IcEgg size={20}/>} ongoing/>
        </div>
      </div>

      {/* Recent transactions */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="Recent transactions"
          action={<button style={{ background: "transparent", border: 0, color: "var(--primary)", fontSize: 12, fontWeight: 600 }}>All →</button>}/>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <TxRow icon={<IcCart size={18}/>}      label="Sold maize · 12 bags" enterprise="Block A · Maize" amount={+128_000} via="Cash · Iseyin"     at="9:24" status="synced"/>
          <TxRow icon={<IcReceipt size={18}/>}   label="Urea · 4 bags"        enterprise="Block A · Maize" amount={-92_000}  via="Agro-dealer · credit" at="08:12" status="synced" auto/>
          <TxRow icon={<IcTeam size={18}/>}      label="Casual labour · 4 ppl" enterprise="Block A · Maize" amount={-16_000} via="Cash"               at="Yesterday" status="pending-approval"/>
          <TxRow icon={<IcReceipt size={18}/>}   label="Newcastle vaccine"    enterprise="Pen 3 · Broilers" amount={-2_520}   via="Vet visit · cash"   at="Yesterday" status="synced"/>
          <TxRow icon={<IcTractor size={18}/>}   label="Ploughing · 2.2 ha"   enterprise="Block B · Maize" amount={-110_000} via="Zenith transfer"    at="Sat" status="synced" last/>
        </Card>
      </div>

      {/* Export */}
      <div style={{ padding: "20px 18px 0" }}>
        <SectionHead title="For your bank or accountant"/>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
          <PictureTile icon={<IcPdf size={22}/>} label="P&L Report" sub="Per enterprise · PDF" tone="primary"/>
          <PictureTile icon={<IcDownload size={22}/>} label="Statement" sub="CSV · all accounts" tone="neutral"/>
        </div>
      </div>
    </PhoneScroll>
  );
}

function AcctTile({ icon, label, amount }) {
  return (
    <div style={{
      padding: "10px 12px", background: "var(--surface)", borderRadius: 10,
      border: "0.5px solid var(--border)",
    }}>
      <div style={{ display: "flex", alignItems: "center", gap: 4, color: "var(--ink-3)" }}>
        {icon}
        <span style={{ fontSize: 10, fontWeight: 600 }}>{label}</span>
      </div>
      <div className="tnum" style={{ fontSize: 13, fontWeight: 700, marginTop: 4 }}>₦{amount.toLocaleString("en-NG")}</div>
    </div>
  );
}

function PLRow({ e, icon, ongoing }) {
  const profit = e.actualProfit ?? e.expectedProfit;
  const tone = e.status === "good" ? "good" : e.status === "warn" ? "warn" : "bad";
  return (
    <Card pad={14}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <div style={{
          width: 36, height: 36, borderRadius: 10,
          background: "var(--primary-soft)", color: "var(--primary)",
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>{icon}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 13, fontWeight: 700, letterSpacing: -0.15 }}>{e.label}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>
            In <span className="tnum">{NGN(e.actualRevenue ?? e.expectedRevenue * 0.6)}</span> · Out <span className="tnum">{NGN(e.spent)}</span>
            {ongoing && <span style={{ marginLeft: 6, color: "var(--warn)" }}>· In progress</span>}
          </div>
        </div>
        <div style={{ textAlign: "right" }}>
          <div className="tnum" style={{ fontSize: 15, fontWeight: 700, color: profit > 0 ? "var(--good)" : "var(--bad)" }}>
            {profit > 0 ? "+" : "−"}{NGN(profit)}
          </div>
          <Pill tone={tone} size="sm" soft>{ongoing ? "Projected" : "Actual"}</Pill>
        </div>
      </div>
    </Card>
  );
}

function TxRow({ icon, label, enterprise, amount, via, at, status, auto, last }) {
  return (
    <div style={{
      padding: "12px 14px", display: "flex", alignItems: "center", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{
        width: 32, height: 32, borderRadius: 8, flexShrink: 0,
        background: amount > 0 ? "var(--good-soft)" : "var(--surface-sunk)",
        color: amount > 0 ? "var(--good)" : "var(--ink-2)",
        display: "flex", alignItems: "center", justifyContent: "center",
      }}>{icon}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 13, fontWeight: 600 }}>{label}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", display: "flex", gap: 4, alignItems: "center", flexWrap: "wrap" }}>
          <span>{enterprise}</span>
          <span>·</span>
          <span>{via}</span>
          {auto && <Pill size="sm" tone="primary" soft><IcSync size={8}/>auto-linked</Pill>}
        </div>
      </div>
      <div style={{ textAlign: "right" }}>
        <div className="tnum" style={{ fontSize: 13.5, fontWeight: 700, color: amount > 0 ? "var(--good)" : "var(--ink)" }}>
          {amount > 0 ? "+" : "−"}{NGN(amount)}
        </div>
        <div style={{ fontSize: 10, color: "var(--ink-3)" }}>
          {status === "pending-approval" ? "⏳ waiting" : at}
        </div>
      </div>
    </div>
  );
}

Object.assign(window, { MoneyScreen, PLRow, TxRow });
