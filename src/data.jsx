// data.jsx — mock data + i18n strings + plain-language labels.
// Everything here is plain JS that gets put on window.

// ─────────── Plain-language money labels (PRD §5.1) ───────────
const T = {
  en: {
    moneyToSpend:   "Money to Spend",
    moneyExpected:  "Money Expected",
    expectedProfit: "Expected Profit",
    todaysSpending: "Today's Spending",
    moneyMade:      "Money Made",
    moneyLost:      "Money Lost",
    expectedYield:  "Expected Harvest",
    actualYield:    "Actual Harvest",
    todaysFarmWork: "Today's Farm Work",
    record:         "Record",
    plan:           "Plan",
    evaluate:       "Evaluate",
    today:          "Today",
    yesterday:      "Yesterday",
    tomorrow:       "Tomorrow",
    addExpense:     "Add Expense",
    recordActivity: "Record Activity",
    addHarvest:     "Add Harvest",
    viewReport:     "View Report",
    syncing:        "Syncing…",
    offline:        "Offline — saved on this phone",
    synced:         "All saved",
    overBudget:     "over budget",
    underBudget:    "under budget",
    onTrack:        "on track",
    over:           "over",
    under:          "under",
  },
  // Sample localization — UI strings only (not translated voice).
  yo: {
    moneyToSpend:   "Owó láti ná",
    moneyExpected:  "Owó tí a ń retí",
    expectedProfit: "Èrè tí a ń retí",
    todaysSpending: "Ìnáwó òní",
    todaysFarmWork: "Iṣẹ́ oko òní",
    record:         "Kọ sílẹ̀",
    plan:           "Ètò",
    evaluate:       "Ṣàyẹ̀wò",
    today:          "Òní",
    yesterday:      "Àná",
    tomorrow:       "Ọ̀la",
    addExpense:     "Fi ìnáwó kún",
    recordActivity: "Kọ iṣẹ́ sílẹ̀",
    addHarvest:     "Fi ìkórè kún",
    viewReport:     "Wo ìròyìn",
    syncing:        "Ṣíkó…",
    offline:        "Kò sí ayélujára — ti fipamọ́",
    synced:         "Gbogbo rẹ̀ ti fipamọ́",
  },
  ha: {
    moneyToSpend:   "Kuɗin Kashewa",
    moneyExpected:  "Kuɗin da ake tsammani",
    expectedProfit: "Ribar da ake tsammani",
    todaysSpending: "Kuɗin yau",
    todaysFarmWork: "Aikin Gona na Yau",
    record:         "Rubuta",
    plan:           "Tsari",
    evaluate:       "Tantance",
    today:          "Yau",
    yesterday:      "Jiya",
    tomorrow:       "Gobe",
    addExpense:     "Ƙara Kashewa",
    recordActivity: "Rubuta Aiki",
    addHarvest:     "Ƙara Girbi",
    viewReport:     "Duba Rahoto",
    syncing:        "Aikawa…",
    offline:        "Babu net — an ajiye",
    synced:         "An ajiye duka",
  },
  ig: {
    moneyToSpend:   "Ego ị ga-emefu",
    moneyExpected:  "Ego a na-atụ anya",
    expectedProfit: "Uru a na-atụ anya",
    todaysSpending: "Mmefu taa",
    todaysFarmWork: "Ọrụ Ugbo Taa",
    record:         "Dee",
    plan:           "Atụmatụ",
    evaluate:       "Tulee",
    today:          "Taa",
    yesterday:      "Ụnyaahụ",
    tomorrow:       "Echi",
    addExpense:     "Tinye Mmefu",
    recordActivity: "Dee Ọrụ",
    addHarvest:     "Tinye Owuwe",
    viewReport:     "Lee Akụkọ",
    syncing:        "Na-edebe…",
    offline:        "Enweghị net — edobere",
    synced:         "Edobere niile",
  },
  pcm: {
    moneyToSpend:   "Money Wey Go Comot",
    moneyExpected:  "Money Wey Go Enter",
    expectedProfit: "Profit Wey We Dey Expect",
    todaysSpending: "Money Wey Comot Today",
    todaysFarmWork: "Farm Work Wey Dey Today",
    record:         "Write Am",
    plan:           "Plan Am",
    evaluate:       "Check Am",
    today:          "Today",
    yesterday:      "Yesterday",
    tomorrow:       "Tomorrow",
    addExpense:     "Add Spend",
    recordActivity: "Write Work",
    addHarvest:     "Add Harvest",
    viewReport:     "See Report",
    syncing:        "Dey sync…",
    offline:        "No net — we don save am",
    synced:         "Everytin don save",
  },
};

// Fallback: any missing key falls back to English.
const t = (lang, key) => (T[lang] && T[lang][key]) || T.en[key] || key;

// ─────────── Currency formatter (Naira) ───────────
const NGN = (n) => "₦" + Math.abs(Math.round(n)).toLocaleString("en-NG");
const NGNs = (n) => (n < 0 ? "−" : "") + NGN(n);

// ─────────── Mock seed data ───────────

// Farms — one smallholder, one commercial, one cooperative.
const FARMS = {
  smallholder: {
    id: "f-musa",
    name: "Musa's Farm",
    owner: "Musa Abubakar",
    location: "Kwoi, Kaduna",
    sizeHa: 2.4,
    season: "2026 Wet Season",
    enterprises: ["crop-maize-blockA", "poultry-pen3"],
  },
  commercial: {
    id: "f-lekan",
    name: "Lekan Adesina Farms",
    owner: "Lekan Adesina",
    location: "Iseyin, Oyo",
    sizeHa: 84,
    season: "2026 Wet Season",
    enterprises: ["crop-maize-blockA", "crop-maize-blockB", "crop-cassava-blockC", "poultry-pen3", "poultry-pen4-layers"],
  },
};

const ENTERPRISES = {
  "crop-maize-blockA": {
    id: "crop-maize-blockA", type: "crop",
    label: "Block A · Maize", crop: "Maize", variety: "SAMMAZ 15",
    blockSizeHa: 1.6, plantingDate: "2026-04-12",
    expectedYieldT: 8.0, expectedPrice: 480000, // per tonne
    actualYieldT: 7.1,
    budget: 1_650_000, spent: 1_482_500,
    expectedRevenue: 3_840_000, actualRevenue: 3_408_000,
    expectedProfit: 2_190_000, actualProfit: 1_925_500,
    activitiesPlanned: 28, activitiesDone: 22, activitiesDelayed: 3,
    status: "good",
    blocks: [
      { name: "Block A1", size: 0.6, crop: "Maize", obstacles: 4 },
      { name: "Block A2", size: 0.5, crop: "Maize", obstacles: 1 },
      { name: "Block A3", size: 0.5, crop: "Maize", obstacles: 7 },
    ],
  },
  "crop-maize-blockB": {
    id: "crop-maize-blockB", type: "crop",
    label: "Block B · Maize", crop: "Maize", variety: "SAMMAZ 52",
    blockSizeHa: 2.2, plantingDate: "2026-04-18",
    expectedYieldT: 12, expectedPrice: 480000,
    actualYieldT: null,
    budget: 2_200_000, spent: 1_180_000,
    expectedRevenue: 5_760_000, actualRevenue: null,
    expectedProfit: 3_560_000, actualProfit: null,
    activitiesPlanned: 32, activitiesDone: 19, activitiesDelayed: 1,
    status: "warn",
  },
  "crop-cassava-blockC": {
    id: "crop-cassava-blockC", type: "crop",
    label: "Block C · Cassava", crop: "Cassava", variety: "TME 419",
    blockSizeHa: 5.0, plantingDate: "2026-03-02",
    expectedYieldT: 110, expectedPrice: 95000,
    actualYieldT: null,
    budget: 1_840_000, spent: 970_000,
    expectedRevenue: 10_450_000, actualRevenue: null,
    expectedProfit: 8_610_000, actualProfit: null,
    activitiesPlanned: 24, activitiesDone: 11, activitiesDelayed: 0,
    status: "good",
  },
  "poultry-pen3": {
    id: "poultry-pen3", type: "poultry",
    label: "Pen 3 · Broilers · Batch 17", breed: "Cobb 500",
    birdCount: 1000, stockedAt: "2026-04-02",
    expectedFCR: 1.65, actualFCR: 1.72,
    expectedMortality: 4.0, actualMortality: 5.2,
    expectedWeightKg: 2.4, actualWeightKg: 2.31,
    expectedRevenue: 4_800_000, actualRevenue: 4_550_000,
    budget: 3_120_000, spent: 3_245_000,
    expectedProfit: 1_680_000, actualProfit: 1_305_000,
    activitiesPlanned: 56, activitiesDone: 51, activitiesDelayed: 2,
    status: "warn",
    daysOnFeed: 48, targetDaysOnFeed: 56,
  },
  "poultry-pen4-layers": {
    id: "poultry-pen4-layers", type: "poultry",
    label: "Pen 4 · Layers", breed: "Lohmann Brown",
    birdCount: 2200, stockedAt: "2025-09-14",
    expectedFCR: null, actualFCR: null,
    expectedHDP: 88, actualHDP: 84,
    eggsToday: 1850, eggsExpected: 1936,
    budget: 6_800_000, spent: 4_980_000,
    expectedRevenue: 14_200_000, actualRevenue: 9_620_000,
    expectedProfit: 7_400_000, actualProfit: null,
    activitiesPlanned: 220, activitiesDone: 198, activitiesDelayed: 5,
    status: "good",
  },
};

// ─────────── Today's tasks (Today's Farm Work) ───────────
const TODAYS_TASKS = [
  { id: "t1", time: "06:30", enterprise: "Pen 3 · Broilers", title: "Feed birds — morning", icon: "chicken", quantity: "120 kg grower feed", who: "You", status: "done" },
  { id: "t2", time: "07:00", enterprise: "Pen 3 · Broilers", title: "Check water, count mortality", icon: "water", who: "You", status: "due" },
  { id: "t3", time: "08:00", enterprise: "Block A · Maize", title: "2nd top-dressing — NPK", icon: "seed", quantity: "3 bags · 150kg", who: "Sani", status: "due", weatherFlag: "rain" },
  { id: "t4", time: "10:00", enterprise: "Pen 3 · Broilers", title: "Newcastle vaccine — Day 18", icon: "syringe", who: "Vet — Tunde", status: "due", critical: true },
  { id: "t5", time: "14:00", enterprise: "Block A · Maize", title: "Scout for fall armyworm", icon: "leaf", who: "Sani", status: "planned" },
  { id: "t6", time: "16:30", enterprise: "Pen 3 · Broilers", title: "Feed birds — evening", icon: "chicken", quantity: "120 kg grower feed", who: "You", status: "planned" },
  { id: "t7", time: "17:00", enterprise: "Block A · Maize", title: "Weeding — Block A3", icon: "leaf", who: "Casual ×3", status: "planned" },
];

// Activity recording — common types as picture menu
const ACTIVITY_TYPES = {
  crop: [
    { id: "feed-crop",   label: "Fertilizer",  icon: "seed" },
    { id: "spray",       label: "Spray",       icon: "leaf" },
    { id: "plant",       label: "Plant",       icon: "sprout" },
    { id: "weed",        label: "Weeding",     icon: "leaf" },
    { id: "irrigate",    label: "Water",       icon: "water" },
    { id: "scout",       label: "Scout pests", icon: "leaf" },
    { id: "harvest",     label: "Harvest",     icon: "tractor" },
    { id: "sell",        label: "Sell",        icon: "cart" },
  ],
  poultry: [
    { id: "feed",        label: "Feed",        icon: "chicken" },
    { id: "water",       label: "Water",       icon: "water" },
    { id: "mortality",   label: "Mortality",   icon: "warn" },
    { id: "vaccinate",   label: "Vaccinate",   icon: "syringe" },
    { id: "weigh",       label: "Weigh",       icon: "scale" },
    { id: "collect",     label: "Eggs",        icon: "egg" },
    { id: "medicate",    label: "Medicate",    icon: "vet" },
    { id: "sell",        label: "Sell",        icon: "cart" },
  ],
};

// Activity feed — recent records for the activity log
const RECENT_RECORDS = [
  { id: "r1", at: "06:32", type: "Feed", enterprise: "Pen 3 · Broilers", detail: "120 kg grower feed · ₦16,800", who: "You", photo: true, status: "synced" },
  { id: "r2", at: "06:15", type: "Mortality", enterprise: "Pen 3 · Broilers", detail: "2 birds — observed limping yesterday", who: "You", status: "synced" },
  { id: "r3", at: "Yesterday", type: "Fertilizer", enterprise: "Block A · Maize", detail: "Urea · 4 bags · ₦92,000", who: "Sani", photo: true, status: "pending-approval" },
  { id: "r4", at: "Yesterday", type: "Spray", enterprise: "Block A · Maize", detail: "Lambda-cyhalothrin · 1L", who: "Sani", status: "pending" },
];

// Calendar — next 14 days condensed
const CALENDAR_14 = [
  { date: "Mon 13", tasks: 3, overdue: 0 },
  { date: "Tue 14", tasks: 5, overdue: 0, today: true },
  { date: "Wed 15", tasks: 4, overdue: 0 },
  { date: "Thu 16", tasks: 6, overdue: 0 },
  { date: "Fri 17", tasks: 3, overdue: 0 },
  { date: "Sat 18", tasks: 2, overdue: 0 },
  { date: "Sun 19", tasks: 1, overdue: 0 },
  { date: "Mon 20", tasks: 5, overdue: 0 },
  { date: "Tue 21", tasks: 7, overdue: 0, highlight: "vaccine" },
  { date: "Wed 22", tasks: 4, overdue: 0 },
  { date: "Thu 23", tasks: 5, overdue: 0 },
  { date: "Fri 24", tasks: 2, overdue: 0 },
  { date: "Sat 25", tasks: 2, overdue: 0 },
  { date: "Sun 26", tasks: 0, overdue: 0 },
];

// Budget categories for crop plan (PRD §5.1 + §6 M2)
const CROP_BUDGET_LINES = [
  { id: "prep",     label: "Land preparation",       planned: 180_000, actual: 195_000, icon: "tractor" },
  { id: "seed",     label: "Seeds",                   planned: 95_000,  actual: 95_000,  icon: "seed" },
  { id: "fert",     label: "Fertilizer",              planned: 420_000, actual: 462_000, icon: "seed" },
  { id: "herb",     label: "Herbicide & pesticide",   planned: 110_000, actual: 88_500,  icon: "leaf" },
  { id: "labour",   label: "Labour",                  planned: 380_000, actual: 405_000, icon: "team" },
  { id: "mech",     label: "Machinery",               planned: 140_000, actual: 132_000, icon: "tractor" },
  { id: "trans",    label: "Transport",               planned: 80_000,  actual: 65_000,  icon: "cart" },
  { id: "harvest",  label: "Harvest & threshing",     planned: 160_000, actual: 0,       icon: "tractor" },
  { id: "store",    label: "Storage & packaging",     planned: 60_000,  actual: 25_000,  icon: "bag" },
  { id: "misc",     label: "Miscellaneous",           planned: 25_000,  actual: 15_000,  icon: "more" },
];

// Inventory items
const INVENTORY = [
  { id: "i1", name: "NPK 20-10-10",      cat: "Fertilizer",  qty: 12,   unit: "bags",  ppu: 23_000, store: "Main store",  low: false },
  { id: "i2", name: "Urea",              cat: "Fertilizer",  qty: 3,    unit: "bags",  ppu: 23_500, store: "Main store",  low: true },
  { id: "i3", name: "SAMMAZ 15 seed",    cat: "Seed",        qty: 0,    unit: "kg",    ppu: 1_200,  store: "Seed shed",   low: true },
  { id: "i4", name: "Grower feed",       cat: "Feed",        qty: 1_240, unit: "kg",    ppu: 142,    store: "Feed bunker", low: false },
  { id: "i5", name: "Lambda-cyhalothrin", cat: "Pesticide",  qty: 4,    unit: "L",     ppu: 8_500,  store: "Agrochem cab.", low: false },
  { id: "i6", name: "Newcastle vaccine", cat: "Vet supplies", qty: 14,  unit: "doses", ppu: 180,    store: "Cold box",    low: false },
];

// Cooperative — roster
const COOP_ROSTER = [
  { id: "c1", name: "Aisha Bello",      village: "Kwoi",   crop: "Maize",   sizeHa: 1.2, completion: 96, budgetVariance:  -3, status: "good",    photo: 1 },
  { id: "c2", name: "Musa Abubakar",    village: "Kwoi",   crop: "Maize",   sizeHa: 2.4, completion: 88, budgetVariance:  +8, status: "good",    photo: 2 },
  { id: "c3", name: "Grace Okeke",      village: "Manchok", crop: "Maize",  sizeHa: 0.8, completion: 72, budgetVariance: +24, status: "warn",    photo: 3 },
  { id: "c4", name: "Hassan Ibrahim",   village: "Fadan",   crop: "Soya",   sizeHa: 1.5, completion: 94, budgetVariance:  +2, status: "good",    photo: 4 },
  { id: "c5", name: "Ruth Daniel",      village: "Kwoi",   crop: "Maize",   sizeHa: 1.0, completion: 41, budgetVariance: +56, status: "bad",     photo: 5 },
  { id: "c6", name: "Ibrahim Yusuf",    village: "Manchok", crop: "Soya",   sizeHa: 0.9, completion: 81, budgetVariance:  -1, status: "good",    photo: 6 },
  { id: "c7", name: "Esther John",      village: "Fadan",   crop: "Maize",  sizeHa: 0.6, completion: 76, budgetVariance: +12, status: "warn",    photo: 7 },
  { id: "c8", name: "Sani Mohammed",    village: "Kwoi",   crop: "Maize",   sizeHa: 1.3, completion: 92, budgetVariance:  +4, status: "good",    photo: 8 },
];

// Approval queue — supervisor inbox
const APPROVAL_QUEUE = [
  { id: "a1", farmer: "Sani Hassan",  village: "Kwoi", activity: "Fertilizer · Urea · 4 bags", at: "10 min ago", amount: 92_000, hasPhoto: true,  hasGps: true,  flag: null },
  { id: "a2", farmer: "Grace Okeke",  village: "Manchok", activity: "Spray · Lambda-cyhalothrin · 1L", at: "32 min ago", amount: 8_500, hasPhoto: true, hasGps: true, flag: null },
  { id: "a3", farmer: "Ruth Daniel",  village: "Kwoi", activity: "Casual labour · 4 people", at: "1 hr ago", amount: 16_000, hasPhoto: false, hasGps: true, flag: "no-photo" },
  { id: "a4", farmer: "Hassan Ibrahim", village: "Fadan", activity: "Harvest · 12 bags maize", at: "2 hr ago", amount: 0,    hasPhoto: true,  hasGps: false, flag: "gps-far" },
];

Object.assign(window, {
  GitakoT: T, gt: t, NGN, NGNs,
  FARMS, ENTERPRISES, TODAYS_TASKS, ACTIVITY_TYPES, RECENT_RECORDS,
  CALENDAR_14, CROP_BUDGET_LINES, INVENTORY, COOP_ROSTER, APPROVAL_QUEUE,
});
