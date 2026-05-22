// canvas-app.jsx — Gitako design survey: pan/zoom canvas with all screens.

// Themed wrapper — sets CSS variables for the artboard via data-theme.
function Themed({ theme = "cream", style, children }) {
  return (
    <div data-theme={theme} style={{
      height: "100%", width: "100%", background: "var(--bg-deep)",
      ...style,
    }}>{children}</div>
  );
}

// MBoard — mobile artboard with phone frame inside
function MBoard({ theme = "cream", children }) {
  return (
    <Themed theme={theme} style={{
      display: "flex", alignItems: "center", justifyContent: "center",
      background: "var(--bg-deep)",
    }}>
      <Phone>{children}</Phone>
    </Themed>
  );
}

// WBoard — web artboard
function WBoard({ theme = "cream", children }) {
  return (
    <Themed theme={theme} style={{ background: "var(--bg-deep)", padding: 20 }}>
      <div style={{
        width: "100%", height: "100%", borderRadius: 12, overflow: "hidden",
        background: "var(--surface)",
        boxShadow: "0 1px 2px oklch(0% 0 0 / 0.06), 0 20px 50px oklch(0% 0 0 / 0.10)",
        border: "0.5px solid var(--border)",
        display: "flex", flexDirection: "column",
      }}>
        {/* Mini browser chrome */}
        <div style={{
          height: 32, background: "var(--surface-sunk)",
          display: "flex", alignItems: "center", gap: 8, padding: "0 12px",
          borderBottom: "0.5px solid var(--border)",
        }}>
          <div style={{ display: "flex", gap: 5 }}>
            <span style={{ width: 9, height: 9, borderRadius: 999, background: "oklch(67% 0.12 28)" }}/>
            <span style={{ width: 9, height: 9, borderRadius: 999, background: "oklch(77% 0.13 75)" }}/>
            <span style={{ width: 9, height: 9, borderRadius: 999, background: "oklch(70% 0.13 145)" }}/>
          </div>
          <div style={{ marginLeft: 12, padding: "4px 10px", background: "var(--surface)", borderRadius: 5, fontSize: 10, color: "var(--ink-3)" }}>
            app.gitako.farm
          </div>
        </div>
        <div style={{ flex: 1, minHeight: 0, overflow: "hidden" }}>{children}</div>
      </div>
    </Themed>
  );
}

function GitakoCanvas() {
  return (
    <>
      {/* Fixed nav button — open the interactive prototype */}
      <a href="Prototype.html" style={{
        position: "fixed", top: 16, right: 16, zIndex: 1000,
        padding: "10px 16px", borderRadius: 999,
        background: "oklch(22% 0.020 150)", color: "oklch(96% 0.010 95)",
        textDecoration: "none", fontFamily: '"Plus Jakarta Sans", system-ui, sans-serif',
        fontSize: 13, fontWeight: 600,
        boxShadow: "0 6px 16px rgba(0,0,0,0.18)",
        display: "inline-flex", alignItems: "center", gap: 8,
      }}>
        <span style={{
          width: 18, height: 18, borderRadius: 999, background: "oklch(72% 0.135 65)",
          display: "inline-flex", alignItems: "center", justifyContent: "center",
        }}>
          <svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="oklch(22% 0 0)" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
            <path d="M9 6l6 6-6 6"/>
          </svg>
        </span>
        Open interactive prototype
      </a>
    <DesignCanvas>
      {/* ─────────── 1. Identity ─────────── */}
      <DCSection id="identity" title="Gitako · visual identity" subtitle="Color · type · components · positioning">
        <DCArtboard id="identity-board" label="System sheet" width={1280} height={720} style={{ background: "var(--bg)" }}>
          <Themed theme="cream" style={{ background: "var(--bg)" }}>
            <IdentityBoard/>
          </Themed>
        </DCArtboard>
        <DCArtboard id="identity-bright" label="Direction B · Bright" width={1280} height={720}>
          <Themed theme="bright" style={{ background: "var(--bg)" }}>
            <IdentityBoard/>
          </Themed>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 2. The Loop ─────────── */}
      <DCSection id="loop" title="The canonical operational loop" subtitle="Plan → Do → Record → Evaluate · applied to every enterprise type">
        <DCArtboard id="loop-overview" label="Loop · overview" width={1280} height={720}>
          <Themed theme="cream"><LoopBoard/></Themed>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 3. Mobile · Onboarding flow ─────────── */}
      <DCSection id="onboarding-flow" title="Onboarding · splash → done" subtitle="13 screens · auth, farm setup, KYC, team invites · everything before the app">
        <DCArtboard id="onb-splash" label="① Splash" width={402} height={874}>
          <MBoard><SplashOnb/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-welcome" label="② Welcome" width={402} height={874}>
          <MBoard><WelcomeOnb onNext={()=>{}} onSkip={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-language" label="③ Language" width={402} height={874}>
          <MBoard><LanguageOnb lang="en" setLang={()=>{}} onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-auth" label="④ Sign up / log in" width={402} height={874}>
          <MBoard><AuthChooserOnb onSignup={()=>{}} onLogin={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-phone-signup" label="⑤ Phone (sign up)" width={402} height={874}>
          <MBoard><PhoneOnb mode="signup" phone="" setPhone={()=>{}} onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-phone-login" label="⑤ Phone (log in)" width={402} height={874}>
          <MBoard><PhoneOnb mode="login" phone="" setPhone={()=>{}} onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-otp" label="⑥ OTP" width={402} height={874}>
          <MBoard><OtpOnb filled={4} onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      <DCSection id="onboarding-farm" title="Onboarding · farm setup" subtitle="Persona, farm details, location, enterprises, KYC, staff, done">
        <DCArtboard id="onb-persona" label="⑦ Account type" width={402} height={874}>
          <MBoard><PersonaOnb persona="smallholder" setPersona={()=>{}} onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-farm-details" label="⑧ Farm name + type" width={402} height={874}>
          <MBoard><FarmDetailsOnb onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-farm-location" label="⑨ Farm location" width={402} height={874}>
          <MBoard><FarmLocationOnb onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-enterprises" label="⑩ Enterprises" width={402} height={874}>
          <MBoard><EnterprisesOnb onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-kyc" label="⑪ KYC · NIN" width={402} height={874}>
          <MBoard><KycOnb onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-staff" label="⑫ Invite staff" width={402} height={874}>
          <MBoard><InviteStaffOnb onNext={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="onb-done" label="⑬ All set" width={402} height={874}>
          <MBoard><DoneOnb onEnter={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── Mobile · Livestock module ─────────── */}
      <DCSection id="livestock-hub" title="Livestock · hub + flock detail"
                 subtitle="6 enterprises · poultry, cattle, pigs, goats, fish · all share the canonical loop">
        <DCArtboard id="lv-hub" label="Livestock hub" width={402} height={874}>
          <MBoard><LivestockHubScreen onOpen={()=>{}}/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-broiler" label="Broiler · Pen 3 · day 48" width={402} height={874}>
          <MBoard><PoultryFlockScreen onOpen={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-layer" label="Layers · Pen 4" width={402} height={874}>
          <MBoard><LayerFlockScreen onOpen={()=>{}} onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-routine" label="Daily routine" width={402} height={874}>
          <MBoard><DailyRoutineScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-vax" label="Vaccinations" width={402} height={874}>
          <MBoard><VaccinationScheduleScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      <DCSection id="livestock-cattle" title="Livestock · cattle & breeding"
                 subtitle="Individual animal cards · lifetime timeline · breeding calendar">
        <DCArtboard id="lv-cattle" label="Cattle herd" width={402} height={874}>
          <MBoard><CattleHerdScreen onBack={()=>{}} onOpenAnimal={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-animal" label="Animal profile · Princess" width={402} height={874}>
          <MBoard><AnimalProfileScreen onBack={()=>{}} tag="NG-2304"/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-breeding" label="Breeding calendar" width={402} height={874}>
          <MBoard><BreedingCalendarScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      <DCSection id="livestock-fish-health" title="Livestock · fish · health · feed"
                 subtitle="Water quality, withdrawal periods, feed stock vs daily need">
        <DCArtboard id="lv-fish" label="Catfish pond · Pond 2" width={402} height={874}>
          <MBoard><FishPondScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-health" label="Health & medication" width={402} height={874}>
          <MBoard><HealthLogScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="lv-feed" label="Feed plan · reorder" width={402} height={874}>
          <MBoard><FeedPlanScreen onBack={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── Mobile · home & dashboards ─────────── */}
      <DCSection id="onboard-home" title="Mobile · home" subtitle="Today's Farm Work · the daily-driver screen after onboarding">
        <DCArtboard id="onboarding-old" label="Onboarding · simple" width={402} height={874}>
          <MBoard><OnboardingScreen lang="en"/></MBoard>
        </DCArtboard>
        <DCArtboard id="home" label="Today's Farm Work" width={402} height={874}>
          <MBoard><HomeScreen persona="smallholder" lang="en" online={true} onNav={()=>{}}/><MobileTabBar active="home" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="home-offline" label="Today · offline" width={402} height={874}>
          <MBoard><HomeScreen persona="smallholder" lang="en" online={false} onNav={()=>{}}/><MobileTabBar active="home" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="more" label="More menu" width={402} height={874}>
          <MBoard><MoreScreen onPick={()=>{}} persona="smallholder"/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 4. Mobile · PLAN phase ─────────── */}
      <DCSection id="plan" title="PLAN · budget · calendar · expected" subtitle="Auto-generated 28-task calendar · plain-language money · status colors">
        <DCArtboard id="plan-budget" label="Plan · budget" width={402} height={874}>
          <MBoard><PlanScreen enterprise="crop" initialTab="budget"/><MobileTabBar active="plan" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="plan-calendar" label="Plan · calendar" width={402} height={874}>
          <MBoard><PlanScreen enterprise="crop" initialTab="calendar"/><MobileTabBar active="plan" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="plan-yield" label="Plan · what-if" width={402} height={874}>
          <MBoard><PlanScreen enterprise="crop" initialTab="yield"/><MobileTabBar active="plan" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="plan-poultry" label="Plan · poultry batch" width={402} height={874}>
          <MBoard><PlanScreen enterprise="poultry" initialTab="budget"/><MobileTabBar active="plan" onChange={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 5. Mobile · RECORD phase ─────────── */}
      <DCSection id="record" title="RECORD · the killer UX" subtitle="Voice + picture menu + photo · low-literacy first · supervisor approval">
        <DCArtboard id="rec-step1" label="① Pick activity" width={402} height={874}>
          <MBoard><RecordScreen enterprise="poultry" initialStep={1} persona="smallholder"/></MBoard>
        </DCArtboard>
        <DCArtboard id="rec-step2" label="② Speak / photo" width={402} height={874}>
          <MBoard><RecordScreen enterprise="poultry" initialStep={2} persona="smallholder"/></MBoard>
        </DCArtboard>
        <DCArtboard id="rec-step3" label="③ Review (auto-filled)" width={402} height={874}>
          <MBoard><RecordScreen enterprise="crop" initialStep={3} persona="fieldofficer"/></MBoard>
        </DCArtboard>
        <DCArtboard id="rec-step4" label="④ Saved" width={402} height={874}>
          <MBoard><RecordScreen enterprise="crop" initialStep={4} persona="fieldofficer"/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 6. Mobile · EVALUATE phase ─────────── */}
      <DCSection id="eval" title="EVALUATE · the killer feature" subtitle="Plan vs actual · plain-language summary · per-enterprise variance">
        <DCArtboard id="eval-crop" label="Evaluate · crop season" width={402} height={874}>
          <MBoard><EvaluateScreen enterprise="crop" lang="en"/><MobileTabBar active="" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="eval-poultry" label="Evaluate · poultry batch" width={402} height={874}>
          <MBoard><EvaluateScreen enterprise="poultry" lang="en"/><MobileTabBar active="" onChange={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 7. Mobile · Money + Inventory ─────────── */}
      <DCSection id="money-inv" title="Money · Inventory · Stores" subtitle="P&L per enterprise · cash position · 50+ items across stores · auto-linked transactions">
        <DCArtboard id="money" label="Money · cash + P&L" width={402} height={874}>
          <MBoard><MoneyScreen lang="en"/><MobileTabBar active="money" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="inventory" label="Stores · inventory" width={402} height={874}>
          <MBoard><InventoryScreen lang="en"/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="blocks" label="Block design" width={402} height={874}>
          <MBoard><BlockDesignScreen/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="enterprises-list" label="Enterprises list" width={402} height={874}>
          <MBoard><EnterprisesScreen/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 8. Mobile · Sync + Notifications ─────────── */}
      <DCSection id="sync-notif" title="Offline · sync · notifications" subtitle="7-day write log · weather-aware alerts · supervisor approvals">
        <DCArtboard id="sync-online" label="Sync · all saved" width={402} height={874}>
          <MBoard><SyncScreen online={true}/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="sync-offline" label="Sync · offline mode" width={402} height={874}>
          <MBoard><SyncScreen online={false}/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="notif" label="Notifications" width={402} height={874}>
          <MBoard><NotificationsScreen lang="en"/><MobileTabBar active="more" onChange={()=>{}}/></MBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 9. Web · Commercial owner ─────────── */}
      <DCSection id="web-comm" title="Web dashboard · commercial owner" subtitle="P2 Lekan Adesina · 84 ha · 5 enterprises · team approvals">
        <DCArtboard id="comm-dash" label="Commercial · operating overview" width={1240} height={820}>
          <WBoard><CommercialDashboard/></WBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 10. Web · Cooperative portal ─────────── */}
      <DCSection id="web-coop" title="Web dashboard · cooperative admin" subtitle="P4 Kwoi Co-op · 52 farmers · supervisor approval · aggregate reports">
        <DCArtboard id="coop-dash" label="Co-op · roster + approvals" width={1240} height={820}>
          <WBoard><CoopDashboard/></WBoard>
        </DCArtboard>
        <DCArtboard id="coop-scorecard" label="Co-op · farmer scorecard" width={1240} height={820}>
          <WBoard><FarmerScorecard/></WBoard>
        </DCArtboard>
        <DCArtboard id="coop-approval" label="Co-op · approval detail" width={1240} height={820}>
          <WBoard><ApprovalDetailView/></WBoard>
        </DCArtboard>
      </DCSection>

      {/* ─────────── 11. Direction B · Bright ─────────── */}
      <DCSection id="bright" title="Direction B · Bright" subtitle="Cleaner fintech treatment — same components, different palette">
        <DCArtboard id="home-bright" label="Today · Bright" width={402} height={874}>
          <MBoard theme="bright"><HomeScreen persona="smallholder" lang="en" online={true} onNav={()=>{}}/><MobileTabBar active="home" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="plan-bright" label="Plan · Bright" width={402} height={874}>
          <MBoard theme="bright"><PlanScreen enterprise="crop" initialTab="budget"/><MobileTabBar active="plan" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="rec-bright" label="Record · Bright" width={402} height={874}>
          <MBoard theme="bright"><RecordScreen enterprise="poultry" initialStep={2}/></MBoard>
        </DCArtboard>
        <DCArtboard id="eval-bright" label="Evaluate · Bright" width={402} height={874}>
          <MBoard theme="bright"><EvaluateScreen enterprise="poultry" lang="en"/><MobileTabBar active="" onChange={()=>{}}/></MBoard>
        </DCArtboard>
        <DCArtboard id="comm-bright" label="Commercial · Bright" width={1240} height={820}>
          <WBoard theme="bright"><CommercialDashboard/></WBoard>
        </DCArtboard>
        <DCArtboard id="coop-bright" label="Co-op · Bright" width={1240} height={820}>
          <WBoard theme="bright"><CoopDashboard/></WBoard>
        </DCArtboard>
      </DCSection>
    </DesignCanvas>
    </>
  );
}

Object.assign(window, { GitakoCanvas, Themed, MBoard, WBoard });
