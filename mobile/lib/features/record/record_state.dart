import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Activity types shown in the Pick screen, grouped by enterprise kind.
enum ActivityType {
  // Crops
  feed('feed', 'Feed', 'flock'),
  water('water', 'Water', 'flock'),
  mortality('mortality', 'Mortality', 'flock'),
  vaccinate('vaccinate', 'Vaccinate', 'flock'),
  weigh('weigh', 'Weigh', 'flock'),
  eggs('eggs', 'Eggs', 'flock'),
  medicate('medicate', 'Medicate', 'flock'),
  pen('pen', 'Pen', 'flock'),
  otherFlock('other', 'Other', 'flock'),
  sellFlock('sale', 'Sell', 'flock'),
  // Crops
  landPrep('land_prep', 'Land prep', 'crop_cycle'),
  planting('planting', 'Planting', 'crop_cycle'),
  fertilizing('fertilizing', 'Fertilizer application', 'crop_cycle'),
  spraying('spraying', 'Spray', 'crop_cycle'),
  weeding('weeding', 'Weed', 'crop_cycle'),
  harvesting('harvesting', 'Harvest', 'crop_cycle'),
  sellCrop('sale', 'Sell', 'crop_cycle'),
  scouting('scouting', 'Scout', 'crop_cycle'),
  otherCrop('other', 'Other', 'crop_cycle'),
  // Livestock (herd) — M9
  feedHerd('feed', 'Feed', 'herd'),
  waterHerd('water', 'Water', 'herd'),
  vaccinateHerd('vaccinate', 'Vaccinate', 'herd'),
  dewormHerd('deworm', 'Deworm', 'herd'),
  weighHerd('weigh', 'Weigh', 'herd'),
  matingHerd('mating', 'Mating', 'herd'),
  parturitionHerd('parturition', 'Birth', 'herd'),
  weaningHerd('weaning', 'Wean', 'herd'),
  mortalityHerd('mortality', 'Mortality', 'herd'),
  penHerd('pen', 'Pen', 'herd'),
  otherHerd('other', 'Other', 'herd'),
  sellHerd('sale', 'Sell', 'herd'),
  // Aquaculture (pond) — M10
  feedPond('feed', 'Feed', 'pond'),
  waterChangePond('water_change', 'Water change', 'pond'),
  samplePond('sample', 'Sample weigh', 'pond'),
  waterQualityPond('water_quality', 'Water quality', 'pond'),
  gradePond('grade', 'Grade / sort', 'pond'),
  mortalityPond('mortality', 'Mortality', 'pond'),
  harvestPond('harvest', 'Harvest', 'pond'),
  otherPond('other', 'Other', 'pond'),
  sellPond('sale', 'Sell', 'pond'),
  // Agro-processing (processing_line) — M11
  processRun('process', 'Process run', 'processing_line'),
  otherProcessing('other', 'Other', 'processing_line'),
  sellProcessed('sale', 'Sell goods', 'processing_line');

  const ActivityType(this.code, this.label, this.kind);
  final String code;
  final String label;
  final String kind;

  static List<ActivityType> forEnterpriseKind(String kind) {
    return values.where((v) => v.kind == kind).toList();
  }
}

class RecordState {
  const RecordState({
    this.enterpriseId,
    this.enterpriseName = '',
    this.enterpriseKind = 'crop_cycle',
    this.activityType,
    this.transcript = '',
    this.photoPath,
    this.costKobo,
    this.lat,
    this.lng,
    this.recognizedOk = false,
    this.attrs = const <String, dynamic>{},
    this.weather,
    this.performedByUserId,
    this.performedByLabel = '',
    this.inventoryPicks = const <String, InventoryPick>{},
    this.taskId,
    this.taskLabel,
  });

  final String? enterpriseId;
  final String enterpriseName;
  final String enterpriseKind;
  final ActivityType? activityType;
  final String transcript;
  final String? photoPath;
  final int? costKobo;
  final double? lat;
  final double? lng;
  final bool recognizedOk;
  final Map<String, dynamic> attrs;
  /// 'just_rained' | 'about_to_rain' | 'clear'
  final String? weather;
  /// User who physically did the activity. If null, server stamps it to the
  /// recorder. We mirror the chosen display label so the Review screen can
  /// show "Performed by Sani Hassan" without re-querying the staff list.
  final String? performedByUserId;
  final String performedByLabel;
  /// Per-input-field picks (keyed by the InputField.key) telling us which
  /// inventory item + store to issue from. Filled in by the picker widget;
  /// repository turns each one into an `issue` movement on submit.
  final Map<String, InventoryPick> inventoryPicks;

  /// ID of the planned SeasonTask this activity completes.
  final String? taskId;
  final String? taskLabel;

  RecordState copyWith({
    String? enterpriseId,
    String? enterpriseName,
    String? enterpriseKind,
    ActivityType? activityType,
    String? transcript,
    String? photoPath,
    int? costKobo,
    double? lat,
    double? lng,
    bool? recognizedOk,
    Map<String, dynamic>? attrs,
    String? weather,
    String? performedByUserId,
    String? performedByLabel,
    Map<String, InventoryPick>? inventoryPicks,
    String? taskId,
    String? taskLabel,
  }) {
    return RecordState(
      enterpriseId: enterpriseId ?? this.enterpriseId,
      enterpriseName: enterpriseName ?? this.enterpriseName,
      enterpriseKind: enterpriseKind ?? this.enterpriseKind,
      activityType: activityType ?? this.activityType,
      transcript: transcript ?? this.transcript,
      photoPath: photoPath ?? this.photoPath,
      costKobo: costKobo ?? this.costKobo,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      recognizedOk: recognizedOk ?? this.recognizedOk,
      attrs: attrs ?? this.attrs,
      weather: weather ?? this.weather,
      performedByUserId: performedByUserId ?? this.performedByUserId,
      performedByLabel: performedByLabel ?? this.performedByLabel,
      inventoryPicks: inventoryPicks ?? this.inventoryPicks,
      taskId: taskId ?? this.taskId,
      taskLabel: taskLabel ?? this.taskLabel,
    );
  }

  RecordState clearPhoto() => RecordState(
        enterpriseId: enterpriseId,
        enterpriseName: enterpriseName,
        enterpriseKind: enterpriseKind,
        activityType: activityType,
        transcript: transcript,
        photoPath: null,
        costKobo: costKobo,
        lat: lat,
        lng: lng,
        recognizedOk: recognizedOk,
        attrs: attrs,
        weather: weather,
        performedByUserId: performedByUserId,
        performedByLabel: performedByLabel,
        inventoryPicks: inventoryPicks,
        taskId: taskId,
        taskLabel: taskLabel,
      );
}

/// One filled-in inventory picker on the Speak screen. The qty stays in sync
/// with the corresponding attrs[fieldKey] entry — having it here too lets the
/// repository turn picks into movements without re-parsing the attrs JSON.
class InventoryPick {
  const InventoryPick({
    required this.itemId,
    required this.itemName,
    required this.itemUnit,
    required this.storeId,
    required this.storeName,
  });
  final String itemId;
  final String itemName;
  final String itemUnit;
  final String storeId;
  final String storeName;
}

class RecordController extends StateNotifier<RecordState> {
  RecordController() : super(const RecordState());

  void reset() => state = const RecordState();
  void setEnterprise({required String id, required String name, required String kind}) {
    state = state.copyWith(enterpriseId: id, enterpriseName: name, enterpriseKind: kind);
  }

  void setTask({required String id, required String label}) {
    state = state.copyWith(taskId: id, taskLabel: label);
  }

  void setActivityType(ActivityType t) {
    // Clear attrs AND inventory picks — each activity type has its own schema.
    state = state.copyWith(
      activityType: t,
      attrs: const <String, dynamic>{},
      inventoryPicks: const <String, InventoryPick>{},
    );
  }
  void setTranscript(String t, {bool recognizedOk = true}) =>
      state = state.copyWith(transcript: t, recognizedOk: recognizedOk);
  void setPhoto(String? path) =>
      state = path == null ? state.clearPhoto() : state.copyWith(photoPath: path);
  void setCost(int? kobo) => state = state.copyWith(costKobo: kobo);
  void setGps({double? lat, double? lng}) => state = state.copyWith(lat: lat, lng: lng);
  void setWeather(String? code) => state = state.copyWith(weather: code);
  void setPerformedBy({required String? userId, required String label}) {
    state = state.copyWith(
      performedByUserId: userId,
      performedByLabel: label,
    );
  }

  void setInventoryPick(String fieldKey, InventoryPick? pick) {
    final next = {...state.inventoryPicks};
    if (pick == null) {
      next.remove(fieldKey);
    } else {
      next[fieldKey] = pick;
    }
    state = state.copyWith(inventoryPicks: next);
  }

  void setAttr(String key, dynamic value) {
    final next = {...state.attrs};
    if (value == null || (value is String && value.isEmpty)) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    state = state.copyWith(attrs: next);
  }
}

final recordControllerProvider =
    StateNotifierProvider<RecordController, RecordState>((ref) {
  return RecordController();
});
