// data-livestock.jsx — extended mock data for the livestock module.
// Loaded after data.jsx. Adds cattle, pigs, fish, sheep/goats; daily logs,
// vaccinations, breeding records, health incidents, feed plan.

// ─────────── Extra enterprises (cattle, pigs, fish, smallruminants) ───────────
const LIVESTOCK_ENTERPRISES = {
  "cattle-herd-1": {
    id: "cattle-herd-1", type: "cattle",
    label: "Cattle herd · Sayedero",
    breed: "White Fulani × Friesian (mixed)",
    head: 32, lactating: 11, bulls: 2, calves: 5, heifers: 14,
    avgWeightKg: 420, avgMilkLPerDay: 6.4, todaysMilkL: 70.4,
    nextCalving: "Jun 8 (Gloria)",
    pasture: "12 ha rotational, Sayedero block",
    status: "good",
    expectedRevenue: 7_200_000, actualRevenue: 4_320_000, // last 6mo milk
    budget: 4_800_000, spent: 3_120_000,
    activitiesPlanned: 180, activitiesDone: 164, activitiesDelayed: 3,
  },
  "pig-batch-7": {
    id: "pig-batch-7", type: "pig",
    label: "Pig batch 7 · Grow-out",
    breed: "Large White × Duroc",
    head: 48, sows: 4, boars: 1, piglets: 22, fatteners: 21,
    avgWeightKg: 32.4, expectedMarketKg: 90,
    daysOnFeed: 92, targetDaysOnFeed: 160,
    expectedFCR: 2.8, actualFCR: 2.94,
    expectedMortality: 4.0, actualMortality: 4.2,
    budget: 1_820_000, spent: 1_046_000,
    expectedRevenue: 3_360_000, actualRevenue: null,
    expectedProfit: 1_540_000, actualProfit: null,
    activitiesPlanned: 78, activitiesDone: 44, activitiesDelayed: 1,
    status: "good",
  },
  "smallrum-goats": {
    id: "smallrum-goats", type: "goat",
    label: "Goat flock · Sahel",
    breed: "Sahel + Sokoto Red",
    head: 18, does: 12, bucks: 2, kids: 4,
    avgWeightKg: 22, avgKidsPerDoe: 1.8,
    budget: 240_000, spent: 168_000,
    expectedRevenue: 540_000, actualRevenue: 96_000,
    activitiesPlanned: 60, activitiesDone: 51, activitiesDelayed: 1,
    status: "good",
  },
  "fish-pond-2": {
    id: "fish-pond-2", type: "fish",
    label: "Pond 2 · Catfish",
    breed: "Clarias gariepinus (catfish)",
    head: 3000, // stocked
    stockedAt: "2026-03-12", harvestExpected: "2026-09-10",
    avgWeightG: 480, expectedHarvestKg: 2700,
    expectedFCR: 1.4, actualFCR: 1.52,
    expectedMortality: 8.0, actualMortality: 6.4,
    waterQuality: { do: 5.8, ph: 7.2, temp: 28.5, ammonia: 0.18 },
    densityPerM3: 75,
    budget: 1_240_000, spent: 712_000,
    expectedRevenue: 4_320_000, actualRevenue: null,
    expectedProfit: 3_080_000, actualProfit: null,
    activitiesPlanned: 90, activitiesDone: 58, activitiesDelayed: 2,
    status: "warn",
  },
};

// Merge into the main ENTERPRISES object (already on window)
if (typeof window !== "undefined" && window.ENTERPRISES) {
  Object.assign(window.ENTERPRISES, LIVESTOCK_ENTERPRISES);
}

// ─────────── Today's flock routine ───────────
const FLOCK_ROUTINE = [
  { time: "06:00", task: "Open vents, ventilate house",     who: "You",  status: "done",     icon: "weather" },
  { time: "06:30", task: "Feed birds — morning · 120 kg",    who: "You",  status: "done",     icon: "chicken" },
  { time: "07:00", task: "Water check + clean drinkers",     who: "You",  status: "done",     icon: "water" },
  { time: "07:30", task: "Mortality round + remove dead",    who: "You",  status: "done",     icon: "warn", count: 2 },
  { time: "10:00", task: "Newcastle Day-18 vaccine (eye)",   who: "Vet Tunde", status: "due",  icon: "syringe", critical: true },
  { time: "14:00", task: "Weigh 10-bird sample · day 48",     who: "You",  status: "planned",  icon: "scale" },
  { time: "16:30", task: "Feed birds — evening · 120 kg",    who: "You",  status: "planned",  icon: "chicken" },
  { time: "18:00", task: "Lights check, top up bedding",     who: "You",  status: "planned",  icon: "leaf" },
];

// ─────────── Vaccination schedule (broiler) ───────────
const POULTRY_VAX_SCHEDULE = [
  { day: 1,  name: "Marek's",       route: "S/C neck",  cost: 8000, who: "Vet",  status: "done", date: "Apr 2" },
  { day: 7,  name: "Newcastle B1",  route: "Drink",     cost: 4500, who: "You",  status: "done", date: "Apr 8" },
  { day: 14, name: "Gumboro D1",    route: "Drink",     cost: 5200, who: "You",  status: "done", date: "Apr 15" },
  { day: 18, name: "Newcastle La Sota", route: "Eye drop", cost: 8000, who: "Vet Tunde", status: "due-today", date: "Today" , critical: true },
  { day: 21, name: "Gumboro D2",    route: "Drink",     cost: 5200, who: "You",  status: "upcoming", date: "Fri May 22" },
  { day: 28, name: "Fowlpox",       route: "Wing-stab", cost: 6000, who: "Vet",  status: "upcoming", date: "Fri May 29" },
  { day: 49, name: "Withdrawal · stop all meds", route: "—", cost: 0, who: "You", status: "upcoming", date: "Tue Jun 19" },
];

// ─────────── Weight progression (sample weighings, broiler) ───────────
const WEIGHT_HISTORY_BROILER = [
  { day: 1,  avg: 0.045, target: 0.045, sample: 10 },
  { day: 7,  avg: 0.165, target: 0.180, sample: 10 },
  { day: 14, avg: 0.430, target: 0.450, sample: 10 },
  { day: 21, avg: 0.790, target: 0.820, sample: 10 },
  { day: 28, avg: 1.190, target: 1.250, sample: 10 },
  { day: 35, avg: 1.620, target: 1.700, sample: 10 },
  { day: 42, avg: 2.020, target: 2.100, sample: 10 },
  { day: 48, avg: 2.310, target: 2.380, sample: 10 },
];

// ─────────── Layer egg collection (last 14 days) ───────────
const LAYER_EGGS_14 = [
  { day: "Tue 06", eggs: 1820, broken: 24, hdp: 82.7 },
  { day: "Wed 07", eggs: 1845, broken: 18, hdp: 83.9 },
  { day: "Thu 08", eggs: 1860, broken: 22, hdp: 84.5 },
  { day: "Fri 09", eggs: 1872, broken: 14, hdp: 85.1 },
  { day: "Sat 10", eggs: 1888, broken: 16, hdp: 85.8 },
  { day: "Sun 11", eggs: 1902, broken: 19, hdp: 86.5 },
  { day: "Mon 12", eggs: 1914, broken: 12, hdp: 87.0 },
  { day: "Tue 13", eggs: 1882, broken: 28, hdp: 85.5 },
  { day: "Wed 14", eggs: 1895, broken: 20, hdp: 86.1 },
  { day: "Thu 15", eggs: 1920, broken: 15, hdp: 87.3 },
  { day: "Fri 16", eggs: 1885, broken: 21, hdp: 85.7 },
  { day: "Sat 17", eggs: 1864, broken: 26, hdp: 84.7 },
  { day: "Sun 18", eggs: 1842, broken: 18, hdp: 83.7 },
  { day: "Mon 19", eggs: 1850, broken: 14, hdp: 84.1 },
];

// ─────────── Cattle — individual animal cards ───────────
const CATTLE = [
  { tag: "NG-2301", name: "Gloria",   breed: "WFulani × Friesian", sex: "F", ageMonths: 53,  weightKg: 480, status: "Pregnant",  pregDays: 240, dueDate: "Jun 8",   milkL: 8.4, photo: 1 },
  { tag: "NG-2302", name: "Adele",    breed: "WFulani × Friesian", sex: "F", ageMonths: 38,  weightKg: 440, status: "Lactating", milkL: 7.2, photo: 2 },
  { tag: "NG-2303", name: "Mama Joy", breed: "WFulani",            sex: "F", ageMonths: 68,  weightKg: 460, status: "Lactating", milkL: 6.1, photo: 3 },
  { tag: "NG-2304", name: "Princess", breed: "Friesian",           sex: "F", ageMonths: 34,  weightKg: 420, status: "Lactating", milkL: 9.2, photo: 4 },
  { tag: "NG-2305", name: "Ronke",    breed: "WFulani × Friesian", sex: "F", ageMonths: 42,  weightKg: 432, status: "In heat",   milkL: 5.8, photo: 5 },
  { tag: "NG-2306", name: "Sunday",   breed: "Sokoto Gudali",      sex: "M", ageMonths: 60,  weightKg: 620, status: "Sire",      photo: 6 },
  { tag: "NG-2307", name: "Bambi",    breed: "Friesian",           sex: "F", ageMonths: 6,   weightKg: 145, status: "Calf",      photo: 7 },
  { tag: "NG-2308", name: "Lily",     breed: "WFulani × Friesian", sex: "F", ageMonths: 22,  weightKg: 312, status: "Heifer",    photo: 8 },
  { tag: "NG-2309", name: "Bella",    breed: "WFulani × Friesian", sex: "F", ageMonths: 47,  weightKg: 458, status: "Lactating", milkL: 6.7, photo: 9 },
  { tag: "NG-2310", name: "Sani-Jr",  breed: "Sokoto Gudali",      sex: "M", ageMonths: 18,  weightKg: 280, status: "Young bull", photo: 10 },
  { tag: "NG-2311", name: "Patience", breed: "WFulani",            sex: "F", ageMonths: 53,  weightKg: 442, status: "Sick",      milkL: 0, sickNote: "Mastitis · L hind quarter", photo: 11 },
  { tag: "NG-2312", name: "Halima",   breed: "WFulani × Friesian", sex: "F", ageMonths: 28,  weightKg: 388, status: "Lactating", milkL: 5.2, photo: 12 },
];

// ─────────── One cow's lifetime timeline (Princess · NG-2304) ───────────
const COW_TIMELINE = [
  { date: "Apr 12 · 2023", icon: "spark",     tone: "good",    title: "Born",            sub: "Sire: Sunday · Dam: Gloria · 38 kg" },
  { date: "May 10 · 2023", icon: "syringe",   tone: "primary", title: "Vaccinated",       sub: "FMD · 7-in-1 · ₦4,200" },
  { date: "Aug 02 · 2023", icon: "scale",     tone: "neutral", title: "Weaned",          sub: "115 kg · transferred to heifer pen" },
  { date: "Mar 22 · 2024", icon: "syringe",   tone: "primary", title: "CBPP booster",    sub: "Routine annual" },
  { date: "Nov 04 · 2024", icon: "vet",       tone: "good",    title: "First heat",      sub: "Cycle 21 days · standing heat 12h" },
  { date: "Dec 10 · 2024", icon: "vet",       tone: "primary", title: "AI service",      sub: "Friesian semen · straw #FR-1842 · ₦12,000" },
  { date: "Jan 03 · 2025", icon: "spark",     tone: "good",    title: "Pregnancy confirmed", sub: "Day 24 · palpation" },
  { date: "Sep 16 · 2025", icon: "spark",     tone: "good",    title: "Calved · Bambi",  sub: "Female · 42 kg · uncomplicated" },
  { date: "Sep 17 · 2025", icon: "scale",     tone: "neutral", title: "First milking",   sub: "Colostrum 4.2 L" },
  { date: "Nov 10 · 2025", icon: "warn",      tone: "warn",    title: "Treated · ketosis", sub: "Propylene glycol 7 days · ₦3,800" },
  { date: "May 19 · 2026", icon: "scale",     tone: "good",    title: "Today",            sub: "420 kg · 9.2 L/day · 247 days in milk" },
];

// ─────────── Princess weight + milk history ───────────
const COW_WEIGHTS = [
  { d: "Q1·24", w: 220 }, { d: "Q2·24", w: 280 }, { d: "Q3·24", w: 330 },
  { d: "Q4·24", w: 360 }, { d: "Q1·25", w: 390 }, { d: "Q2·25", w: 410 },
  { d: "Q3·25", w: 446 }, // pre-calving
  { d: "Q4·25", w: 390 }, // post-calving
  { d: "Q1·26", w: 405 }, { d: "Q2·26", w: 420 },
];
const COW_MILK_WEEKS = [
  4.2, 6.8, 9.4, 11.2, 12.0, 11.6, 11.0, 10.6, 10.2, 9.9, 9.7, 9.5, 9.3, 9.2,
];

// ─────────── Breeding events (active cattle) ───────────
const BREEDING_EVENTS = [
  { animal: "Gloria",   tag: "NG-2301", stage: "Late gestation",  day: 240, total: 280, dueOrAction: "Calving Jun 8",   tone: "good",    note: "Move to calving pen this week" },
  { animal: "Ronke",    tag: "NG-2305", stage: "In heat",         day: 0,   total: 21,  dueOrAction: "Service today",    tone: "warn",    note: "Standing heat observed 06:40" },
  { animal: "Adele",    tag: "NG-2302", stage: "Mid gestation",   day: 142, total: 280, dueOrAction: "Calving Sep 30",   tone: "good",    note: "Weighs 440kg, BCS 3.2" },
  { animal: "Halima",   tag: "NG-2312", stage: "Early gestation", day: 38,  total: 280, dueOrAction: "Calving Jan 22",   tone: "good",    note: "Confirm at day 60" },
  { animal: "Bella",    tag: "NG-2309", stage: "Open",            day: 0,   total: 0,   dueOrAction: "Watch for heat",   tone: "neutral", note: "62 days postpartum, ready to breed" },
];

// ─────────── Health incidents log ───────────
const HEALTH_INCIDENTS = [
  { id: "h1", at: "Today 08:12", animal: "Patience · NG-2311", enterprise: "Cattle herd", issue: "Mastitis · L hind quarter",
    treatment: "Intramammary cefquinome · 3 days",  withdrawalEnd: "May 24 (milk)", cost: 6800, tone: "bad", status: "ongoing" },
  { id: "h2", at: "Yesterday",   animal: "Pen 3 broilers · 2 birds", enterprise: "Pen 3 · Broilers", issue: "Lameness observed",
    treatment: "Removed + culled · necropsy pending", withdrawalEnd: "—", cost: 0, tone: "warn", status: "investigating" },
  { id: "h3", at: "Sat May 16",  animal: "Sow 4 · Pig batch 7", enterprise: "Pig batch 7", issue: "Lethargy + reduced appetite",
    treatment: "Oxytetracycline IM · 5 days", withdrawalEnd: "May 24 (meat)", cost: 4200, tone: "warn", status: "resolved" },
  { id: "h4", at: "May 11",      animal: "Pond 2 · sample 8 fish", enterprise: "Pond 2 · Catfish", issue: "Skin lesion · suspect bacterial",
    treatment: "Oxolinic acid feed · 7 days", withdrawalEnd: "May 24", cost: 5500, tone: "warn", status: "resolved" },
  { id: "h5", at: "May 04",      animal: "Gloria · NG-2301", enterprise: "Cattle herd", issue: "Foot trim — overgrown hoof",
    treatment: "Hoof trim by vet", withdrawalEnd: "—", cost: 3500, tone: "neutral", status: "resolved" },
];

// ─────────── Fish pond water quality (14 days) ───────────
const POND_WQ = [
  { d: "Tue 06", do: 5.4, ph: 7.0, temp: 28.2, am: 0.22 },
  { d: "Wed 07", do: 5.7, ph: 7.1, temp: 28.4, am: 0.20 },
  { d: "Thu 08", do: 6.0, ph: 7.2, temp: 28.8, am: 0.18 },
  { d: "Fri 09", do: 5.5, ph: 7.0, temp: 29.0, am: 0.24 },
  { d: "Sat 10", do: 5.8, ph: 7.3, temp: 28.6, am: 0.18 },
  { d: "Sun 11", do: 5.9, ph: 7.2, temp: 28.4, am: 0.17 },
  { d: "Mon 12", do: 5.6, ph: 7.1, temp: 28.2, am: 0.19 },
  { d: "Tue 13", do: 5.7, ph: 7.2, temp: 28.7, am: 0.21 },
  { d: "Wed 14", do: 5.9, ph: 7.3, temp: 29.1, am: 0.19 },
  { d: "Thu 15", do: 6.1, ph: 7.2, temp: 28.9, am: 0.18 },
  { d: "Fri 16", do: 5.8, ph: 7.1, temp: 28.5, am: 0.20 },
  { d: "Sat 17", do: 5.7, ph: 7.0, temp: 28.2, am: 0.22 },
  { d: "Sun 18", do: 5.6, ph: 7.0, temp: 28.0, am: 0.24 },
  { d: "Mon 19", do: 5.8, ph: 7.2, temp: 28.5, am: 0.18 },
];

// ─────────── Feed plan (daily needs per enterprise) ───────────
const FEED_PLAN = [
  { enterprise: "Pen 3 · Broilers (1,000 birds, day 48)",  type: "Finisher",  dailyKg: 240, stockKg: 1240, daysLeft: 5,  reorder: 1500, supplier: "Vital Feeds · Iseyin" },
  { enterprise: "Pen 4 · Layers (2,200 birds)",            type: "Layer mash", dailyKg: 264, stockKg: 4400, daysLeft: 17, reorder: 0,    supplier: "Vital Feeds · Iseyin" },
  { enterprise: "Cattle herd (32 head)",                    type: "Cottonseed cake + maize bran", dailyKg: 160, stockKg: 320, daysLeft: 2, reorder: 800, supplier: "Local agro-dealer" },
  { enterprise: "Pig batch 7 (48 head)",                    type: "Grower pellet", dailyKg: 96, stockKg: 720, daysLeft: 7.5, reorder: 1200, supplier: "Sunseed · Ibadan" },
  { enterprise: "Pond 2 · Catfish (3,000)",                type: "Floating 4mm pellets", dailyKg: 65, stockKg: 130, daysLeft: 2, reorder: 600, supplier: "Coppens · Lagos" },
];

Object.assign(window, {
  LIVESTOCK_ENTERPRISES, FLOCK_ROUTINE, POULTRY_VAX_SCHEDULE,
  WEIGHT_HISTORY_BROILER, LAYER_EGGS_14, CATTLE, COW_TIMELINE,
  COW_WEIGHTS, COW_MILK_WEEKS, BREEDING_EVENTS, HEALTH_INCIDENTS,
  POND_WQ, FEED_PLAN,
});
