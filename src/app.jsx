// app.jsx — root app, persona/theme/state, navigation, tweaks panel.

const { useState: useAppState, useEffect: useAppEffect } = React;

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "theme": "cream",
  "persona": "smallholder",
  "lang": "en",
  "online": true,
  "enterprise": "crop",
  "phase": "do",
  "mobileScreen": "home",
  "webScreen": "dashboard",
  "flow": "app",
  "onbStep": "splash"
}/*EDITMODE-END*/;

// ─────────── Mobile router ───────────
function MobileSurface({ t, setTweak }) {
  const [tab, setTab]       = useAppState(t.mobileScreen || "home");
  const [recordOpen, setRO] = useAppState(false);
  const [moreScreen, setMS] = useAppState(null); // sub-screens accessible from "More"

  // Sync tab back into tweaks
  useAppEffect(() => { setTweak("mobileScreen", tab); }, [tab]);

  const onTabChange = (id) => {
    if (id === "record") { setRO(true); return; }
    setTab(id); setMS(null);
  };

  const onQuickAction = (id) => {
    if (id === "record" || id === "expense" || id === "harvest") { setRO(true); return; }
    if (id === "report") { setTab("evaluate"); return; }
  };

  // Resolve current main screen
  let screen;
  if (moreScreen) {
    if (moreScreen === "inventory")        screen = <InventoryScreen lang={t.lang}/>;
    else if (moreScreen === "notif")       screen = <NotificationsScreen lang={t.lang}/>;
    else if (moreScreen === "onboard")     screen = <OnboardingScreen lang={t.lang}/>;
    else if (moreScreen === "sync")        screen = <SyncScreen online={t.online}/>;
    else if (moreScreen === "blocks")      screen = <BlockDesignScreen/>;
    else if (moreScreen === "enterprises") screen = <EnterprisesScreen/>;
    else if (moreScreen === "livestock")   screen = <LivestockHubScreen onOpen={setMS}/>;
    else if (moreScreen === "poultry" || moreScreen === "lv-broiler")
                                            screen = <PoultryFlockScreen  onOpen={setMS} onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "poultry-layer" || moreScreen === "lv-layer")
                                            screen = <LayerFlockScreen    onOpen={setMS} onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "cattle" || moreScreen === "lv-cattle")
                                            screen = <CattleHerdScreen    onBack={() => setMS("livestock")} onOpenAnimal={() => setMS("lv-animal")}/>;
    else if (moreScreen === "pig" || moreScreen === "lv-pig")
                                            screen = <PoultryFlockScreen  onOpen={setMS} onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "goat" || moreScreen === "lv-goat")
                                            screen = <CattleHerdScreen    onBack={() => setMS("livestock")} onOpenAnimal={() => setMS("lv-animal")}/>;
    else if (moreScreen === "fish" || moreScreen === "lv-fish")
                                            screen = <FishPondScreen      onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "lv-animal")   screen = <AnimalProfileScreen onBack={() => setMS("cattle")}/>;
    else if (moreScreen === "routine")     screen = <DailyRoutineScreen  onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "vax")         screen = <VaccinationScheduleScreen onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "breeding")    screen = <BreedingCalendarScreen onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "health")      screen = <HealthLogScreen onBack={() => setMS("livestock")}/>;
    else if (moreScreen === "feed")        screen = <FeedPlanScreen onBack={() => setMS("livestock")}/>;
  } else if (tab === "home")     screen = <HomeScreen persona={t.persona} lang={t.lang} online={t.online} onNav={onQuickAction}/>;
  else if (tab === "plan")       screen = <PlanScreen enterprise={t.enterprise} lang={t.lang}/>;
  else if (tab === "money")      screen = <MoneyScreen lang={t.lang}/>;
  else if (tab === "evaluate")   screen = <EvaluateScreen enterprise={t.enterprise} lang={t.lang}/>;
  else if (tab === "more")       screen = <MoreScreen onPick={setMS} persona={t.persona}/>;
  else                            screen = <HomeScreen persona={t.persona} lang={t.lang} online={t.online} onNav={onQuickAction}/>;

  // map our actual tab to tab-bar's "active" id (tab-bar only knows home/plan/record/money/more)
  const tabBarActive = ["home", "plan", "money", "more"].includes(tab) ? tab : "more";

  return (
    <Phone>
      {screen}
      {recordOpen && (
        <RecordScreen
          enterprise={t.enterprise}
          lang={t.lang}
          persona={t.persona}
          onClose={() => setRO(false)}
        />
      )}
      <MobileTabBar active={tabBarActive} onChange={onTabChange}/>
    </Phone>
  );
}

// ─────────── Web surface (commercial / co-op) ───────────
function WebSurface({ t }) {
  const persona = t.persona;
  // Subtle browser frame
  return (
    <div style={{
      width: 1240, height: 820, borderRadius: 14, overflow: "hidden",
      background: "var(--surface)", border: "0.5px solid var(--border)",
      boxShadow: "0 1px 2px oklch(0% 0 0 / 0.05), 0 30px 70px oklch(0% 0 0 / 0.12)",
      display: "flex", flexDirection: "column",
    }}>
      {/* Browser chrome */}
      <div style={{
        height: 38, background: "var(--surface-sunk)",
        display: "flex", alignItems: "center", gap: 10, padding: "0 14px",
        borderBottom: "0.5px solid var(--border)",
      }}>
        <div style={{ display: "flex", gap: 6 }}>
          <span style={{ width: 11, height: 11, borderRadius: 999, background: "oklch(67% 0.12 28)" }}/>
          <span style={{ width: 11, height: 11, borderRadius: 999, background: "oklch(77% 0.13 75)" }}/>
          <span style={{ width: 11, height: 11, borderRadius: 999, background: "oklch(70% 0.13 145)" }}/>
        </div>
        <div style={{ marginLeft: 12, padding: "5px 12px", background: "var(--surface)", borderRadius: 6, fontSize: 11, color: "var(--ink-3)", display: "flex", alignItems: "center", gap: 6, minWidth: 280 }}>
          <Dot tone="good" size={5}/>app.gitako.farm/{persona === "coop" ? "kwoi-coop" : "lekan-farms"}
        </div>
      </div>
      <div style={{ flex: 1, minHeight: 0 }}>
        {persona === "coop" ? <CoopDashboard/> : <CommercialDashboard/>}
      </div>
    </div>
  );
}

// ─────────── Onboarding surface — flow + external step nav ───────────
function OnboardingSurface({ t, setTweak }) {
  const step = t.onbStep || "splash";
  const idx = Math.max(0, ONB_STEPS.indexOf(step));
  const setStep = (s) => setTweak("onbStep", s);
  const labels = {
    "splash": "Splash",
    "welcome": "Welcome",
    "language": "Language",
    "auth": "Sign up · Log in",
    "phone": "Phone number",
    "otp": "OTP verification",
    "persona": "Account type",
    "farm-details": "Farm details",
    "farm-location": "Farm location",
    "enterprises": "Enterprises",
    "kyc": "KYC (NIN)",
    "staff": "Invite staff",
    "done": "All set",
  };

  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 18 }}>
      <Phone>
        <OnboardingFlow step={step} onStepChange={setStep} onExit={() => { setTweak("flow", "app"); setStep("splash"); }}/>
      </Phone>
      {/* External step controls */}
      <div style={{
        display: "flex", alignItems: "center", gap: 10,
        padding: "10px 14px", background: "var(--surface)",
        borderRadius: 999, border: "0.5px solid var(--border)",
        boxShadow: "var(--shadow-2)",
        fontFamily: "var(--font-display)", color: "var(--ink)",
      }}>
        <button onClick={() => setStep(ONB_STEPS[Math.max(0, idx - 1)])} disabled={idx === 0}
                style={{
                  width: 32, height: 32, borderRadius: 999, border: 0,
                  background: idx === 0 ? "var(--surface-sunk)" : "var(--ink)",
                  color: idx === 0 ? "var(--ink-4)" : "var(--surface)",
                  display: "flex", alignItems: "center", justifyContent: "center",
                  cursor: idx === 0 ? "not-allowed" : "pointer",
                }}>
          <IcBack size={16}/>
        </button>
        <div style={{ minWidth: 180, textAlign: "center" }}>
          <div style={{ fontSize: 10, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.06, textTransform: "uppercase" }}>
            Step {idx + 1} of {ONB_STEPS.length}
          </div>
          <div style={{ fontSize: 13, fontWeight: 700 }}>{labels[step]}</div>
        </div>
        <button onClick={() => setStep(ONB_STEPS[Math.min(ONB_STEPS.length - 1, idx + 1)])} disabled={idx === ONB_STEPS.length - 1}
                style={{
                  width: 32, height: 32, borderRadius: 999, border: 0,
                  background: idx === ONB_STEPS.length - 1 ? "var(--surface-sunk)" : "var(--primary)",
                  color: idx === ONB_STEPS.length - 1 ? "var(--ink-4)" : "var(--primary-ink)",
                  display: "flex", alignItems: "center", justifyContent: "center",
                  cursor: idx === ONB_STEPS.length - 1 ? "not-allowed" : "pointer",
                }}>
          <IcChev dir="right" size={16}/>
        </button>
        <div style={{ width: 1, height: 22, background: "var(--hairline)", margin: "0 4px" }}/>
        <button onClick={() => setStep("splash")} style={{
          background: "transparent", border: 0, color: "var(--ink-3)",
          fontSize: 12, fontWeight: 600, cursor: "pointer",
        }}>↺ Restart</button>
        <button onClick={() => setTweak("flow", "app")} style={{
          background: "transparent", border: 0, color: "var(--primary)",
          fontSize: 12, fontWeight: 600, cursor: "pointer",
        }}>Exit to app →</button>
      </div>
      {/* Step rail */}
      <div style={{ display: "flex", gap: 4, maxWidth: 480, flexWrap: "wrap", justifyContent: "center" }}>
        {ONB_STEPS.map((s, i) => (
          <button key={s} onClick={() => setStep(s)} style={{
            padding: "4px 8px", borderRadius: 999,
            background: s === step ? "var(--primary)" : "var(--surface)",
            color: s === step ? "var(--primary-ink)" : "var(--ink-3)",
            border: s === step ? 0 : "0.5px solid var(--border)",
            fontSize: 10, fontWeight: 600, cursor: "pointer",
          }}>{i + 1}. {labels[s]}</button>
        ))}
      </div>
    </div>
  );
}

// ─────────── App root ───────────
function GitakoApp() {
  const [t, setTweak] = useTweaks(TWEAK_DEFAULTS);

  useAppEffect(() => {
    document.documentElement.setAttribute("data-theme", t.theme);
  }, [t.theme]);

  const isMobile = t.persona === "smallholder" || t.persona === "fieldofficer";
  const isOnboarding = t.flow === "onboarding";

  return (
    <div style={{
      minHeight: "100vh",
      display: "flex", alignItems: "center", justifyContent: "center",
      padding: 32, background: "var(--bg-deep)",
    }}>
      {isOnboarding
        ? <OnboardingSurface t={t} setTweak={setTweak}/>
        : (isMobile ? <MobileSurface t={t} setTweak={setTweak}/> : <WebSurface t={t}/>)}

      <TweaksPanel title="Gitako Tweaks">
        <TweakSection label="Flow">
          <TweakRadio label="Mode" value={t.flow}
            options={[{ value: "app", label: "App" }, { value: "onboarding", label: "Onboarding" }]}
            onChange={(v) => setTweak("flow", v)} />
          {isOnboarding && (
            <TweakSelect label="Onboarding step" value={t.onbStep}
              options={ONB_STEPS.map(s => ({ value: s, label: s.replace(/-/g, " ") }))}
              onChange={(v) => setTweak("onbStep", v)} />
          )}
        </TweakSection>
        <TweakSection label="Surface">
          <TweakSelect label="Persona" value={t.persona}
            options={[
              { value: "smallholder",   label: "📱 P1 Smallholder" },
              { value: "fieldofficer",  label: "📱 P3 Field officer" },
              { value: "commercial",    label: "💻 P2 Commercial owner" },
              { value: "coop",          label: "💻 P4 Co-op admin" },
            ]}
            onChange={(v) => setTweak("persona", v)} />
          {isMobile && (
            <TweakSelect label="Screen" value={t.mobileScreen}
              options={[
                { value: "home",      label: "Today's Farm Work" },
                { value: "plan",      label: "Plan (budget · calendar)" },
                { value: "evaluate",  label: "Evaluate (report)" },
                { value: "money",     label: "Money (P&L · cash)" },
                { value: "more",      label: "More menu" },
              ]}
              onChange={(v) => setTweak("mobileScreen", v)} />
          )}
        </TweakSection>

        <TweakSection label="Visual direction">
          <TweakRadio label="Theme" value={t.theme}
            options={[{ value: "cream", label: "A · Cream" }, { value: "bright", label: "B · Bright" }]}
            onChange={(v) => setTweak("theme", v)} />
          <div style={{ display: "flex", gap: 6, marginTop: 4 }}>
            <button onClick={() => setTweak("theme", "cream")} style={{
              flex: 1, height: 36, border: 0, borderRadius: 6, cursor: "pointer",
              background: "#1F4A33", position: "relative", overflow: "hidden",
              boxShadow: t.theme === "cream" ? "0 0 0 2px var(--primary)" : "none",
            }}>
              <span style={{ position: "absolute", inset: 0, left: "60%", background: "#F7F4EC" }}/>
              <span style={{ position: "absolute", right: 4, top: 4, bottom: 4, width: 8, background: "#C68838" }}/>
            </button>
            <button onClick={() => setTweak("theme", "bright")} style={{
              flex: 1, height: 36, border: 0, borderRadius: 6, cursor: "pointer",
              background: "#1F8C5F", position: "relative", overflow: "hidden",
              boxShadow: t.theme === "bright" ? "0 0 0 2px var(--primary)" : "none",
            }}>
              <span style={{ position: "absolute", inset: 0, left: "60%", background: "#FFFFFF" }}/>
              <span style={{ position: "absolute", right: 4, top: 4, bottom: 4, width: 8, background: "#D14A2E" }}/>
            </button>
          </div>
        </TweakSection>

        <TweakSection label="Context">
          <TweakRadio label="Enterprise" value={t.enterprise}
            options={[{ value: "crop", label: "Crop" }, { value: "poultry", label: "Poultry" }]}
            onChange={(v) => setTweak("enterprise", v)} />
          <TweakRadio label="Loop phase" value={t.phase}
            options={[
              { value: "plan", label: "Plan" },
              { value: "do", label: "Do" },
              { value: "record", label: "Record" },
              { value: "evaluate", label: "Eval" },
            ]}
            onChange={(v) => {
              setTweak("phase", v);
              // Auto-navigate mobile screen to match
              if (isMobile) {
                const mapping = { plan: "plan", do: "home", record: "home", evaluate: "evaluate" };
                setTweak("mobileScreen", mapping[v] || "home");
              }
            }} />
          <TweakSelect label="Language" value={t.lang}
            options={[
              { value: "en", label: "English" }, { value: "ha", label: "Hausa" },
              { value: "yo", label: "Yorùbá" }, { value: "ig", label: "Igbo" },
              { value: "pcm", label: "Pidgin" },
            ]}
            onChange={(v) => setTweak("lang", v)} />
          <TweakToggle label="Online" value={t.online}
            onChange={(v) => setTweak("online", v)} />
        </TweakSection>

        <TweakSection label="Jump to">
          <TweakButton label="Open design canvas (all screens)" onClick={() => window.location.href = "Gitako.html"} secondary/>
        </TweakSection>
      </TweaksPanel>
    </div>
  );
}

Object.assign(window, { GitakoApp });
