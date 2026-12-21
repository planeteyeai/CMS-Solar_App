/// Editable Daily Progress Report (F06) before submit — pre-filled from AI / photos.
class DprMaterialLine {
  String materialName;
  String materialCode;
  String category;
  double quantityConsumed;
  String unit;
  String remarks;

  DprMaterialLine({
    this.materialName = '',
    this.materialCode = '',
    this.category = '',
    this.quantityConsumed = 0,
    this.unit = 'nos',
    this.remarks = '',
  });

  DprMaterialLine copy() => DprMaterialLine(
        materialName: materialName,
        materialCode: materialCode,
        category: category,
        quantityConsumed: quantityConsumed,
        unit: unit,
        remarks: remarks,
      );
}

class DprManpowerRow {
  String trade;
  int skilled;
  int unskilled;
  int supervisors;

  DprManpowerRow({
    this.trade = '',
    this.skilled = 0,
    this.unskilled = 0,
    this.supervisors = 0,
  });
}

class DprEquipmentRow {
  String name;
  String equipmentType;
  int quantity;
  double hours;
  bool aiSuggested;

  DprEquipmentRow({
    this.name = '',
    this.equipmentType = '',
    this.quantity = 1,
    this.hours = 0,
    this.aiSuggested = true,
  });
}

class DprDraft {
  final int projectId;
  String projectName;
  String reportDate;
  String jobNo;
  String contractorName;
  String siteLocation;
  String workArea;
  String shift;
  String aiWorkSummary;
  String supervisorRemarks;
  String qualityStatus;
  String equipmentUsedSummary;
  String issuedBy;
  String designation;

  String activityName;
  String deliverables;
  double targetAchieved;
  String nextDayPlan;
  String activityRemarks;
  int? visibleWorkCount;
  bool visibleWorkConfirmed;
  bool isDelayed;
  String delayReason;
  int? linkedActivityId;
  Map<String, String> technicalDetails;

  List<DprMaterialLine> materialLines;
  List<DprManpowerRow> manpowerRows;
  List<DprEquipmentRow> equipmentRows;
  List<String> nextDayPlanLines;

  double? evidenceLat;
  double? evidenceLon;
  Object? aiConfidence;

  DprDraft({
    required this.projectId,
    this.projectName = '',
    this.reportDate = '',
    this.jobNo = '',
    this.contractorName = '',
    this.siteLocation = '',
    this.workArea = '',
    this.shift = 'Day',
    this.aiWorkSummary = '',
    this.supervisorRemarks = '',
    this.qualityStatus = '',
    this.equipmentUsedSummary = '',
    this.issuedBy = '',
    this.designation = '',
    this.activityName = '',
    this.deliverables = '',
    this.targetAchieved = 0,
    this.nextDayPlan = '',
    this.activityRemarks = '',
    this.visibleWorkCount,
    this.visibleWorkConfirmed = false,
    this.isDelayed = false,
    this.delayReason = '',
    this.linkedActivityId,
    Map<String, String>? technicalDetails,
    List<DprMaterialLine>? materialLines,
    List<DprManpowerRow>? manpowerRows,
    List<DprEquipmentRow>? equipmentRows,
    List<String>? nextDayPlanLines,
    this.evidenceLat,
    this.evidenceLon,
    this.aiConfidence,
  })  : technicalDetails = Map<String, String>.from(technicalDetails ?? {}),
        materialLines = materialLines ?? [],
        manpowerRows = manpowerRows ?? [],
        equipmentRows = equipmentRows ?? [],
        nextDayPlanLines = nextDayPlanLines ?? [];
}