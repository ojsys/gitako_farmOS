// mobile-onboarding.jsx — Full onboarding flow:
// splash → welcome → language → auth → phone → OTP → persona →
// farm intro → details → location → size → enterprises → KYC → staff → done.

const { useState: useStateOnb, useEffect: useEffectOnb } = React;

// ─────────── Inject onboarding-specific keyframes once ───────────
if (typeof document !== "undefined" && !document.getElementById("gitako-onb-anim")) {
  const s = document.createElement("style");
  s.id = "gitako-onb-anim";
  s.textContent = `
    @keyframes gitako-splash-in {
      0%   { transform: scale(0.6); opacity: 0; }
      40%  { transform: scale(1.06); opacity: 1; }
      75%  { transform: scale(1); opacity: 1; }
      100% { transform: scale(1); opacity: 1; }
    }
    @keyframes gitako-leaf-bob {
      0%, 100% { transform: translateY(0) rotate(-2deg); }
      50%      { transform: translateY(-2px) rotate(2deg); }
    }
    @keyframes gitako-tag-rise {
      0%   { transform: translateY(8px); opacity: 0; }
      100% { transform: translateY(0);   opacity: 1; }
    }
    @keyframes gitako-pulse {
      0%, 100% { transform: scale(1); opacity: 0.6; }
      50%      { transform: scale(1.6); opacity: 0; }
    }
    @keyframes gitako-check {
      0%   { stroke-dashoffset: 60; }
      100% { stroke-dashoffset: 0; }
    }
    @keyframes gitako-grow {
      0% { transform: scale(0); opacity: 0; }
      80% { transform: scale(1.1); opacity: 1; }
      100% { transform: scale(1); opacity: 1; }
    }
    @keyframes gitako-blink { 50% { opacity: 0; } }
    .onb-cursor { animation: gitako-blink 1.1s steps(1) infinite; }
  `;
  document.head.appendChild(s);
}

// ─────────── Reusable onboarding chrome ───────────
function OnbProgress({ step, total, label }) {
  return (
    <div style={{ padding: "56px 18px 0" }}>
      <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", marginBottom: 10 }}>
        <GitakoLogo size={18}/>
        <span style={{ fontSize: 11, color: "var(--ink-3)", fontWeight: 600, letterSpacing: 0.04, textTransform: "uppercase" }}>
          Step {step} of {total}
        </span>
      </div>
      <div style={{ display: "flex", gap: 4 }}>
        {Array.from({ length: total }).map((_, i) => (
          <div key={i} style={{
            flex: 1, height: 3, borderRadius: 999,
            background: i < step ? "var(--primary)" : "var(--surface-sunk)",
          }}/>
        ))}
      </div>
      {label && (
        <div style={{ marginTop: 14 }}>
          <Pill tone="primary" size="sm" soft>{label}</Pill>
        </div>
      )}
    </div>
  );
}

function OnbHero({ kicker, title, sub }) {
  return (
    <div style={{ padding: "18px 18px 0" }}>
      {kicker && <Pill tone="primary" soft size="sm">{kicker}</Pill>}
      <div style={{
        marginTop: 12, fontFamily: "var(--font-serif)", fontSize: 30,
        lineHeight: 1.08, letterSpacing: -0.6, textWrap: "balance",
      }}>{title}</div>
      {sub && <div style={{ marginTop: 8, fontSize: 13.5, color: "var(--ink-3)", lineHeight: 1.5 }}>{sub}</div>}
    </div>
  );
}

function OnbFooter({ children, hint }) {
  return (
    <div style={{
      position: "absolute", left: 0, right: 0, bottom: 0,
      padding: "16px 18px 36px",
      background: "linear-gradient(180deg, color-mix(in oklch, var(--bg) 0%, transparent) 0%, var(--bg) 32%)",
    }}>
      {children}
      {hint && (
        <div style={{ marginTop: 10, textAlign: "center", fontSize: 11, color: "var(--ink-3)" }}>{hint}</div>
      )}
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 1 — Splash (animated logo + tagline rise)
// ═══════════════════════════════════════════════════════════
function SplashOnb() {
  return (
    <div style={{
      position: "absolute", inset: 0,
      background: "linear-gradient(180deg, var(--surface) 0%, var(--primary-soft) 100%)",
      display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center",
      gap: 18,
    }}>
      {/* Concentric pulse rings */}
      <div style={{ position: "relative", width: 260, height: 120, display: "flex", alignItems: "center", justifyContent: "center" }}>
        <div style={{
          position: "absolute", inset: "30% 35%", borderRadius: 999,
          background: "var(--primary)", opacity: 0.12,
          animation: "gitako-pulse 2.2s ease-out infinite",
        }}/>
        <div style={{
          position: "absolute", inset: "30% 35%", borderRadius: 999,
          background: "var(--primary)", opacity: 0.10,
          animation: "gitako-pulse 2.2s ease-out infinite",
          animationDelay: "0.8s",
        }}/>
        <img src="assets/gitako-logo.png" alt="Gitako"
             style={{ position: "relative", height: 70, width: "auto" }}/>
      </div>
      <div style={{
        fontSize: 13, color: "var(--ink-2)", fontWeight: 500, letterSpacing: 0.02,
        textAlign: "center", maxWidth: 280,
      }}>
        The farm OS for African farms
      </div>

      {/* Bottom version + loading dots */}
      <div style={{
        position: "absolute", left: 0, right: 0, bottom: 56,
        textAlign: "center", color: "var(--ink-3)", fontSize: 10.5,
      }}>
        <div style={{ display: "inline-flex", gap: 4, marginBottom: 8 }}>
          {[0, 1, 2].map(i => (
            <span key={i} style={{
              width: 5, height: 5, borderRadius: 999, background: "var(--primary)",
              opacity: 0.4,
              animation: `gitako-pulse 1.4s ease-in-out infinite`,
              animationDelay: `${i * 0.18}s`,
            }}/>
          ))}
        </div>
        <div style={{ letterSpacing: 0.06, textTransform: "uppercase", fontWeight: 600 }}>v1.0 · 2026</div>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 2 — Welcome carousel (3 slides)
// ═══════════════════════════════════════════════════════════
function WelcomeOnb({ onNext, onSkip }) {
  const [slide, setSlide] = useStateOnb(0);
  const slides = [
    {
      kicker: "Welcome",
      title: "Run your whole farm from your phone.",
      sub: "Plan a season, do the work, record what happened, see how it went — one loop, every enterprise.",
      art: <ArtFarm/>,
    },
    {
      kicker: "Speak don't type",
      title: "Voice. Pictures. One-tap photos.",
      sub: "Say what you did in English, Hausa, Yorùbá, Igbo, or Pidgin. We'll figure out the rest.",
      art: <ArtVoice/>,
    },
    {
      kicker: "Offline-first",
      title: "Works without internet. Always.",
      sub: "Record activities for 7 days with no signal. Everything syncs the moment you're back online.",
      art: <ArtOffline/>,
    },
  ];
  const s = slides[slide];
  const isLast = slide === slides.length - 1;
  return (
    <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column" }}>
      <div style={{ padding: "56px 18px 0", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
        <GitakoLogo size={18}/>
        <button onClick={onSkip} style={{ background: "transparent", border: 0, color: "var(--ink-3)", fontSize: 12, fontWeight: 600 }}>Skip</button>
      </div>

      {/* Art region */}
      <div style={{ flex: "1 1 0", display: "flex", alignItems: "center", justifyContent: "center", padding: "20px 18px" }}>
        <div key={slide} style={{ width: "100%" }}>
          {s.art}
        </div>
      </div>

      {/* Copy + dots */}
      <div style={{ padding: "0 18px 168px" }}>
        <Pill tone="primary" size="sm" soft>{s.kicker}</Pill>
        <div key={slide + "t"} style={{
          marginTop: 12, fontFamily: "var(--font-serif)", fontSize: 30,
          lineHeight: 1.08, letterSpacing: -0.6, textWrap: "balance",
        }}>{s.title}</div>
        <div style={{ marginTop: 8, fontSize: 13.5, color: "var(--ink-3)", lineHeight: 1.5 }}>{s.sub}</div>
        <div style={{ marginTop: 18, display: "flex", gap: 6 }}>
          {slides.map((_, i) => (
            <button key={i} onClick={() => setSlide(i)} style={{
              width: i === slide ? 22 : 7, height: 7, borderRadius: 999, border: 0,
              background: i === slide ? "var(--primary)" : "var(--surface-sunk)",
              transition: "width .2s, background .2s",
            }}/>
          ))}
        </div>
      </div>

      <OnbFooter>
        <Btn full size="lg" onClick={isLast ? onNext : () => setSlide(slide + 1)}
             icon={<IcChev dir="right" size={18}/>}>
          {isLast ? "Get started" : "Continue"}
        </Btn>
      </OnbFooter>
    </div>
  );
}

// — Welcome carousel art —
function ArtFarm() {
  return (
    <div style={{
      width: "100%", aspectRatio: "1.15", maxHeight: 340, borderRadius: 24, position: "relative",
      background: "linear-gradient(160deg, var(--good-soft) 0%, var(--primary-soft) 70%, var(--accent-soft) 100%)",
      overflow: "hidden", boxShadow: "var(--shadow-2)",
    }}>
      <svg width="100%" height="100%" viewBox="0 0 360 320" style={{ position: "absolute", inset: 0 }}>
        {/* Sky horizon */}
        <rect width="360" height="140" fill="var(--surface)" opacity="0.4"/>
        <circle cx="290" cy="70" r="26" fill="var(--accent)" opacity="0.7"/>
        {/* Field rows */}
        {Array.from({ length: 14 }).map((_, i) => (
          <path key={i}
            d={`M0 ${160 + i * 11} Q180 ${152 + i * 11} 360 ${165 + i * 11}`}
            stroke="var(--good)" strokeWidth="1.3" strokeOpacity={0.18 + i * 0.04} fill="none"/>
        ))}
        {/* Plant tufts */}
        {[[60, 180], [110, 200], [160, 220], [220, 195], [280, 230], [330, 250], [40, 240], [200, 270], [100, 280], [260, 290]].map(([x, y], i) => (
          <g key={i} transform={`translate(${x}, ${y})`}>
            <path d="M0 0 Q-4 -8 -2 -14 Q2 -10 0 0" fill="var(--primary)" opacity="0.8"/>
            <path d="M0 0 Q4 -8 2 -14 Q-2 -10 0 0" fill="var(--primary-2)" opacity="0.85"/>
          </g>
        ))}
        {/* Floating phone */}
        <g transform="translate(118, 70)">
          <rect x="0" y="0" width="124" height="160" rx="16" fill="var(--surface)" stroke="var(--ink-2)" strokeWidth="0.8" opacity="0.95"/>
          <rect x="10" y="14" width="104" height="8" rx="2" fill="var(--primary)" opacity="0.85"/>
          <rect x="10" y="28" width="70" height="6" rx="2" fill="var(--ink-3)" opacity="0.4"/>
          <rect x="10" y="46" width="104" height="40" rx="6" fill="var(--good-soft)"/>
          <rect x="10" y="92" width="104" height="14" rx="3" fill="var(--surface-sunk)"/>
          <rect x="10" y="110" width="104" height="14" rx="3" fill="var(--surface-sunk)"/>
          <circle cx="98" cy="142" r="14" fill="var(--primary)"/>
          <path d="M93 142l4 4 8-8" stroke="#fff" strokeWidth="1.5" fill="none" strokeLinecap="round"/>
        </g>
      </svg>
    </div>
  );
}

function ArtVoice() {
  return (
    <div style={{
      width: "100%", aspectRatio: "1.15", maxHeight: 340, borderRadius: 24, position: "relative",
      background: "linear-gradient(160deg, var(--voice-soft, var(--primary-soft)) 0%, var(--accent-soft) 100%)",
      overflow: "hidden", boxShadow: "var(--shadow-2)",
      display: "flex", alignItems: "center", justifyContent: "center",
    }}>
      <div style={{
        position: "absolute", inset: 0,
        background: "radial-gradient(circle at 50% 55%, color-mix(in oklch, var(--voice, var(--primary)) 25%, transparent) 0%, transparent 60%)",
      }}/>
      <div style={{ position: "relative", textAlign: "center", padding: 30 }}>
        {/* Big mic */}
        <div style={{
          position: "relative", margin: "0 auto", width: 96, height: 96, borderRadius: 999,
          background: "var(--voice, var(--primary))", color: "#fff",
          display: "flex", alignItems: "center", justifyContent: "center",
          boxShadow: "0 12px 40px color-mix(in oklch, var(--voice, var(--primary)) 50%, transparent)",
        }}>
          <IcMic size={44} stroke={2}/>
          {[0, 1, 2].map(i => (
            <span key={i} style={{
              position: "absolute", inset: -10 - i * 8, borderRadius: 999,
              border: "2px solid var(--voice, var(--primary))", opacity: 0,
              animation: "gitako-pulse 2s ease-out infinite",
              animationDelay: `${i * 0.4}s`,
            }}/>
          ))}
        </div>
        <div style={{ marginTop: 22, display: "flex", gap: 6, justifyContent: "center", flexWrap: "wrap" }}>
          {["English", "Hausa", "Yorùbá", "Igbo", "Pidgin"].map(l => (
            <Pill key={l} tone="neutral" size="sm">{l}</Pill>
          ))}
        </div>
        <div style={{ marginTop: 18 }}>
          <VoiceWaveform active bars={28}/>
        </div>
      </div>
    </div>
  );
}

function ArtOffline() {
  return (
    <div style={{
      width: "100%", aspectRatio: "1.15", maxHeight: 340, borderRadius: 24, position: "relative",
      background: "linear-gradient(160deg, var(--warn-soft) 0%, var(--good-soft) 100%)",
      overflow: "hidden", boxShadow: "var(--shadow-2)", padding: 20,
    }}>
      <div style={{ display: "grid", gap: 8, marginTop: 6 }}>
        {[
          { i: "🌽", label: "Top-dress · Block A", t: "08:12", on: true },
          { i: "🐔", label: "Feed 120 kg · Pen 3", t: "06:32", on: true },
          { i: "💉", label: "Vaccinate · Day 18",  t: "Yesterday", on: false },
          { i: "📷", label: "Photo · scouting",    t: "Yesterday", on: false },
          { i: "🛒", label: "Sale · 12 bags",       t: "Sat",       on: false },
        ].map((r, i) => (
          <div key={i} style={{
            background: "var(--surface)", borderRadius: 12, padding: "10px 12px",
            display: "flex", alignItems: "center", gap: 10, boxShadow: "var(--shadow-1)",
            transform: `translateY(${i * 2}px) rotate(${(i % 2 === 0 ? -1 : 1) * 0.5}deg)`,
          }}>
            <div style={{
              width: 28, height: 28, borderRadius: 8, background: "var(--surface-sunk)",
              display: "flex", alignItems: "center", justifyContent: "center", fontSize: 16,
            }}>{r.i}</div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 12, fontWeight: 600 }}>{r.label}</div>
              <div style={{ fontSize: 10, color: "var(--ink-3)" }}>{r.t}</div>
            </div>
            {r.on
              ? <Pill tone="good" size="sm"><IcCheck size={9}/>Saved</Pill>
              : <Pill tone="warn" size="sm"><IcWifiOff size={9}/>Pending</Pill>}
          </div>
        ))}
      </div>
      {/* Offline ribbon */}
      <div style={{
        position: "absolute", left: 14, right: 14, top: 14,
        padding: "6px 12px", background: "var(--warn)",
        color: "#fff", borderRadius: 999, fontSize: 11, fontWeight: 700,
        display: "flex", alignItems: "center", gap: 6, boxShadow: "var(--shadow-2)",
      }}>
        <IcWifiOff size={12}/>Offline · 3 saved here · syncs later
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 3 — Language picker
// ═══════════════════════════════════════════════════════════
function LanguageOnb({ onNext, onBack, lang, setLang }) {
  const languages = [
    { code: "en",  name: "English",  native: "English",  speakers: "Default" },
    { code: "ha",  name: "Hausa",    native: "Hausa",    speakers: "≈ 50m speakers" },
    { code: "yo",  name: "Yorùbá",   native: "Yorùbá",   speakers: "≈ 45m speakers" },
    { code: "ig",  name: "Igbo",     native: "Asụsụ Igbo", speakers: "≈ 30m speakers" },
    { code: "pcm", name: "Pidgin",   native: "Naija",     speakers: "Widely spoken" },
  ];
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={1} total={6} label="Get started"/>
      <OnbHero title="Which language do you use?"
               sub="You can change this any time. Voice recognition works in all five."/>

      <div style={{ padding: "20px 18px 168px" }}>
        <div style={{ display: "grid", gap: 8 }}>
          {languages.map(l => {
            const active = lang === l.code;
            return (
              <button key={l.code} onClick={() => setLang(l.code)} style={{
                padding: "14px 16px",
                background: active ? "var(--primary-soft)" : "var(--surface)",
                border: `1px solid ${active ? "var(--primary)" : "var(--border)"}`,
                borderRadius: "var(--r-md)",
                display: "flex", alignItems: "center", gap: 12, textAlign: "left",
                cursor: "pointer",
              }}>
                <div style={{
                  width: 40, height: 40, borderRadius: 10,
                  background: active ? "var(--primary)" : "var(--surface-sunk)",
                  color: active ? "var(--primary-ink)" : "var(--ink-2)",
                  display: "flex", alignItems: "center", justifyContent: "center",
                  fontFamily: "var(--font-serif)", fontSize: 16, fontWeight: 700,
                }}>{l.code.slice(0, 2).toUpperCase()}</div>
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 15, fontWeight: 700 }}>{l.name}</div>
                  <div style={{ fontSize: 11.5, color: "var(--ink-3)" }}>{l.native} · {l.speakers}</div>
                </div>
                <div style={{
                  width: 22, height: 22, borderRadius: 999,
                  border: `2px solid ${active ? "var(--primary)" : "var(--border)"}`,
                  background: active ? "var(--primary)" : "transparent",
                  display: "flex", alignItems: "center", justifyContent: "center",
                }}>{active && <IcCheck size={12} color="#fff"/>}</div>
              </button>
            );
          })}
        </div>
      </div>
      <OnbFooter><Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Continue</Btn></OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 4 — Sign up / Log in chooser
// ═══════════════════════════════════════════════════════════
function AuthChooserOnb({ onSignup, onLogin }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <div style={{ padding: "56px 18px 0", display: "flex", justifyContent: "center" }}>
        <GitakoLogo size={28}/>
      </div>
      <OnbHero title="One account. Every farm you own or run."
               sub="Phone-number first. No passwords to forget."/>

      <div style={{ padding: "24px 18px 168px", display: "grid", gap: 10 }}>
        <button onClick={onSignup} style={{
          padding: 18, background: "var(--primary)", color: "var(--primary-ink)",
          border: 0, borderRadius: "var(--r-md)", textAlign: "left",
          display: "flex", alignItems: "center", gap: 14,
          boxShadow: "var(--shadow-2)",
        }}>
          <div style={{
            width: 44, height: 44, borderRadius: 12,
            background: "color-mix(in oklch, #fff 18%, transparent)", color: "var(--primary-ink)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcSprout size={24}/></div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 15, fontWeight: 700 }}>I'm new to Gitako</div>
            <div style={{ fontSize: 12, opacity: 0.85, marginTop: 2 }}>Create an account, set up my farm</div>
          </div>
          <IcChev dir="right" size={18}/>
        </button>

        <button onClick={onLogin} style={{
          padding: 18, background: "var(--surface)", color: "var(--ink)",
          border: "1px solid var(--border)", borderRadius: "var(--r-md)", textAlign: "left",
          display: "flex", alignItems: "center", gap: 14,
        }}>
          <div style={{
            width: 44, height: 44, borderRadius: 12,
            background: "var(--surface-sunk)", color: "var(--ink-2)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcUser size={24}/></div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 15, fontWeight: 700 }}>I already have an account</div>
            <div style={{ fontSize: 12, color: "var(--ink-3)", marginTop: 2 }}>Log in with my phone number</div>
          </div>
          <IcChev dir="right" size={18}/>
        </button>

        {/* Co-op invite path */}
        <div style={{
          marginTop: 14, padding: 12, background: "var(--surface-sunk)",
          borderRadius: 12, display: "flex", gap: 10, alignItems: "center",
        }}>
          <div style={{
            width: 32, height: 32, borderRadius: 8, background: "var(--accent-soft)",
            color: "var(--accent-ink)", display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcTeam size={18}/></div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 12.5, fontWeight: 600 }}>Joining a co-op?</div>
            <div style={{ fontSize: 11, color: "var(--ink-3)" }}>Use the invite code from your field officer</div>
          </div>
          <IcChev dir="right" size={14}/>
        </div>
      </div>

      <OnbFooter hint="By continuing you agree to Gitako's terms and privacy notice.">
        <div style={{ display: "flex", gap: 8, alignItems: "center", justifyContent: "center" }}>
          <Pill tone="neutral" size="sm" soft><IcCheckShield size={11}/>Secured by OTP</Pill>
          <Pill tone="neutral" size="sm" soft><IcGlobe size={11}/>Nigeria</Pill>
        </div>
      </OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 5 — Phone number entry
// ═══════════════════════════════════════════════════════════
function PhoneOnb({ onNext, onBack, mode = "signup", phone, setPhone }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <div style={{ padding: "56px 14px 0", display: "flex", alignItems: "center", gap: 8 }}>
        <button onClick={onBack} style={{
          width: 36, height: 36, borderRadius: 999, background: "var(--surface)",
          border: "1px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center",
        }}><IcBack size={18}/></button>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>
            {mode === "login" ? "Log in" : "Sign up"} · Step 1 of 2
          </div>
          <div style={{ fontSize: 16, fontWeight: 700, letterSpacing: -0.2 }}>Your phone number</div>
        </div>
      </div>

      <OnbHero title={mode === "login" ? "Welcome back." : "Let's start with your number."}
               sub={mode === "login"
                 ? "We'll text you a 6-digit code to log in. No password needed."
                 : "We'll text you a 6-digit code. This becomes your Gitako ID."}/>

      <div style={{ padding: "24px 18px 168px" }}>
        {/* Phone input — country code + number */}
        <div style={{
          display: "flex", alignItems: "center", gap: 10,
          padding: "16px 16px", background: "var(--surface)",
          border: "1.5px solid var(--primary)", borderRadius: "var(--r-md)",
          boxShadow: "0 0 0 4px color-mix(in oklch, var(--primary) 12%, transparent)",
        }}>
          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <div style={{ width: 24, height: 16, borderRadius: 2, background: "linear-gradient(to right, #008753 33%, #fff 33% 66%, #008753 66%)", border: "0.5px solid var(--border)" }}/>
            <span className="tnum" style={{ fontSize: 18, fontWeight: 700, letterSpacing: -0.2 }}>+234</span>
            <IcChev dir="down" size={12} color="var(--ink-3)"/>
          </div>
          <div style={{ width: 1, height: 22, background: "var(--hairline)" }}/>
          <div style={{ flex: 1, position: "relative" }}>
            <span className="tnum" style={{
              fontSize: 20, fontWeight: 600, letterSpacing: 0.5, color: "var(--ink)",
              fontFamily: "var(--font-mono)",
            }}>{phone || "806 123 4567"}</span>
            {!phone && <span className="onb-cursor" style={{
              position: "absolute", left: 0, top: 0, width: 1.5, height: 22, background: "var(--primary)",
            }}/>}
          </div>
        </div>

        <div style={{ marginTop: 8, fontSize: 11, color: "var(--ink-3)", display: "flex", alignItems: "center", gap: 6 }}>
          <IcInfo size={11}/> Use the number that gets WhatsApp — codes can come there too.
        </div>

        {/* Saved devices (login mode) */}
        {mode === "login" && (
          <Card pad={12} style={{ marginTop: 20 }}>
            <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 8 }}>
              Quick log in
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: 10, padding: "8px 0" }}>
              <Avatar name="Musa Abubakar" size={36}/>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 13, fontWeight: 600 }}>Musa Abubakar</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }} className="tnum">+234 806 ••• 4567</div>
              </div>
              <Pill tone="primary" size="sm">Use</Pill>
            </div>
          </Card>
        )}

        {/* Number pad (mock) */}
        <Card pad={10} style={{ marginTop: 22, background: "var(--surface-sunk)" }}>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 6 }}>
            {[1, 2, 3, 4, 5, 6, 7, 8, 9, "", 0, "⌫"].map((n, i) => (
              <div key={i} style={{
                background: n === "" ? "transparent" : "var(--surface)",
                borderRadius: 10, padding: "12px 0", textAlign: "center",
                fontFamily: "var(--font-mono)", fontSize: 20, fontWeight: 600,
                color: typeof n === "number" ? "var(--ink)" : "var(--ink-3)",
                boxShadow: n === "" ? "none" : "var(--shadow-1)",
              }}>{n}</div>
            ))}
          </div>
        </Card>
      </div>

      <OnbFooter hint="Standard SMS rates may apply">
        <Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Send code</Btn>
      </OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 6 — OTP verification
// ═══════════════════════════════════════════════════════════
function OtpOnb({ onNext, onBack, mode = "signup", filled = 4 }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <div style={{ padding: "56px 14px 0", display: "flex", alignItems: "center", gap: 8 }}>
        <button onClick={onBack} style={{
          width: 36, height: 36, borderRadius: 999, background: "var(--surface)",
          border: "1px solid var(--border)", display: "flex", alignItems: "center", justifyContent: "center",
        }}><IcBack size={18}/></button>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase" }}>
            {mode === "login" ? "Log in" : "Sign up"} · Step 2 of 2
          </div>
          <div style={{ fontSize: 16, fontWeight: 700, letterSpacing: -0.2 }}>Verify your phone</div>
        </div>
      </div>

      <OnbHero title="Enter the 6-digit code."
               sub={<span>We just sent it to <b className="tnum">+234 806 123 4567</b>. <span style={{ color: "var(--primary)", fontWeight: 600 }}>Change number</span></span>}/>

      <div style={{ padding: "30px 18px 168px" }}>
        {/* 6 digit boxes */}
        <div style={{ display: "flex", gap: 8, justifyContent: "space-between" }}>
          {[3, 8, 4, 2, "", ""].map((d, i) => (
            <div key={i} style={{
              width: 48, height: 60, borderRadius: 12,
              background: "var(--surface)",
              border: `1.5px solid ${i < filled ? "var(--primary)" : i === filled ? "var(--primary)" : "var(--border)"}`,
              boxShadow: i === filled ? "0 0 0 4px color-mix(in oklch, var(--primary) 12%, transparent)" : "none",
              display: "flex", alignItems: "center", justifyContent: "center",
              fontFamily: "var(--font-mono)", fontSize: 26, fontWeight: 700,
              color: "var(--ink)", position: "relative",
            }}>
              {d}
              {i === filled && d === "" && <span className="onb-cursor" style={{
                position: "absolute", width: 2, height: 28, background: "var(--primary)",
              }}/>}
            </div>
          ))}
        </div>

        {/* SMS message preview */}
        <Card pad={14} style={{ marginTop: 28, background: "var(--surface-sunk)" }}>
          <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.05, textTransform: "uppercase", marginBottom: 8 }}>
            From SMS · GITAKO
          </div>
          <div style={{ fontSize: 13, lineHeight: 1.5, color: "var(--ink-2)" }}>
            Your Gitako code is <b className="tnum">384203</b>. Do not share with anyone. It expires in 10 minutes.
          </div>
        </Card>

        <div style={{ marginTop: 18, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <span style={{ fontSize: 12, color: "var(--ink-3)" }}>Didn't get it?</span>
          <button style={{ background: "transparent", border: 0, color: "var(--ink-3)", fontSize: 12, fontWeight: 600 }}>
            Resend in <span className="tnum">0:42</span>
          </button>
        </div>
        <div style={{ marginTop: 8 }}>
          <Btn tone="ghost" size="sm" icon={<IcWhatsApp size={14}/>} style={{ color: "var(--good)" }}>
            Get code on WhatsApp instead
          </Btn>
        </div>
      </div>

      <OnbFooter>
        <Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Verify · {filled}/6</Btn>
      </OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 7 — Persona / account type
// ═══════════════════════════════════════════════════════════
function PersonaOnb({ onNext, onBack, persona, setPersona }) {
  const personas = [
    { id: "smallholder",  icon: <IcSprout size={26}/>,       title: "I farm my own land",
      sub: "Crop, poultry, mixed — any size, including small.", tone: "good" },
    { id: "commercial",   icon: <IcLayers size={26}/>,       title: "I run a commercial farm",
      sub: "Multi-block, multi-flock. I have staff.", tone: "primary" },
    { id: "fieldofficer", icon: <IcCheckShield size={26}/>,  title: "I'm a field officer or supervisor",
      sub: "I visit and record activities for many farmers.", tone: "accent" },
    { id: "coop",         icon: <IcTeam size={26}/>,         title: "I run a cooperative or scheme",
      sub: "I manage a roster of farmers, push protocols.", tone: "voice" },
  ];
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={2} total={6} label="About you"/>
      <OnbHero title="How will you use Gitako?"
               sub="We'll tune the home screen, defaults, and language to match. You can change this later."/>

      <div style={{ padding: "20px 18px 168px", display: "grid", gap: 8 }}>
        {personas.map(p => {
          const active = persona === p.id;
          const palette = {
            good:    { bg: "var(--good-soft)", fg: "var(--good)" },
            primary: { bg: "var(--primary-soft)", fg: "var(--primary)" },
            accent:  { bg: "var(--accent-soft)", fg: "var(--accent-ink)" },
            voice:   { bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))" },
          }[p.tone] || { bg: "var(--surface-sunk)", fg: "var(--ink)" };
          return (
            <button key={p.id} onClick={() => setPersona(p.id)} style={{
              padding: 14, textAlign: "left", display: "flex", gap: 12, alignItems: "center",
              background: active ? palette.bg : "var(--surface)",
              border: `1.5px solid ${active ? palette.fg : "var(--border)"}`,
              borderRadius: "var(--r-md)",
              boxShadow: active ? `0 0 0 4px color-mix(in oklch, ${palette.fg} 12%, transparent)` : "var(--shadow-1)",
              cursor: "pointer", transition: "box-shadow .15s, background .15s, border .15s",
            }}>
              <div style={{
                width: 48, height: 48, borderRadius: 12, flexShrink: 0,
                background: palette.fg, color: "#fff",
                display: "flex", alignItems: "center", justifyContent: "center",
              }}>{p.icon}</div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 700, letterSpacing: -0.15 }}>{p.title}</div>
                <div style={{ fontSize: 11.5, color: "var(--ink-3)", marginTop: 2 }}>{p.sub}</div>
              </div>
              <div style={{
                width: 22, height: 22, borderRadius: 999,
                border: `2px solid ${active ? palette.fg : "var(--border)"}`,
                background: active ? palette.fg : "transparent",
                display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
              }}>{active && <IcCheck size={12} color="#fff"/>}</div>
            </button>
          );
        })}
      </div>
      <OnbFooter><Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Continue</Btn></OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 8 — Farm details (name + ownership)
// ═══════════════════════════════════════════════════════════
function FarmDetailsOnb({ onNext, onBack }) {
  const [name, setName] = useStateOnb("Musa's Farm");
  const [ownership, setOwn] = useStateOnb("owned");
  const ownTypes = [
    { id: "owned",    label: "Owned",    sub: "I own the land" },
    { id: "leased",   label: "Leased",   sub: "Rented or shared" },
    { id: "family",   label: "Family",   sub: "Inherited / collective" },
    { id: "scheme",   label: "Scheme",   sub: "Out-grower / contract" },
  ];
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={3} total={6} label="Your farm"/>
      <OnbHero title="What do you call this farm?"
               sub="Pick something you'll recognize. You can add more farms later."/>

      <div style={{ padding: "20px 18px 168px" }}>
        {/* Name field */}
        <div style={{ position: "relative" }}>
          <div style={{
            padding: "16px 16px", background: "var(--surface)",
            border: "1.5px solid var(--primary)", borderRadius: "var(--r-md)",
            display: "flex", alignItems: "center", gap: 10,
            boxShadow: "0 0 0 4px color-mix(in oklch, var(--primary) 12%, transparent)",
          }}>
            <IcLayers size={18} color="var(--ink-3)"/>
            <span style={{ flex: 1, fontSize: 17, fontWeight: 600, color: "var(--ink)" }}>{name}</span>
            <span className="onb-cursor" style={{ width: 2, height: 22, background: "var(--primary)" }}/>
            <Pill tone="primary" size="sm" soft><IcMic size={10}/>Voice</Pill>
          </div>
        </div>
        <div style={{ marginTop: 8, fontSize: 11, color: "var(--ink-3)" }}>Suggestions:</div>
        <div style={{ marginTop: 6, display: "flex", gap: 6, flexWrap: "wrap" }}>
          {["Musa's Farm", "Kwoi Plot", "Main Field", "Block 1"].map(s => (
            <Pill key={s} tone="neutral" soft size="sm">{s}</Pill>
          ))}
        </div>

        {/* Ownership type */}
        <div style={{ marginTop: 22 }}>
          <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 8 }}>Who owns this land?</div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
            {ownTypes.map(o => {
              const on = ownership === o.id;
              return (
                <button key={o.id} onClick={() => setOwn(o.id)} style={{
                  padding: 14, background: on ? "var(--primary-soft)" : "var(--surface)",
                  border: `1.5px solid ${on ? "var(--primary)" : "var(--border)"}`,
                  borderRadius: "var(--r-md)", textAlign: "left",
                  cursor: "pointer", boxShadow: "var(--shadow-1)",
                }}>
                  <div style={{ fontSize: 13.5, fontWeight: 700, color: on ? "var(--primary)" : "var(--ink)" }}>{o.label}</div>
                  <div style={{ fontSize: 11, color: "var(--ink-3)", marginTop: 2 }}>{o.sub}</div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Season */}
        <div style={{ marginTop: 22 }}>
          <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 8 }}>Current season</div>
          <Card pad={12}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <div>
                <div style={{ fontSize: 13, fontWeight: 700 }}>2026 · Wet Season</div>
                <div style={{ fontSize: 11, color: "var(--ink-3)" }} className="tnum">Apr 2026 → Oct 2026 · auto-detected</div>
              </div>
              <Pill tone="good" size="sm" soft><IcCheck size={10}/>Locked</Pill>
            </div>
          </Card>
        </div>
      </div>

      <OnbFooter><Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Continue</Btn></OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 9 — Farm location (improved map)
// ═══════════════════════════════════════════════════════════
function FarmLocationOnb({ onNext, onBack }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={4} total={6} label="Where"/>
      <OnbHero title="Where is your farm?"
               sub="Drop a pin, draw the boundary, or just speak it. We use this for weather alerts and nearby help."/>

      <div style={{ padding: "20px 18px 168px" }}>
        <Card pad={0} style={{ overflow: "hidden" }}>
          <div style={{
            height: 240, position: "relative",
            background: "linear-gradient(135deg, oklch(82% 0.040 145) 0%, oklch(74% 0.060 145) 60%, oklch(70% 0.080 130) 100%)",
          }}>
            <svg width="100%" height="100%" viewBox="0 0 360 240" preserveAspectRatio="none" style={{ position: "absolute", inset: 0 }}>
              <defs>
                <pattern id="onb-grid" width="30" height="30" patternUnits="userSpaceOnUse">
                  <path d="M30 0H0v30" fill="none" stroke="oklch(50% 0.05 145)" strokeWidth="0.5"/>
                </pattern>
                <pattern id="onb-tex" width="6" height="6" patternUnits="userSpaceOnUse">
                  <circle cx="3" cy="3" r="0.5" fill="oklch(40% 0.05 145)" opacity="0.3"/>
                </pattern>
              </defs>
              <rect width="360" height="240" fill="url(#onb-grid)" opacity="0.4"/>
              <rect width="360" height="240" fill="url(#onb-tex)"/>
              {/* River */}
              <path d="M0 60 Q120 50 180 80 T360 95" stroke="oklch(75% 0.060 220)" strokeWidth="6" fill="none" opacity="0.85"/>
              {/* Road */}
              <path d="M-10 180 Q140 160 220 175 T370 165" fill="none" stroke="oklch(95% 0.015 95)" strokeWidth="2.5" strokeDasharray="6 6" opacity="0.8"/>
              {/* Village dots */}
              {[[44, 200, "Kwoi"], [310, 130, "Manchok"]].map(([x, y, l]) => (
                <g key={l}>
                  <circle cx={x} cy={y} r="3" fill="var(--surface)" stroke="var(--ink)" strokeWidth="1"/>
                  <text x={x + 6} y={y + 3} fontSize="9" fill="var(--ink-2)" fontWeight="600">{l}</text>
                </g>
              ))}
              {/* Farm polygon */}
              <path d="M120 70 L240 60 L266 152 L130 162 Z" fill="var(--primary)" fillOpacity="0.28" stroke="var(--primary)" strokeWidth="2.5"/>
              {/* Polygon vertices */}
              {[[120, 70], [240, 60], [266, 152], [130, 162]].map(([x, y], i) => (
                <g key={i}>
                  <circle cx={x} cy={y} r="6" fill="var(--surface)" stroke="var(--primary)" strokeWidth="2.5"/>
                  <circle cx={x} cy={y} r="2" fill="var(--primary)"/>
                </g>
              ))}
              {/* Centroid pin */}
              <g transform="translate(189, 113)">
                <circle cx="0" cy="0" r="20" fill="var(--primary)" fillOpacity="0.18"/>
                <circle cx="0" cy="0" r="10" fill="var(--primary)"/>
                <path d="M0 -4l3 6h-6z" fill="#fff"/>
              </g>
            </svg>

            {/* Coordinates badge */}
            <div style={{
              position: "absolute", left: 10, top: 10,
              padding: "5px 10px", background: "color-mix(in oklch, var(--surface) 92%, transparent)",
              borderRadius: 999, fontSize: 11, fontWeight: 600,
              display: "flex", alignItems: "center", gap: 5,
            }}>
              <IcLocation size={11}/> <span className="tnum">9.671°N · 7.954°E</span>
            </div>
            {/* Area badge */}
            <div style={{
              position: "absolute", right: 10, bottom: 10,
              padding: "6px 12px", background: "var(--primary)", color: "var(--primary-ink)",
              borderRadius: 999, fontSize: 13, fontWeight: 700, boxShadow: "var(--shadow-2)",
            }} className="tnum">
              <span style={{ opacity: 0.7, fontSize: 10, marginRight: 4, fontWeight: 600 }}>AREA</span>
              2.4 ha
            </div>
          </div>

          <div style={{ padding: 12, display: "flex", gap: 8 }}>
            <Pill tone="primary"><IcMap size={11}/>Polygon drawn</Pill>
            <Pill tone="neutral" soft size="sm"><IcLocation size={11}/>GPS pin</Pill>
            <Pill tone="neutral" soft size="sm">Type address</Pill>
          </div>
        </Card>

        <Card pad={12} style={{ marginTop: 10, background: "var(--voice-soft, var(--primary-soft))", border: "0.5px solid color-mix(in oklch, var(--voice, var(--primary)) 30%, transparent)" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div style={{
              width: 32, height: 32, borderRadius: 999,
              background: "var(--voice, var(--primary))", color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcMic size={16}/></div>
            <div style={{ flex: 1, fontSize: 12, color: "var(--ink-2)" }}>
              <b>Can't find your place?</b> Speak it: "Kwoi village, past the borehole".
            </div>
          </div>
        </Card>
      </div>

      <OnbFooter hint="We never share your exact location without your consent.">
        <Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Confirm · 2.4 ha</Btn>
      </OnbFooter>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 10 — Choose enterprises
// ═══════════════════════════════════════════════════════════
function EnterprisesOnb({ onNext, onBack }) {
  const [picked, setPicked] = useStateOnb(["crop-maize", "poultry-broilers"]);
  const toggle = (id) => setPicked(p => p.includes(id) ? p.filter(x => x !== id) : [...p, id]);
  const ents = [
    { id: "crop-maize",        ic: <IcSprout size={26}/>,  l: "Maize",     s: "Most common", group: "crop", tone: "good" },
    { id: "crop-cassava",      ic: <IcLeaf size={26}/>,    l: "Cassava",   s: "Long cycle",  group: "crop", tone: "good" },
    { id: "crop-rice",         ic: <IcSprout size={26}/>,  l: "Rice",      s: "Wet season",  group: "crop", tone: "good" },
    { id: "crop-veg",          ic: <IcLeaf size={26}/>,    l: "Vegetables", s: "Tomato, pepper", group: "crop", tone: "good" },
    { id: "poultry-broilers",  ic: <IcChicken size={26}/>, l: "Broilers",   s: "8-week cycle", group: "live", tone: "accent" },
    { id: "poultry-layers",    ic: <IcEgg size={26}/>,     l: "Layers",     s: "Eggs",         group: "live", tone: "accent" },
    { id: "fish",              ic: <IcFish size={26}/>,    l: "Fish",       s: "Catfish, tilapia", group: "live", tone: "voice" },
    { id: "cattle",            ic: <IcCow size={26}/>,     l: "Cattle",     s: "Beef, dairy",  group: "live", tone: "voice" },
  ];
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={5} total={6} label="What you grow"/>
      <OnbHero title="What do you produce?"
               sub="Pick everything you do now — even small side projects. We turn each into an enterprise with its own loop."/>

      <div style={{ padding: "20px 18px 200px" }}>
        <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 8 }}>
          Crops
        </div>
        <EntGrid ents={ents.filter(e => e.group === "crop")} picked={picked} onToggle={toggle}/>

        <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", margin: "18px 0 8px" }}>
          Livestock & fish
        </div>
        <EntGrid ents={ents.filter(e => e.group === "live")} picked={picked} onToggle={toggle}/>

        <button style={{
          marginTop: 14, width: "100%", padding: 14,
          background: "transparent", border: "1.5px dashed var(--border)",
          borderRadius: "var(--r-md)", color: "var(--ink-2)",
          display: "flex", alignItems: "center", justifyContent: "center", gap: 8,
          fontSize: 13, fontWeight: 600,
        }}>
          <IcPlus size={16}/> Something else (processing, bees, snails…)
        </button>
      </div>

      <OnbFooter hint={`${picked.length} selected · you can add more later`}>
        <Btn full size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>
          Continue with {picked.length} {picked.length === 1 ? "enterprise" : "enterprises"}
        </Btn>
      </OnbFooter>
    </div>
  );
}

function EntGrid({ ents, picked, onToggle }) {
  const palette = {
    good:    { bg: "var(--good-soft)", fg: "var(--good)" },
    accent:  { bg: "var(--accent-soft)", fg: "var(--accent-ink)" },
    voice:   { bg: "var(--voice-soft, var(--primary-soft))", fg: "var(--voice, var(--primary))" },
  };
  return (
    <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
      {ents.map(e => {
        const on = picked.includes(e.id);
        const pal = palette[e.tone] || palette.good;
        return (
          <button key={e.id} onClick={() => onToggle(e.id)} style={{
            padding: 14, textAlign: "left",
            background: on ? pal.bg : "var(--surface)",
            border: `1.5px solid ${on ? pal.fg : "var(--border)"}`,
            borderRadius: "var(--r-md)", cursor: "pointer",
            display: "flex", flexDirection: "column", gap: 6,
            position: "relative", minHeight: 92,
          }}>
            <div style={{
              width: 44, height: 44, borderRadius: 12,
              background: on ? pal.fg : "var(--surface-sunk)",
              color: on ? "#fff" : pal.fg,
              display: "flex", alignItems: "center", justifyContent: "center",
            }}>{e.ic}</div>
            <div>
              <div style={{ fontSize: 13.5, fontWeight: 700, color: on ? pal.fg : "var(--ink)" }}>{e.l}</div>
              <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{e.s}</div>
            </div>
            {on && <div style={{
              position: "absolute", top: 10, right: 10,
              width: 22, height: 22, borderRadius: 999, background: pal.fg, color: "#fff",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}><IcCheck size={12}/></div>}
          </button>
        );
      })}
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 11 — KYC (NIN / BVN, optional)
// ═══════════════════════════════════════════════════════════
function KycOnb({ onNext, onBack }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={6} total={6} label="Optional"/>
      <OnbHero kicker="Optional · skip if you like"
               title="Want a loan or insurance later?"
               sub="Adding your NIN now means partner banks and insurers can verify you instantly when you're ready. We never share it without your consent."/>

      <div style={{ padding: "20px 18px 200px" }}>
        {/* NIN input */}
        <div style={{
          padding: 14, background: "var(--surface)",
          border: "1.5px solid var(--border)", borderRadius: "var(--r-md)",
          display: "flex", alignItems: "center", gap: 10,
        }}>
          <div style={{
            width: 36, height: 36, borderRadius: 8, background: "var(--primary-soft)", color: "var(--primary)",
            display: "flex", alignItems: "center", justifyContent: "center",
          }}><IcCheckShield size={20}/></div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 10.5, fontWeight: 600, letterSpacing: 0.05, textTransform: "uppercase", color: "var(--ink-3)" }}>NIN — 11 digits</div>
            <div className="tnum" style={{ fontSize: 17, fontWeight: 600, letterSpacing: 1, marginTop: 2 }}>
              12345 67890 <span style={{ color: "var(--ink-4)" }}>0</span>
            </div>
          </div>
          <Pill tone="voice" size="sm"><IcMic size={10}/>Speak it</Pill>
        </div>

        {/* What we'll do with it */}
        <div style={{ marginTop: 18, fontSize: 13, fontWeight: 600, marginBottom: 8 }}>What this unlocks</div>
        <div style={{ display: "grid", gap: 8 }}>
          <KycRow icon={<IcBank size={18}/>}  title="One-tap loan applications"  detail="Banks see your verified ID + season record"/>
          <KycRow icon={<IcCheckShield size={18}/>} title="Crop & livestock insurance" detail="Weather-index quotes from partners"/>
          <KycRow icon={<IcStore size={18}/>} title="Buy-now-pay-later inputs"    detail="Selected agro-dealers offer credit"/>
        </div>

        <div style={{
          marginTop: 18, padding: 12, background: "var(--surface-sunk)",
          borderRadius: 12, display: "flex", gap: 10, alignItems: "flex-start",
        }}>
          <IcCheckShield size={18} color="var(--good)" style={{ flexShrink: 0, marginTop: 1 }}/>
          <div style={{ fontSize: 11, color: "var(--ink-2)", lineHeight: 1.45 }}>
            Stored encrypted. Shared only when you tap "share" on a specific partner request. Delete any time.
          </div>
        </div>
      </div>

      <OnbFooter>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
          <Btn tone="ghost" size="lg" onClick={onNext}>Skip for now</Btn>
          <Btn size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Verify NIN</Btn>
        </div>
      </OnbFooter>
    </div>
  );
}

function KycRow({ icon, title, detail }) {
  return (
    <Card pad={12}>
      <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
        <div style={{
          width: 32, height: 32, borderRadius: 8,
          background: "var(--primary-soft)", color: "var(--primary)",
          display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
        }}>{icon}</div>
        <div style={{ flex: 1 }}>
          <div style={{ fontSize: 12.5, fontWeight: 700 }}>{title}</div>
          <div style={{ fontSize: 11, color: "var(--ink-3)" }}>{detail}</div>
        </div>
      </div>
    </Card>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 12 — Invite staff (optional)
// ═══════════════════════════════════════════════════════════
function InviteStaffOnb({ onNext, onBack }) {
  return (
    <div style={{ position: "absolute", inset: 0 }}>
      <OnbProgress step={6} total={6} label="Optional"/>
      <OnbHero kicker="Optional · do it later"
               title="Anyone else working on this farm?"
               sub="Invite staff so they can record activities for you. You'll review and approve before they hit the books."/>

      <div style={{ padding: "20px 18px 200px" }}>
        {/* Pre-added */}
        <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 8 }}>
          Your team
        </div>
        <div style={{ display: "grid", gap: 8 }}>
          <StaffRow name="You" role="Owner · all access" you/>
          <StaffRow name="Sani Hassan" phone="+234 803 ••• 9912" role="Field staff" pill="Records · No money"/>
          <StaffRow name="Mama Ruth" phone="+234 706 ••• 4407" role="Family" pill="View only"/>
        </div>

        {/* Add new */}
        <button style={{
          marginTop: 14, width: "100%", padding: 14,
          background: "transparent", border: "1.5px dashed var(--primary)",
          borderRadius: "var(--r-md)", color: "var(--primary)",
          display: "flex", alignItems: "center", justifyContent: "center", gap: 8,
          fontSize: 13, fontWeight: 600,
        }}>
          <IcPlus size={16}/> Invite by phone number
        </button>

        {/* Role explainer */}
        <Card pad={12} style={{ marginTop: 18 }}>
          <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 8 }}>
            How roles work
          </div>
          <RoleRow tone="primary" label="Owner"        desc="Everything — including money & team"/>
          <RoleRow tone="good"    label="Manager"      desc="Full access · approves records"/>
          <RoleRow tone="accent"  label="Field staff"  desc="Records only · supervisor approves"/>
          <RoleRow tone="neutral" label="View only"    desc="Read-only · for family / advisors" last/>
        </Card>
      </div>

      <OnbFooter>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8 }}>
          <Btn tone="ghost" size="lg" onClick={onNext}>Skip for now</Btn>
          <Btn size="lg" onClick={onNext} icon={<IcChev dir="right" size={18}/>}>Send invites · 2</Btn>
        </div>
      </OnbFooter>
    </div>
  );
}

function StaffRow({ name, phone, role, pill, you }) {
  return (
    <div style={{
      padding: "10px 12px", background: "var(--surface)",
      border: "0.5px solid var(--border)", borderRadius: "var(--r-md)",
      display: "flex", alignItems: "center", gap: 10,
    }}>
      <Avatar name={name} size={36}/>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 13, fontWeight: 700, display: "flex", alignItems: "center", gap: 6 }}>
          {name}
          {you && <Pill tone="primary" size="sm">You</Pill>}
        </div>
        <div style={{ fontSize: 11, color: "var(--ink-3)" }} className="tnum">{phone || role}</div>
      </div>
      {pill && <Pill tone="neutral" size="sm" soft>{pill}</Pill>}
      {!you && <IcMore size={14} color="var(--ink-3)"/>}
    </div>
  );
}

function RoleRow({ tone, label, desc, last }) {
  return (
    <div style={{ display: "flex", gap: 8, padding: "8px 0", borderBottom: last ? 0 : "0.5px solid var(--hairline)", alignItems: "center" }}>
      <Dot tone={tone === "neutral" ? "neutral" : tone}/>
      <span style={{ fontSize: 12, fontWeight: 700, minWidth: 88 }}>{label}</span>
      <span style={{ fontSize: 11, color: "var(--ink-3)" }}>{desc}</span>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 13 — All set / success
// ═══════════════════════════════════════════════════════════
function DoneOnb({ onEnter }) {
  return (
    <div style={{ position: "absolute", inset: 0, background: "linear-gradient(180deg, var(--surface) 0%, var(--good-soft) 100%)" }}>
      <div style={{ padding: "100px 24px 0", textAlign: "center" }}>
        {/* Big check */}
        <div style={{
          width: 110, height: 110, borderRadius: 999, margin: "0 auto",
          background: "var(--good)", color: "#fff",
          display: "flex", alignItems: "center", justifyContent: "center",
          boxShadow: "0 0 0 10px color-mix(in oklch, var(--good) 12%, transparent), 0 12px 32px color-mix(in oklch, var(--good) 30%, transparent)",
        }}>
          <svg width="54" height="54" viewBox="0 0 24 24" fill="none">
            <path d="M5 12l4 4 10-10" stroke="#fff" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
        </div>
        <div style={{ marginTop: 28, fontFamily: "var(--font-serif)", fontSize: 34, lineHeight: 1.05, letterSpacing: -0.6, textWrap: "balance" }}>
          You're ready to farm.
        </div>
        <div style={{ marginTop: 8, fontSize: 13.5, color: "var(--ink-3)", maxWidth: 300, margin: "8px auto 0", lineHeight: 1.5 }}>
          Your farm is set up. We'll generate a 28-task season calendar from your enterprises and weather.
        </div>
      </div>

      {/* Recap card */}
      <div style={{ padding: "30px 18px 0" }}>
        <Card pad={14}>
          <div style={{ fontSize: 11, fontWeight: 600, color: "var(--ink-3)", letterSpacing: 0.04, textTransform: "uppercase", marginBottom: 10 }}>
            Set up
          </div>
          <div style={{ display: "grid", gap: 6 }}>
            <DoneLine icon={<IcLayers size={14}/>}  label="Musa's Farm"      tail="Owned · 2026 wet"/>
            <DoneLine icon={<IcLocation size={14}/>} label="Kwoi, Kaduna"     tail="2.4 ha drawn"/>
            <DoneLine icon={<IcSprout size={14}/>}  label="2 enterprises"    tail="Maize · Broilers"/>
            <DoneLine icon={<IcTeam size={14}/>}    label="2 invites sent"   tail="Sani · Ruth"/>
            <DoneLine icon={<IcGlobe size={14}/>}   label="English"          tail="Voice ready"/>
          </div>
        </Card>
      </div>

      {/* CTAs */}
      <div style={{ position: "absolute", left: 0, right: 0, bottom: 36, padding: "0 18px" }}>
        <Btn full size="lg" onClick={onEnter} icon={<IcChev dir="right" size={18}/>}>Go to Today's Farm Work</Btn>
        <div style={{ marginTop: 10, textAlign: "center" }}>
          <Btn tone="ghost" size="sm">Take the 2-min tour first</Btn>
        </div>
      </div>
    </div>
  );
}

function DoneLine({ icon, label, tail }) {
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 8, padding: "6px 0" }}>
      <div style={{
        width: 24, height: 24, borderRadius: 6, background: "var(--primary-soft)", color: "var(--primary)",
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>{icon}</div>
      <span style={{ fontSize: 13, fontWeight: 600, flex: 1 }}>{label}</span>
      <span style={{ fontSize: 11, color: "var(--ink-3)" }}>{tail}</span>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// FLOW WRAPPER — step machine for demo/prototype
// ═══════════════════════════════════════════════════════════
const ONB_STEPS = [
  "splash", "welcome", "language", "auth", "phone", "otp", "persona",
  "farm-details", "farm-location", "enterprises", "kyc", "staff", "done",
];

function OnboardingFlow({ initial = "splash", step: stepProp, onStepChange, onExit }) {
  const [stepInternal, setStepInternal] = useStateOnb(initial);
  const step = stepProp ?? stepInternal;
  const setStep = (s) => {
    if (onStepChange) onStepChange(s);
    setStepInternal(s);
  };
  const [lang, setLang]       = useStateOnb("en");
  const [persona, setPersona] = useStateOnb("smallholder");
  const [phone, setPhone]     = useStateOnb("");
  const [authMode, setAuthMode] = useStateOnb("signup");

  const idx = Math.max(0, ONB_STEPS.indexOf(step));
  const go = (next) => setStep(next);
  const goNext = () => {
    const ni = idx + 1;
    if (ni < ONB_STEPS.length) setStep(ONB_STEPS[ni]); else onExit && onExit();
  };
  const goBack = () => { if (idx > 0) setStep(ONB_STEPS[idx - 1]); };

  // Splash auto-advances
  useEffectOnb(() => {
    if (step === "splash") {
      const id = setTimeout(() => setStep("welcome"), 3500);
      return () => clearTimeout(id);
    }
  }, [step]);

  let screen;
  switch (step) {
    case "splash":        screen = <SplashOnb/>; break;
    case "welcome":       screen = <WelcomeOnb onNext={() => go("language")} onSkip={() => go("auth")}/>; break;
    case "language":      screen = <LanguageOnb lang={lang} setLang={setLang} onNext={() => go("auth")} onBack={goBack}/>; break;
    case "auth":          screen = <AuthChooserOnb
                                     onSignup={() => { setAuthMode("signup"); go("phone"); }}
                                     onLogin={() => { setAuthMode("login"); go("phone"); }}/>; break;
    case "phone":         screen = <PhoneOnb mode={authMode} phone={phone} setPhone={setPhone} onNext={() => go("otp")} onBack={goBack}/>; break;
    case "otp":           screen = <OtpOnb mode={authMode} onNext={() => go(authMode === "login" ? "done" : "persona")} onBack={goBack}/>; break;
    case "persona":       screen = <PersonaOnb persona={persona} setPersona={setPersona} onNext={() => go("farm-details")} onBack={goBack}/>; break;
    case "farm-details":  screen = <FarmDetailsOnb onNext={() => go("farm-location")} onBack={goBack}/>; break;
    case "farm-location": screen = <FarmLocationOnb onNext={() => go("enterprises")} onBack={goBack}/>; break;
    case "enterprises":   screen = <EnterprisesOnb onNext={() => go("kyc")} onBack={goBack}/>; break;
    case "kyc":           screen = <KycOnb onNext={() => go("staff")} onBack={goBack}/>; break;
    case "staff":         screen = <InviteStaffOnb onNext={() => go("done")} onBack={goBack}/>; break;
    case "done":          screen = <DoneOnb onEnter={onExit}/>; break;
    default:              screen = <SplashOnb/>;
  }

  return screen;
}

Object.assign(window, {
  SplashOnb, WelcomeOnb, LanguageOnb, AuthChooserOnb, PhoneOnb, OtpOnb,
  PersonaOnb, FarmDetailsOnb, FarmLocationOnb, EnterprisesOnb, KycOnb,
  InviteStaffOnb, DoneOnb, OnboardingFlow, ONB_STEPS,
});
