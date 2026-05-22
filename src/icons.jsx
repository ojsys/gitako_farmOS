// icons.jsx — line icon set for Gitako. 1.6 stroke, rounded.
// All take {size, color, stroke} props. Default stroke = "currentColor".

const Icon = ({ size = 20, stroke = 1.6, children, ...rest }) => (
  <svg width={size} height={size} viewBox="0 0 24 24" fill="none"
       stroke="currentColor" strokeWidth={stroke}
       strokeLinecap="round" strokeLinejoin="round" {...rest}>
    {children}
  </svg>
);

// — Navigation —
const IcHome     = (p) => <Icon {...p}><path d="M3 11l9-7 9 7v9a2 2 0 0 1-2 2h-4v-6h-6v6H5a2 2 0 0 1-2-2z"/></Icon>;
const IcCalendar = (p) => <Icon {...p}><rect x="3" y="5" width="18" height="16" rx="2.5"/><path d="M3 10h18M8 3v4M16 3v4"/></Icon>;
const IcChart    = (p) => <Icon {...p}><path d="M4 19h16M7 16V9M12 16V5M17 16v-4"/></Icon>;
const IcInbox    = (p) => <Icon {...p}><path d="M3 13l3-8h12l3 8v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM3 13h5l1 2h6l1-2h5"/></Icon>;
const IcPlus     = (p) => <Icon {...p}><path d="M12 5v14M5 12h14"/></Icon>;
const IcSearch   = (p) => <Icon {...p}><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></Icon>;
const IcBell     = (p) => <Icon {...p}><path d="M6 9a6 6 0 0 1 12 0v4l1.5 3h-15L6 13z"/><path d="M10 19a2 2 0 0 0 4 0"/></Icon>;
const IcMore     = (p) => <Icon {...p}><circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/></Icon>;
const IcChev     = ({dir = "right", ...p}) => {
  const d = dir === "right" ? "M9 6l6 6-6 6" : dir === "left" ? "M15 6l-6 6 6 6" : dir === "down" ? "M6 9l6 6 6-6" : "M6 15l6-6 6 6";
  return <Icon {...p}><path d={d}/></Icon>;
};
const IcBack     = (p) => <Icon {...p}><path d="M15 6l-6 6 6 6"/></Icon>;
const IcClose    = (p) => <Icon {...p}><path d="M6 6l12 12M18 6L6 18"/></Icon>;
const IcCheck    = (p) => <Icon {...p}><path d="M5 12l4 4 10-10"/></Icon>;
const IcSettings = (p) => <Icon {...p}><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/></Icon>;

// — Capture —
const IcMic      = (p) => <Icon {...p}><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></Icon>;
const IcCamera   = (p) => <Icon {...p}><path d="M4 7h3l2-3h6l2 3h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2z"/><circle cx="12" cy="13" r="4"/></Icon>;
const IcPhoto    = (p) => <Icon {...p}><rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="M21 17l-5-5-9 9"/></Icon>;
const IcKeyboard = (p) => <Icon {...p}><rect x="2" y="6" width="20" height="12" rx="2"/><path d="M6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10"/></Icon>;
const IcLocation = (p) => <Icon {...p}><path d="M12 22s7-7 7-13a7 7 0 1 0-14 0c0 6 7 13 7 13z"/><circle cx="12" cy="9" r="2.5"/></Icon>;

// — Farm / agri —
const IcSprout   = (p) => <Icon {...p}><path d="M12 20v-7M12 13C9 13 5 11 5 6c5 0 7 4 7 7zM12 13c3 0 7-2 7-7-5 0-7 4-7 7z"/></Icon>;
const IcChicken  = (p) => <Icon {...p}><path d="M14 4a3 3 0 1 0-6 0v1M11 5h-.5A4.5 4.5 0 0 0 6 9.5V14a6 6 0 0 0 6 6h2l4-4-3-3V9.5A4.5 4.5 0 0 0 10.5 5"/><circle cx="11" cy="9" r=".7" fill="currentColor"/></Icon>;
const IcFish     = (p) => <Icon {...p}><path d="M2 12c4-7 12-7 16 0-4 7-12 7-16 0zM18 12c0-2 2-4 4-4v8c-2 0-4-2-4-4z"/><circle cx="14" cy="10" r=".7" fill="currentColor"/></Icon>;
const IcCow      = (p) => <Icon {...p}><path d="M5 8C3 8 3 5 5 5h2l1 2M19 8c2 0 2-3 0-3h-2l-1 2M5 8a7 7 0 0 1 14 0v6a5 5 0 0 1-5 5h-4a5 5 0 0 1-5-5z"/><circle cx="10" cy="13" r=".7" fill="currentColor"/><circle cx="14" cy="13" r=".7" fill="currentColor"/></Icon>;
const IcLeaf    = (p) => <Icon {...p}><path d="M4 20c10 0 16-6 16-16-10 0-16 6-16 16zM4 20l8-8"/></Icon>;
const IcTractor = (p) => <Icon {...p}><circle cx="6" cy="17" r="3"/><circle cx="17" cy="17" r="3"/><path d="M6 14V9h6l2 3h3v5"/></Icon>;
const IcWater   = (p) => <Icon {...p}><path d="M12 3s6 7 6 11a6 6 0 1 1-12 0c0-4 6-11 6-11z"/></Icon>;
const IcSeed    = (p) => <Icon {...p}><path d="M12 4c-4 0-7 3-7 7s3 7 7 7c0-3 0-6 3-9 1-1 4-1 4-1s0 3-1 4c-3 3-6 3-9 3"/></Icon>;
const IcBag     = (p) => <Icon {...p}><path d="M6 8h12l1 12a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2zM9 8V6a3 3 0 0 1 6 0v2"/></Icon>;
const IcCart    = (p) => <Icon {...p}><circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M3 4h2l3 12h12l2-8H7"/></Icon>;
const IcWeather = (p) => <Icon {...p}><circle cx="8" cy="10" r="3"/><path d="M14 15a4 4 0 1 0-4-7M4 18h13a4 4 0 0 0 0-8"/></Icon>;
const IcSun     = (p) => <Icon {...p}><circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4M17 17l1.4 1.4M5.6 18.4L7 17M17 7l1.4-1.4"/></Icon>;
const IcRain    = (p) => <Icon {...p}><path d="M6 14a4 4 0 0 1-2-8 6 6 0 0 1 12 .6A4.5 4.5 0 0 1 18 15"/><path d="M9 18l-1 2M13 17l-1 3M17 18l-1 2"/></Icon>;

// — Money / finance —
const IcMoney     = (p) => <Icon {...p}><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="3"/><path d="M6 12h.01M18 12h.01"/></Icon>;
const IcCoins     = (p) => <Icon {...p}><ellipse cx="9" cy="8" rx="6" ry="3"/><path d="M3 8v3c0 1.7 2.7 3 6 3s6-1.3 6-3V8"/><path d="M3 11v3c0 1.7 2.7 3 6 3"/><circle cx="17" cy="17" r="4"/></Icon>;
const IcBank      = (p) => <Icon {...p}><path d="M3 9l9-5 9 5v1H3zM5 10v8M9 10v8M15 10v8M19 10v8M3 20h18"/></Icon>;
const IcReceipt   = (p) => <Icon {...p}><path d="M5 3h14v18l-3-2-2 2-2-2-2 2-2-2-3 2zM8 8h8M8 12h8M8 16h5"/></Icon>;
const IcTrendUp   = (p) => <Icon {...p}><path d="M3 17l6-6 4 4 8-8M15 7h6v6"/></Icon>;
const IcTrendDown = (p) => <Icon {...p}><path d="M3 7l6 6 4-4 8 8M15 17h6v-6"/></Icon>;
const IcArrowUp   = (p) => <Icon {...p}><path d="M12 19V5M5 12l7-7 7 7"/></Icon>;
const IcArrowDown = (p) => <Icon {...p}><path d="M12 5v14M5 12l7 7 7-7"/></Icon>;

// — People / org —
const IcUser   = (p) => <Icon {...p}><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></Icon>;
const IcTeam   = (p) => <Icon {...p}><circle cx="9" cy="8" r="3.5"/><circle cx="17" cy="9" r="2.5"/><path d="M2 20a7 7 0 0 1 14 0M15 20a5 5 0 0 1 7-4"/></Icon>;
const IcCheckShield = (p) => <Icon {...p}><path d="M12 3l8 3v5c0 5-3.5 8-8 10-4.5-2-8-5-8-10V6z"/><path d="M9 12l2 2 4-4"/></Icon>;
const IcVet    = (p) => <Icon {...p}><path d="M12 2v20M2 12h20M9 9l6 6M15 9l-6 6"/></Icon>;

// — Status / state —
const IcWifiOff = (p) => <Icon {...p}><path d="M1 1l22 22M16.7 16.7A6 6 0 0 0 12 15M19.5 12.5A10 10 0 0 0 9 9M22.6 8A14 14 0 0 0 4.4 5.3M12 19h.01"/></Icon>;
const IcSync    = (p) => <Icon {...p}><path d="M3 12a9 9 0 0 1 15.5-6.3L21 8M21 4v4h-4M21 12a9 9 0 0 1-15.5 6.3L3 16M3 20v-4h4"/></Icon>;
const IcWarn    = (p) => <Icon {...p}><path d="M10.3 3.9l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.7-3.1l-8-14a2 2 0 0 0-3.4 0z"/><path d="M12 9v5M12 17.5v.01"/></Icon>;
const IcInfo    = (p) => <Icon {...p}><circle cx="12" cy="12" r="9"/><path d="M12 8v.01M12 11v5"/></Icon>;
const IcSpark   = (p) => <Icon {...p}><path d="M12 2l2.5 6.5L21 11l-6.5 2.5L12 20l-2.5-6.5L3 11l6.5-2.5z"/></Icon>;
const IcGlobe   = (p) => <Icon {...p}><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"/></Icon>;
const IcLayers  = (p) => <Icon {...p}><path d="M12 3l9 5-9 5-9-5z"/><path d="M3 13l9 5 9-5M3 17l9 5 9-5"/></Icon>;
const IcMap     = (p) => <Icon {...p}><path d="M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3zM9 3v15M15 6v15"/></Icon>;
const IcEgg     = (p) => <Icon {...p}><path d="M12 3c-4 0-7 6-7 11a7 7 0 0 0 14 0c0-5-3-11-7-11z"/></Icon>;
const IcSyringe = (p) => <Icon {...p}><path d="M14 4l6 6M19 5l1 1M11 7l6 6-6 6-3-3-2 2-1-1 2-2-3-3z"/></Icon>;
const IcThermo  = (p) => <Icon {...p}><path d="M14 14V5a2 2 0 1 0-4 0v9a4 4 0 1 0 4 0z"/></Icon>;
const IcScale   = (p) => <Icon {...p}><path d="M12 3v18M3 8h18M6 8l-3 6a3 3 0 0 0 6 0zM18 8l-3 6a3 3 0 0 0 6 0z"/></Icon>;
const IcShare   = (p) => <Icon {...p}><circle cx="6" cy="12" r="3"/><circle cx="18" cy="6" r="3"/><circle cx="18" cy="18" r="3"/><path d="M8.5 10.5l7-3M8.5 13.5l7 3"/></Icon>;
const IcDownload= (p) => <Icon {...p}><path d="M12 3v13M6 11l6 6 6-6M4 21h16"/></Icon>;
const IcFilter  = (p) => <Icon {...p}><path d="M3 5h18l-7 9v6l-4-2v-4z"/></Icon>;
const IcFlag    = (p) => <Icon {...p}><path d="M5 22V3l8 2 6-2v12l-6 2-8-2"/></Icon>;
const IcStore   = (p) => <Icon {...p}><path d="M3 8l1-4h16l1 4M3 8h18v2a3 3 0 0 1-6 0 3 3 0 0 1-6 0 3 3 0 0 1-6 0zM5 11v9h14v-9"/></Icon>;
const IcWhatsApp = (p) => <Icon {...p}><path d="M12 3a9 9 0 0 0-7.7 13.6L3 21l4.5-1.2A9 9 0 1 0 12 3zM8.5 8c0 4 3.5 7.5 7.5 7.5"/></Icon>;
const IcPdf     = (p) => <Icon {...p}><path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5M9 13h6M9 17h4"/></Icon>;

Object.assign(window, {
  IcHome, IcCalendar, IcChart, IcInbox, IcPlus, IcSearch, IcBell, IcMore, IcChev, IcBack, IcClose, IcCheck, IcSettings,
  IcMic, IcCamera, IcPhoto, IcKeyboard, IcLocation,
  IcSprout, IcChicken, IcFish, IcCow, IcLeaf, IcTractor, IcWater, IcSeed, IcBag, IcCart, IcWeather, IcSun, IcRain,
  IcMoney, IcCoins, IcBank, IcReceipt, IcTrendUp, IcTrendDown, IcArrowUp, IcArrowDown,
  IcUser, IcTeam, IcCheckShield, IcVet,
  IcWifiOff, IcSync, IcWarn, IcInfo, IcSpark, IcGlobe, IcLayers, IcMap, IcEgg, IcSyringe, IcThermo, IcScale,
  IcShare, IcDownload, IcFilter, IcFlag, IcStore, IcWhatsApp, IcPdf,
});
