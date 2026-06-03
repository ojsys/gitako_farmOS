import 'record_state.dart';

/// Declarative schema for per-activity quick inputs.
///
/// The Speak/type screen renders these fields between the voice transcript
/// and the photo tile. Values land in `RecordState.attrs` and are persisted
/// to `Activity.attrs` JSON on save (the server already accepts arbitrary
/// JSON via the activities sync registry).
enum InputKind { integer, decimal, money, text }

class InputField {
  const InputField({
    required this.key,
    required this.label,
    required this.kind,
    this.unit,
    this.hint,
    this.required = false,
    this.consumesInventoryCategory,
  });

  final String key;
  final String label;
  final InputKind kind;
  final String? unit;
  final String? hint;
  final bool required;

  /// When set, this numeric quantity input is paired with an inventory picker
  /// so the recorded quantity automatically becomes an `issue` movement against
  /// the chosen item. Value is the InventoryItem.category that pre-filters
  /// the catalog.
  final String? consumesInventoryCategory;
}

/// Schema lookup. Returns an empty list for unknown / generic activities
/// (which just rely on the notes field).
List<InputField> inputsFor(ActivityType? type) {
  if (type == null) return const [];
  switch (type) {
    // ------------------- Flock -------------------
    case ActivityType.feed:
      return const [
        InputField(key: 'feed_type', label: 'Feed type', kind: InputKind.text, hint: 'Starter, grower, finisher'),
        InputField(key: 'quantity_kg', label: 'Quantity', kind: InputKind.decimal, unit: 'kg', required: true, consumesInventoryCategory: 'feed'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.water:
      return const [
        InputField(key: 'quantity_l', label: 'Water given', kind: InputKind.decimal, unit: 'L'),
      ];
    case ActivityType.mortality:
      return const [
        InputField(key: 'count', label: 'How many died?', kind: InputKind.integer, unit: 'birds', required: true),
        InputField(key: 'suspected_cause', label: 'Suspected cause', kind: InputKind.text, hint: 'Heat, disease, accident…'),
      ];
    case ActivityType.vaccinate:
      return const [
        InputField(key: 'vaccine', label: 'Vaccine', kind: InputKind.text, required: true, hint: 'Gumboro, Newcastle…'),
        InputField(key: 'dose_ml', label: 'Dose', kind: InputKind.decimal, unit: 'ml/bird', consumesInventoryCategory: 'vet'),
        InputField(key: 'birds_treated', label: 'Birds treated', kind: InputKind.integer, unit: 'birds'),
      ];
    case ActivityType.medicate:
      return const [
        InputField(key: 'medication', label: 'Medication', kind: InputKind.text, required: true),
        InputField(key: 'dose', label: 'Dose / mix', kind: InputKind.text, hint: 'e.g. 1 sachet / 100 L'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.weigh:
      return const [
        InputField(key: 'sample_size', label: 'Birds weighed', kind: InputKind.integer, unit: 'birds'),
        InputField(key: 'avg_weight_g', label: 'Average weight', kind: InputKind.integer, unit: 'g', required: true),
      ];
    case ActivityType.eggs:
      return const [
        InputField(key: 'crates', label: 'Crates collected', kind: InputKind.decimal, unit: 'crates', required: true),
        InputField(key: 'broken', label: 'Broken / cracked', kind: InputKind.integer, unit: 'eggs'),
      ];
    case ActivityType.sellFlock:
      return const [
        InputField(key: 'birds_sold', label: 'Birds sold', kind: InputKind.integer, unit: 'birds', required: true),
        InputField(key: 'price_per_bird', label: 'Price per bird', kind: InputKind.money, unit: '₦'),
        InputField(key: 'total_naira', label: 'Total received', kind: InputKind.money, unit: '₦', required: true),
        InputField(key: 'buyer', label: 'Buyer', kind: InputKind.text),
      ];

    // ------------------- Crops -------------------
    case ActivityType.landPrep:
      return const [
        InputField(key: 'area_ha', label: 'Area worked', kind: InputKind.decimal, unit: 'ha', required: true),
        InputField(key: 'method', label: 'Method', kind: InputKind.text, hint: 'Plough, harrow, ridging…'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.planting:
      return const [
        InputField(key: 'variety', label: 'Variety', kind: InputKind.text, hint: 'SAMMAZ 52, …'),
        InputField(key: 'seed_kg', label: 'Seed used', kind: InputKind.decimal, unit: 'kg', consumesInventoryCategory: 'seed'),
        InputField(key: 'area_ha', label: 'Area planted', kind: InputKind.decimal, unit: 'ha', required: true),
        InputField(key: 'cost_naira', label: 'Seed cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.fertilizing:  // labelled "Fertilizer application" in record_state
      return const [
        InputField(key: 'fertilizer', label: 'Fertilizer', kind: InputKind.text, required: true, hint: 'NPK 20-10-10, urea…'),
        InputField(key: 'bags', label: 'Bags applied', kind: InputKind.decimal, unit: 'bags', required: true, consumesInventoryCategory: 'fertilizer'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.spraying:
      return const [
        InputField(key: 'agrochemical', label: 'Agrochemical', kind: InputKind.text, required: true, hint: 'Lambda, glyphosate…'),
        InputField(key: 'qty_l', label: 'Quantity applied', kind: InputKind.decimal, unit: 'L', consumesInventoryCategory: 'pesticide'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.weeding:
      return const [
        InputField(key: 'area_ha', label: 'Area weeded', kind: InputKind.decimal, unit: 'ha'),
        InputField(key: 'labor', label: 'Labor', kind: InputKind.text, hint: 'e.g. 4 people · 5 hrs'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.harvesting:
      return const [
        InputField(key: 'harvest_kg', label: 'Quantity harvested', kind: InputKind.decimal, unit: 'kg', required: true),
        InputField(key: 'area_ha', label: 'Area harvested', kind: InputKind.decimal, unit: 'ha'),
      ];
    case ActivityType.scouting:
      return const [
        InputField(key: 'observation', label: 'What did you observe?', kind: InputKind.text, hint: 'Pests, disease, water-stress…'),
      ];
    case ActivityType.sellCrop:
      return const [
        InputField(key: 'qty_kg', label: 'Quantity sold', kind: InputKind.decimal, unit: 'kg', required: true),
        InputField(key: 'price_per_kg', label: 'Price per kg', kind: InputKind.money, unit: '₦'),
        InputField(key: 'total_naira', label: 'Total received', kind: InputKind.money, unit: '₦', required: true),
        InputField(key: 'buyer', label: 'Buyer', kind: InputKind.text),
      ];

    // ------------------- Livestock (herd) -------------------
    case ActivityType.feedHerd:
      return const [
        InputField(key: 'feed_type', label: 'Feed / fodder', kind: InputKind.text, hint: 'Hay, concentrate, silage'),
        InputField(key: 'quantity_kg', label: 'Quantity', kind: InputKind.decimal, unit: 'kg', required: true, consumesInventoryCategory: 'feed'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.waterHerd:
      return const [
        InputField(key: 'quantity_l', label: 'Water given', kind: InputKind.decimal, unit: 'L'),
      ];
    case ActivityType.vaccinateHerd:
      return const [
        InputField(key: 'vaccine', label: 'Vaccine', kind: InputKind.text, required: true, hint: 'FMD, PPR, anthrax…'),
        InputField(key: 'animals_treated', label: 'Animals treated', kind: InputKind.integer, unit: 'head'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.dewormHerd:
      return const [
        InputField(key: 'dewormer', label: 'Dewormer', kind: InputKind.text, required: true, hint: 'Albendazole, ivermectin…'),
        InputField(key: 'animals_treated', label: 'Animals treated', kind: InputKind.integer, unit: 'head'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.weighHerd:
      return const [
        InputField(key: 'sample_size', label: 'Animals weighed', kind: InputKind.integer, unit: 'head'),
        InputField(key: 'avg_weight_kg', label: 'Average weight', kind: InputKind.decimal, unit: 'kg', required: true),
      ];
    case ActivityType.matingHerd:
      return const [
        InputField(key: 'sire', label: 'Sire (male)', kind: InputKind.text, hint: 'Tag / name'),
        InputField(key: 'dam', label: 'Dam (female)', kind: InputKind.text, hint: 'Tag / name'),
      ];
    case ActivityType.parturitionHerd:
      return const [
        InputField(key: 'offspring_count', label: 'Young born', kind: InputKind.integer, unit: 'head', required: true),
        InputField(key: 'dam', label: 'Dam (mother)', kind: InputKind.text, hint: 'Tag / name'),
      ];
    case ActivityType.weaningHerd:
      return const [
        InputField(key: 'count', label: 'Animals weaned', kind: InputKind.integer, unit: 'head', required: true),
      ];
    case ActivityType.mortalityHerd:
      return const [
        InputField(key: 'count', label: 'How many died?', kind: InputKind.integer, unit: 'head', required: true),
        InputField(key: 'suspected_cause', label: 'Suspected cause', kind: InputKind.text, hint: 'Disease, accident…'),
      ];
    case ActivityType.sellHerd:
      return const [
        InputField(key: 'count', label: 'Animals sold', kind: InputKind.integer, unit: 'head', required: true),
        InputField(key: 'price_per_head', label: 'Price per head', kind: InputKind.money, unit: '₦'),
        InputField(key: 'total_naira', label: 'Total received', kind: InputKind.money, unit: '₦', required: true),
        InputField(key: 'buyer', label: 'Buyer', kind: InputKind.text),
      ];

    // ------------------- Aquaculture (pond) -------------------
    case ActivityType.feedPond:
      return const [
        InputField(key: 'feed_type', label: 'Feed', kind: InputKind.text, hint: 'Coppens, Aqualis, local…'),
        InputField(key: 'quantity_kg', label: 'Quantity', kind: InputKind.decimal, unit: 'kg', required: true, consumesInventoryCategory: 'feed'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.waterChangePond:
      return const [
        InputField(key: 'percent_changed', label: 'Water changed', kind: InputKind.integer, unit: '%'),
      ];
    case ActivityType.samplePond:
      return const [
        InputField(key: 'sample_size', label: 'Fish sampled', kind: InputKind.integer, unit: 'fish'),
        InputField(key: 'avg_weight_g', label: 'Average weight', kind: InputKind.integer, unit: 'g', required: true),
      ];
    case ActivityType.waterQualityPond:
      return const [
        InputField(key: 'ph', label: 'pH', kind: InputKind.decimal),
        InputField(key: 'do_mg_l', label: 'Dissolved O₂', kind: InputKind.decimal, unit: 'mg/L'),
        InputField(key: 'temp_c', label: 'Temperature', kind: InputKind.decimal, unit: '°C'),
        InputField(key: 'ammonia_mg_l', label: 'Ammonia', kind: InputKind.decimal, unit: 'mg/L'),
      ];
    case ActivityType.gradePond:
      return const [
        InputField(key: 'count', label: 'Fish sorted', kind: InputKind.integer, unit: 'fish'),
        InputField(key: 'grade', label: 'Grade', kind: InputKind.text, hint: 'Shooters, mediums…'),
      ];
    case ActivityType.mortalityPond:
      return const [
        InputField(key: 'count', label: 'How many died?', kind: InputKind.integer, unit: 'fish', required: true),
        InputField(key: 'suspected_cause', label: 'Suspected cause', kind: InputKind.text, hint: 'Oxygen, disease…'),
      ];
    case ActivityType.harvestPond:
      return const [
        InputField(key: 'count', label: 'Fish harvested', kind: InputKind.integer, unit: 'fish'),
        InputField(key: 'harvest_kg', label: 'Total weight', kind: InputKind.decimal, unit: 'kg', required: true),
      ];
    case ActivityType.sellPond:
      return const [
        InputField(key: 'count', label: 'Fish sold', kind: InputKind.integer, unit: 'fish'),
        InputField(key: 'qty_kg', label: 'Weight sold', kind: InputKind.decimal, unit: 'kg'),
        InputField(key: 'total_naira', label: 'Total received', kind: InputKind.money, unit: '₦', required: true),
        InputField(key: 'buyer', label: 'Buyer', kind: InputKind.text),
      ];

    // ------------------- Agro-processing (processing_line) -------------------
    case ActivityType.processRun:
      return const [
        InputField(key: 'input_kg', label: 'Raw input', kind: InputKind.decimal, unit: 'kg', required: true, consumesInventoryCategory: 'produce'),
        InputField(key: 'output_item', label: 'Finished good', kind: InputKind.text, hint: 'Garri, flour, meal…'),
        InputField(key: 'output_kg', label: 'Output produced', kind: InputKind.decimal, unit: 'kg', required: true),
        InputField(key: 'cost_naira', label: 'Processing cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.sellProcessed:
      return const [
        InputField(key: 'qty_kg', label: 'Quantity sold', kind: InputKind.decimal, unit: 'kg', required: true),
        InputField(key: 'price_per_kg', label: 'Price per kg', kind: InputKind.money, unit: '₦'),
        InputField(key: 'total_naira', label: 'Total received', kind: InputKind.money, unit: '₦', required: true),
        InputField(key: 'buyer', label: 'Buyer', kind: InputKind.text),
      ];
    case ActivityType.pen:
    case ActivityType.penHerd:
      return const [
        InputField(key: 'maintenance_type', label: 'Maintenance', kind: InputKind.text, hint: 'Cleaning, repair, bedding…'),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
    case ActivityType.otherFlock:
    case ActivityType.otherCrop:
    case ActivityType.otherHerd:
    case ActivityType.otherPond:
    case ActivityType.otherProcessing:
      return const [
        InputField(key: 'activity_name', label: 'Activity name', kind: InputKind.text, required: true),
        InputField(key: 'cost_naira', label: 'Cost', kind: InputKind.money, unit: '₦'),
      ];
  }
}

/// Pulls the canonical "cost_kobo" out of attrs to keep the Activity row's
/// indexed cost_kobo column in sync with whatever cost field the form uses.
int? extractCostKobo(Map<String, dynamic> attrs) {
  for (final key in ['cost_naira', 'total_naira']) {
    final v = attrs[key];
    if (v is num) return (v * 100).round();
  }
  return null;
}
