// mobile-record.jsx — Activity recording: voice + picture menu + photo + supervisor approval.
// PRD §5.3: "The recording UI is the single most important UX in the product."

const { useState: useStateRec, useEffect: useEffectRec } = React;

// ─────────── Record screen — full-screen sheet ───────────
function RecordScreen({ enterprise = "poultry", lang = "en", onClose, persona = "smallholder", initialStep = 1 }) {
  // 4 steps: 1 pick activity → 2 voice+photo capture → 3 review → 4 submitted
  const [step, setStep] = useStateRec(initialStep);
  const [activity, setActivity] = useStateRec(initialStep > 1 ? (ACTIVITY_TYPES[enterprise] || ACTIVITY_TYPES.crop)[0] : null);
  const [listening, setListening] = useStateRec(initialStep === 2);
  const [transcript, setTranscript] = useStateRec(initialStep >= 3 ? (enterprise === "poultry" ? "Two birds died in Pen 3 this morning. They were limping yesterday. Removed and buried." : "Top-dressing Block A with three bags of NPK, total ninety-two thousand naira.") : "");
  const [photo, setPhoto] = useStateRec(initialStep >= 3);
  const isFieldOfficer = persona === "fieldofficer";

  const acts = ACTIVITY_TYPES[enterprise] || ACTIVITY_TYPES.crop;

  // Auto-advance simulated voice transcription
  useEffectRec(() => {
    if (!listening) return;
    const target = enterprise === "poultry"
      ? "Two birds died in Pen 3 this morning. They were limping yesterday. Removed and buried."
      : "Top-dressing Block A with three bags of NPK, total ninety-two thousand naira.";
    let i = 0;
    const id = setInterval(() => {
      i += Math.ceil(Math.random() * 3);
      setTranscript(target.slice(0, i));
      if (i >= target.length) clearInterval(id);
    }, 80);
    return () => clearInterval(id);
  }, [listening, enterprise]);

  const onPickActivity = (a) => {
    setActivity(a);
    setStep(2);
  };

  return (
    <div style={{
      position: "absolute", inset: 0, background: "var(--bg)",
      zIndex: 100, display: "flex", flexDirection: "column",
    }}>
      {/* Top bar */}
      <div style={{ padding: "56px 16px 12px", display: "flex", alignItems: "center", gap: 10 }}>
        <button onClick={() => step > 1 ? setStep(step - 1) : onClose?.()} style={{
          width: 36, height: 36, borderRadius: 999, background: "var(--surface)",
          border: "1px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center",
        }}>{step > 1 ? <IcBack size={18}/> : <IcClose size={18}/>}</button>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 11, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.05, textTransform: "uppercase" }}>
            {gt(lang, "record")} · Step {step}/4
          </div>
          <div style={{ fontSize: 16, fontWeight: 700, letterSpacing: -0.3 }}>
            {step === 1 ? "What did you do?"
             : step === 2 ? "Speak or type"
             : step === 3 ? "Check details"
             : "Saved"}
          </div>
        </div>
        <Pill tone={persona === "smallholder" ? "voice" : "neutral"} size="sm">
          {enterprise === "crop" ? <IcSprout size={11}/> : <IcChicken size={11}/>}
          <span>{enterprise === "crop" ? "Block A · Maize" : "Pen 3 · Broilers"}</span>
        </Pill>
      </div>

      {/* Step content */}
      <div style={{ flex: 1, overflow: "auto", padding: "8px 16px 24px" }}>
        {step === 1 && (
          <RecordStep1 acts={acts} onPick={onPickActivity}/>
        )}
        {step === 2 && (
          <RecordStep2
            activity={activity} listening={listening} setListening={setListening}
            transcript={transcript} photo={photo} setPhoto={setPhoto}
            onNext={() => setStep(3)}/>
        )}
        {step === 3 && (
          <RecordStep3
            activity={activity} transcript={transcript} photo={photo}
            enterprise={enterprise} isFieldOfficer={isFieldOfficer}
            onSubmit={() => setStep(4)}/>
        )}
        {step === 4 && (
          <RecordStep4 isFieldOfficer={isFieldOfficer} onDone={onClose}/>
        )}
      </div>
    </div>
  );
}

// ─────────── Step 1: pick activity type (picture menu) ───────────
function RecordStep1({ acts, onPick }) {
  return (
    <div>
      <div style={{ fontSize: 12, color: "var(--ink-3)", marginBottom: 12 }}>
        Tap a picture below or hold the mic to speak.
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
        {acts.map(a => (
          <PictureTile
            key={a.id}
            icon={<ActivityIcon name={a.icon} size={26}/>}
            label={a.label}
            onClick={() => onPick(a)}
          />
        ))}
      </div>
      <div style={{ marginTop: 16, display: "flex", alignItems: "center", gap: 8, color: "var(--ink-3)", fontSize: 11 }}>
        <div style={{ flex: 1, height: 0.5, background: "var(--hairline)" }}/>
        OR
        <div style={{ flex: 1, height: 0.5, background: "var(--hairline)" }}/>
      </div>
      <button style={{
        marginTop: 12, width: "100%", padding: 14,
        background: "var(--voice, var(--primary))", color: "#fff",
        border: 0, borderRadius: "var(--r-md)",
        display: "flex", alignItems: "center", justifyContent: "center", gap: 10,
        fontWeight: 600, fontSize: 15,
      }}>
        <IcMic size={20}/> Hold to talk — Gitako will figure it out
      </button>
      <div style={{ marginTop: 18, fontSize: 11, color: "var(--ink-4)", textAlign: "center" }}>
        Voice supports English · Hausa · Yorùbá · Igbo · Pidgin
      </div>
    </div>
  );
}

// ─────────── Step 2: voice + photo + auto-detect ───────────
function RecordStep2({ activity, listening, setListening, transcript, photo, setPhoto, onNext }) {
  return (
    <div>
      <Card pad={16} style={{ background: "var(--surface)", border: "0.5px solid var(--border)" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
          <div style={{
            width: 38, height: 38, borderRadius: 12,
            background: "var(--primary-soft)", color: "var(--primary)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}>
            <ActivityIcon name={activity?.icon} size={22}/>
          </div>
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 0.05, textTransform: "uppercase", color: "var(--ink-3)" }}>Activity</div>
            <div style={{ fontSize: 16, fontWeight: 700, letterSpacing: -0.2 }}>{activity?.label}</div>
          </div>
        </div>
      </Card>

      {/* Mic capture */}
      <div style={{ marginTop: 16 }}>
        <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 8 }}>Speak what happened</div>
        <Card pad={18} style={{
          background: listening ? "var(--voice-soft, var(--primary-soft))" : "var(--surface)",
          border: `1px solid ${listening ? "var(--voice, var(--primary))" : "var(--border)"}`,
          transition: "background .2s, border .2s",
        }}>
          <VoiceWaveform active={listening}/>
          <div style={{ marginTop: 12, minHeight: 48, fontSize: 14, color: "var(--ink-2)", lineHeight: 1.4 }}>
            {transcript || (listening ? "Listening…" : "Tap the mic and speak. We support English, Hausa, Yorùbá, Igbo, and Pidgin.")}
            {listening && transcript && <span style={{ opacity: 0.5 }}>▍</span>}
          </div>
          <div style={{ marginTop: 14, display: "flex", alignItems: "center", justifyContent: "space-between" }}>
            <button onClick={() => setListening(!listening)} style={{
              width: 56, height: 56, borderRadius: 999,
              background: listening ? "var(--bad)" : "var(--voice, var(--primary))",
              color: "#fff", border: 0, display: "flex", alignItems: "center", justifyContent: "center",
              boxShadow: listening
                ? "0 0 0 6px color-mix(in oklch, var(--bad) 22%, transparent), 0 4px 12px oklch(20% 0 0 / 0.18)"
                : "0 4px 12px oklch(20% 0 0 / 0.18)",
              transition: "box-shadow .2s",
            }}>
              {listening ? <IcCheck size={22}/> : <IcMic size={22}/>}
            </button>
            <div style={{ display: "flex", gap: 8 }}>
              <Pill tone="neutral" size="sm" soft><IcGlobe size={11}/>English</Pill>
              <Pill tone="neutral" size="sm" soft><IcKeyboard size={11}/>Type</Pill>
            </div>
          </div>
        </Card>
      </div>

      {/* Photo evidence */}
      <div style={{ marginTop: 16 }}>
        <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 8 }}>Photo evidence (optional)</div>
        {!photo ? (
          <button onClick={() => setPhoto(true)} style={{
            width: "100%", padding: 24, background: "var(--surface)",
            border: "1.5px dashed var(--border)", borderRadius: "var(--r-md)",
            display: "flex", flexDirection: "column", alignItems: "center", gap: 8,
            color: "var(--ink-2)",
          }}>
            <div style={{
              width: 48, height: 48, borderRadius: 12, background: "var(--primary-soft)",
              color: "var(--primary)", display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcCamera size={26}/></div>
            <div style={{ fontSize: 14, fontWeight: 600 }}>Take photo</div>
            <div style={{ fontSize: 11, color: "var(--ink-3)" }}>One tap — auto GPS stamp</div>
          </button>
        ) : (
          <div style={{ display: "flex", gap: 8 }}>
            <PhotoPlaceholder label="urea · 4 bags" style={{ width: 120, height: 120, borderRadius: 12, flexShrink: 0 }}/>
            <div style={{ flex: 1 }}>
              <Card pad={12} sunken>
                <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                  <Dot tone="good" size={6}/>
                  <span style={{ fontSize: 11, fontWeight: 600 }}>GPS stamped</span>
                </div>
                <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 4 }} className="tnum">
                  9.6712° N · 7.9543° E
                </div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Block A · 23m from centre</div>
                <div style={{ marginTop: 8, display: "flex", gap: 6 }}>
                  <Pill tone="primary" size="sm">Retake</Pill>
                  <Pill tone="neutral" size="sm">+ Add</Pill>
                </div>
              </Card>
            </div>
          </div>
        )}
      </div>

      <div style={{ marginTop: 24 }}>
        <Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Continue</Btn>
      </div>
    </div>
  );
}

// ─────────── Step 3: review & confirm (auto-filled from voice) ───────────
function RecordStep3({ activity, transcript, photo, enterprise, isFieldOfficer, onSubmit }) {
  // Demo: parsed fields from the simulated transcript
  const parsed = enterprise === "poultry" ? {
    type: "Mortality",
    count: 2,
    detail: "Limping observed yesterday",
    cost: 0,
    inventory: null,
  } : {
    type: "Fertilizer · Top dressing",
    count: 3,
    detail: "Bags of NPK 20-10-10",
    cost: 92_000,
    inventory: { item: "NPK 20-10-10", qty: 3, unit: "bags", remaining: 9 },
  };

  return (
    <div>
      <Card pad={0} style={{ overflow: "hidden" }}>
        <div style={{ padding: "14px 16px", display: "flex", alignItems: "center", gap: 10, borderBottom: "0.5px solid var(--hairline)" }}>
          <Pill tone="good" size="sm" soft><IcCheck size={11}/>Voice understood</Pill>
          <span style={{ fontSize: 11, color: "var(--ink-3)" }}>Tap any field to edit</span>
        </div>

        <Field label="Activity" value={parsed.type} icon={<ActivityIcon name={activity?.icon} size={18}/>} />
        <Field label="Enterprise" value={enterprise === "crop" ? "Block A · Maize" : "Pen 3 · Broilers · Batch 17"} />
        <Field label="Date · time" value="Tue, May 19 · 08:12"/>
        {parsed.inventory ? (
          <Field label="Inputs used"
            value={`${parsed.inventory.qty} ${parsed.inventory.unit} · ${parsed.inventory.item}`}
            sub={`Stock will drop to ${parsed.inventory.remaining} bags`}
            tag={<Pill tone="good" size="sm" soft><IcBag size={10}/>From stores</Pill>}
          />
        ) : (
          <Field label="Count / outcome" value={`${parsed.count} birds — ${parsed.detail.toLowerCase()}`} />
        )}
        <Field label="Cost" value={parsed.cost ? NGN(parsed.cost) : "No cash spent"} mono
               sub={parsed.cost ? "Auto-calculated from inventory" : undefined}/>
        <Field label="Done by" value="Sani Hassan (field staff)"
               tag={<Avatar name="Sani Hassan" size={22}/>}/>
        <Field label="Evidence" value={photo ? "1 photo · GPS stamped" : "No photo"}
               tag={photo ? <PhotoPlaceholder label="photo" style={{ width: 30, height: 30, borderRadius: 6 }}/> : null}/>
        <Field label="Notes" value={transcript || "—"} multiline last/>
      </Card>

      {isFieldOfficer && (
        <Card pad={12} style={{ marginTop: 12, background: "var(--info-soft, var(--primary-soft))", border: "0.5px solid color-mix(in oklch, var(--primary) 30%, transparent)" }}>
          <div style={{ display: "flex", gap: 10 }}>
            <div style={{
              width: 28, height: 28, borderRadius: 8,
              background: "var(--primary)", color: "var(--primary-ink)",
              display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
            }}><IcCheckShield size={16}/></div>
            <div style={{ fontSize: 12, color: "var(--ink-2)", lineHeight: 1.4 }}>
              <b>Supervisor approval needed.</b> Lekan (your manager) will review this record before it counts in the ledger.
            </div>
          </div>
        </Card>
      )}

      <div style={{ marginTop: 16 }}>
        <Btn full size="lg" onClick={onSubmit} icon={<IcCheck size={18}/>}>
          {isFieldOfficer ? "Submit for approval" : "Save record"}
        </Btn>
        <div style={{ marginTop: 8, textAlign: "center", fontSize: 11, color: "var(--ink-3)" }}>
          Saves on this phone first. Sync happens automatically.
        </div>
      </div>
    </div>
  );
}

// ─────────── Step 4: success ───────────
function RecordStep4({ isFieldOfficer, onDone }) {
  return (
    <div style={{ paddingTop: 40, textAlign: "center" }}>
      <div style={{
        width: 96, height: 96, borderRadius: 999, margin: "0 auto",
        background: "var(--good-soft)", color: "var(--good)",
        display: "flex", alignItems: "center", justifyContent: "center",
        boxShadow: "0 0 0 8px color-mix(in oklch, var(--good) 8%, transparent)",
      }}>
        <IcCheck size={48} stroke={2.4}/>
      </div>
      <div style={{ marginTop: 22, fontFamily: "var(--font-serif)", fontSize: 30, letterSpacing: -0.6 }}>
        Saved on this phone
      </div>
      <div style={{ marginTop: 4, fontSize: 13, color: "var(--ink-3)", maxWidth: 280, margin: "8px auto 0" }}>
        {isFieldOfficer
          ? "Lekan will see this within minutes when the phone reconnects."
          : "Will sync automatically when you're online. Inventory updated too."}
      </div>

      <Card pad={14} style={{ marginTop: 22, textAlign: "left" }}>
        <div style={{ fontSize: 12, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase" }}>
          Smart suggestions
        </div>
        <div style={{ marginTop: 8, display: "grid", gap: 8 }}>
          <SuggestionRow icon={<IcChicken size={16}/>} title="Schedule next weighing"
            sub="Last weighed 4 days ago — broilers gain best with weekly checks."/>
          <SuggestionRow icon={<IcBag size={16}/>} title="Reorder urea"
            sub="Stock dropped to 3 bags. You usually need 6 more this season."/>
        </div>
      </Card>

      <div style={{ marginTop: 18, display: "grid", gap: 8 }}>
        <Btn full size="lg" tone="primary" onClick={onDone}>Done</Btn>
        <Btn full size="md" tone="ghost">Record another</Btn>
      </div>
    </div>
  );
}

function SuggestionRow({ icon, title, sub }) {
  return (
    <div style={{ display: "flex", gap: 10, alignItems: "flex-start" }}>
      <div style={{
        width: 30, height: 30, borderRadius: 8,
        background: "var(--primary-soft)", color: "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 13, fontWeight: 600 }}>{title}</div>
        <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{sub}</div>
      </div>
      <IcChev dir="right" size={14}/>
    </div>
  );
}

// Field row used in the review step
function Field({ label, value, sub, icon, tag, mono, multiline, last }) {
  return (
    <div style={{
      padding: "12px 16px", display: "flex", alignItems: "flex-start", gap: 10,
      borderBottom: last ? 0 : "0.5px solid var(--hairline)",
    }}>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 10.5, fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase", color: "var(--ink-3)" }}>{label}</div>
        <div style={{
          marginTop: 4, fontSize: 14, color: "var(--ink)", fontWeight: 500,
          fontFamily: mono ? "var(--font-mono)" : "inherit",
          letterSpacing: mono ? 0 : -0.15,
          lineHeight: 1.35,
        }} className={mono ? "tnum" : ""}>{value}</div>
        {sub && <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{sub}</div>}
      </div>
      {tag}
      {!tag && <IcChev dir="right" size={14} color="var(--ink-4)"/>}
    </div>
  );
}

Object.assign(window, { RecordScreen });
