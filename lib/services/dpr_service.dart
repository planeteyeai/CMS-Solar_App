import '../config/api_config.dart';
import '../models/dpr_draft.dart';
import '../models/milestone.dart';
import '../models/site_task.dart';
import 'api_helpers.dart';
import 'auth_service.dart';

class DprException implements Exception {
  final String message;
  const DprException(this.message);
  @override
  String toString() => message;
}

class DprSaveResult {
  final int? id;
  final String? error;
  final bool ok;
  const DprSaveResult({this.id, this.error, this.ok = false});
}

/// Builds and posts a Daily Progress Report (F06) from AI progress analysis,
/// matching the website DPR form field layout.
class DprApi {
  DprApi._();

  /// Activity-specific technical keys (same keyword rules as the web DPR form).
  static Map<String, String> technicalDetailsFor(
    String activityName,
    List<QuantityReading> quantities,
  ) {
    final name = activityName.toLowerCase();
    final out = <String, String>{};
    QuantityReading? primary = quantities.isEmpty ? null : quantities.first;

    if (primary != null) {
      if (primary.number.isNotEmpty) out['number'] = primary.number;
      if (primary.size.isNotEmpty) out['size'] = primary.size;
      if (primary.material.isNotEmpty) out['material'] = primary.material;
      if (primary.quantity.isNotEmpty) out['quantity'] = primary.quantity;
      if (primary.unit.isNotEmpty) out['unit'] = primary.unit;
      if (primary.item.isNotEmpty) out['item'] = primary.item;
    }

    if (name.contains('pile')) {
      if (primary?.size.isNotEmpty == true) out['pile_depth'] = primary!.size;
      if (primary?.number.isNotEmpty == true) {
        out['piles_completed'] = primary!.number;
      }
      if (primary?.material.isNotEmpty == true) {
        out['concrete_grade'] = primary!.material;
      }
    }
    if (name.contains('module') ||
        name.contains('pv panel') ||
        name.contains('panel mount') ||
        name.contains('mounting')) {
      if (primary?.number.isNotEmpty == true) {
        out['modules_installed'] = primary!.number;
      } else if (primary?.quantity.isNotEmpty == true) {
        out['modules_installed'] = primary!.quantity;
      }
    }
    if (name.contains('cable')) {
      if (primary?.number.isNotEmpty == true) out['drum_number'] = primary!.number;
      if (primary?.quantity.isNotEmpty == true) {
        out['cable_length'] = primary!.quantity;
      } else if (primary?.size.isNotEmpty == true) {
        out['cable_length'] = primary!.size;
      }
      if (primary?.material.isNotEmpty == true) {
        out['cable_type'] = primary!.material;
      }
    }

    for (var i = 0; i < quantities.length; i++) {
      final q = quantities[i];
      final prefix = i == 0 ? 'q' : 'q${i + 1}';
      if (q.item.isNotEmpty) out['${prefix}_item'] = q.item;
      if (q.number.isNotEmpty) out['${prefix}_number'] = q.number;
      if (q.size.isNotEmpty) out['${prefix}_size'] = q.size;
      if (q.material.isNotEmpty) out['${prefix}_material'] = q.material;
      if (q.quantity.isNotEmpty) out['${prefix}_quantity'] = q.quantity;
      if (q.unit.isNotEmpty) out['${prefix}_unit'] = q.unit;
    }
    return out;
  }

  static double? _firstQty(List<QuantityReading> quantities) {
    for (final q in quantities) {
      final raw = q.quantity.isNotEmpty ? q.quantity : q.number;
      final n = double.tryParse(raw.replaceAll(',', ''));
      if (n != null) return n;
    }
    return null;
  }

  static int? _visibleCount(List<QuantityReading> quantities) {
    for (final q in quantities) {
      final n = int.tryParse(q.number.replaceAll(',', ''));
      if (n != null) return n;
    }
    return null;
  }

  static String _todayYmd() {
    final today = DateTime.now();
    return '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
  }

  /// Editable DPR draft from site-task AI analysis (after engineer review on task screen).
  static DprDraft draftFromAnalysis(
    AuthService auth, {
    required SiteTask task,
    required Map<String, dynamic> analysis,
    required String summary,
    required List<String> findings,
    required String remarks,
    required double progressPercent,
    ProjectMilestone? milestone,
    double? lat,
    double? lon,
  }) {
    final profile = auth.profile;
    final quantities = QuantityReading.listFrom(analysis['quantities']);
    final activityName =
        milestone?.name.isNotEmpty == true ? milestone!.name : task.name;
    final linked = milestone?.associatedActivities.isNotEmpty == true
        ? milestone!.associatedActivities.first
        : null;
    final target = _firstQty(quantities) ?? progressPercent;
    final visible = _visibleCount(quantities);
    final tech = technicalDetailsFor(activityName, quantities);

    final equipment = analysis['equipment'] is List
        ? (analysis['equipment'] as List).map((e) => '$e').where((e) => e.isNotEmpty)
        : const <String>[];

    final peopleTotal = (analysis['people_total'] is num)
        ? (analysis['people_total'] as num).toInt()
        : int.tryParse('${analysis['people_total']}') ?? 0;

    final recommendations = analysis['recommendations'] is List
        ? (analysis['recommendations'] as List).map((e) => e.toString()).toList()
        : <String>[];

    final materialLines = <DprMaterialLine>[
      for (final q in quantities)
        if (q.material.isNotEmpty || q.item.isNotEmpty)
          DprMaterialLine(
            materialName: q.material.isNotEmpty ? q.material : q.item,
            category: q.item,
            quantityConsumed: double.tryParse(
                    (q.quantity.isNotEmpty ? q.quantity : q.number).replaceAll(',', '')) ??
                0,
            unit: q.unit.isNotEmpty ? q.unit : 'nos',
            remarks: [
              if (q.size.isNotEmpty) 'Size: ${q.size}',
              if (q.number.isNotEmpty) 'Number: ${q.number}',
            ].join(' · '),
          ),
    ];

    final equipmentRows = [
      for (final e in equipment)
        DprEquipmentRow(name: e, equipmentType: e, aiSuggested: true),
    ];

    return DprDraft(
      projectId: task.projectId,
      projectName: task.projectName.isNotEmpty
          ? task.projectName
          : (milestone?.projectName ?? ''),
      reportDate: _todayYmd(),
      jobNo: milestone?.referenceNo ?? '',
      workArea: activityName,
      shift: 'Day',
      aiWorkSummary: summary.isNotEmpty ? summary : (analysis['summary']?.toString() ?? ''),
      supervisorRemarks: remarks,
      qualityStatus: (analysis['risk_level'] ?? '').toString().isEmpty
          ? ''
          : 'AI risk: ${analysis['risk_level']}',
      equipmentUsedSummary: equipment.join(', '),
      issuedBy: profile?.fullName ?? '',
      designation: profile?.primaryRole ?? '',
      activityName: activityName,
      deliverables: findings.isEmpty ? summary : findings.join('\n'),
      targetAchieved: target,
      nextDayPlan: recommendations.isNotEmpty ? recommendations.first : '',
      activityRemarks: [
        if (summary.isNotEmpty) summary,
        if (remarks.isNotEmpty) remarks,
        'Site task progress: ${progressPercent.round()}%',
        if (milestone != null) 'Milestone: ${milestone.referenceNo} ${milestone.name}',
      ].where((e) => e.trim().isNotEmpty).join('\n'),
      visibleWorkCount: visible,
      linkedActivityId: linked,
      technicalDetails: tech,
      materialLines: materialLines,
      manpowerRows: peopleTotal > 0
          ? [
              DprManpowerRow(
                trade: 'Site crew (AI count)',
                skilled: peopleTotal,
              ),
            ]
          : [],
      equipmentRows: equipmentRows,
      nextDayPlanLines: recommendations.take(3).toList(),
      evidenceLat: lat,
      evidenceLon: lon,
      aiConfidence: analysis['confidence'],
    );
  }

  static Map<String, dynamic> payloadFromDraft(DprDraft d) {
    final date = d.reportDate.isNotEmpty ? d.reportDate : _todayYmd();
    return {
      'project': d.projectId,
      'project_name': d.projectName,
      'report_date': date,
      'job_no': d.jobNo,
      'contractor_name': d.contractorName,
      'site_location': d.siteLocation,
      'work_area': d.workArea.isNotEmpty ? d.workArea : d.activityName,
      'shift': d.shift,
      'ai_work_summary': d.aiWorkSummary,
      'supervisor_remarks': d.supervisorRemarks,
      'quality_status': d.qualityStatus,
      'equipment_used_summary': d.equipmentUsedSummary,
      'issued_by': d.issuedBy,
      'designation': d.designation,
      'activities': [
        {
          'date': date,
          'activity': d.activityName,
          'deliverables': d.deliverables,
          'target_achieved': d.targetAchieved,
          'next_day_plan': d.nextDayPlan,
          'remarks': d.activityRemarks,
          if (d.linkedActivityId != null) 'linked_activity': d.linkedActivityId,
          'technical_details': d.technicalDetails,
          if (d.visibleWorkCount != null) 'visible_work_count': d.visibleWorkCount,
          'visible_work_confirmed': d.visibleWorkConfirmed,
          'is_delayed': d.isDelayed,
          'delay_reason': d.delayReason,
          'previous_completed_qty': 0,
        },
      ],
      'material_lines': [
        for (final m in d.materialLines)
          if (m.materialName.isNotEmpty)
            {
              'material_name': m.materialName,
              'material_code': m.materialCode,
              'category': m.category,
              'quantity_consumed': m.quantityConsumed,
              'unit': m.unit.isNotEmpty ? m.unit : 'nos',
              'remarks': m.remarks,
            },
      ],
      'manpower_rows': [
        for (final r in d.manpowerRows)
          if (r.skilled > 0 || r.unskilled > 0 || r.supervisors > 0)
            {
              'trade': r.trade.isNotEmpty ? r.trade : 'Site crew',
              'skilled': r.skilled,
              'unskilled': r.unskilled,
              'supervisors': r.supervisors,
            },
      ],
      'equipment_rows': [
        for (final e in d.equipmentRows)
          if (e.name.isNotEmpty)
            {
              'name': e.name,
              'equipment_type': e.equipmentType.isNotEmpty ? e.equipmentType : e.name,
              'quantity': e.quantity,
              'hours': e.hours,
              'ai_suggested': e.aiSuggested,
              'accepted': true,
            },
      ],
      'next_day_plans': [
        for (final line in d.nextDayPlanLines)
          {
            'planned_activity': line,
            'work_area': d.workArea.isNotEmpty ? d.workArea : d.activityName,
            'expected_quantity': 0,
            'required_manpower': '',
            'required_equipment': '',
            'remarks': 'From AI suggestions',
          },
        if (d.nextDayPlan.isNotEmpty && !d.nextDayPlanLines.contains(d.nextDayPlan))
          {
            'planned_activity': d.nextDayPlan,
            'work_area': d.workArea.isNotEmpty ? d.workArea : d.activityName,
            'expected_quantity': 0,
            'required_manpower': '',
            'required_equipment': '',
            'remarks': '',
          },
      ],
      'evidence_items': [
        {
          'kind': 'document',
          'file_name': 'ai_progress_analysis.json',
          'ai_status': 'suggested',
          'ai_confidence': d.aiConfidence,
          'ai_notes': d.aiWorkSummary,
          'ai_verified': false,
          if (d.evidenceLat != null) 'latitude': d.evidenceLat,
          if (d.evidenceLon != null) 'longitude': d.evidenceLon,
        },
      ],
    };
  }

  static Future<DprSaveResult> submitDraft(AuthService auth, DprDraft draft) async {
    if (auth.profile == null) {
      return const DprSaveResult(error: 'Not signed in.');
    }
    if (draft.projectId <= 0) {
      return const DprSaveResult(error: 'Project is missing for DPR.');
    }
    final payload = payloadFromDraft(draft);
    final res = await auth.authenticatedPost(
      ApiConfig.dprUrl,
      payload,
      timeout: const Duration(seconds: 60),
    );
    if (res == null) {
      return const DprSaveResult(error: 'Could not reach the server to save the DPR.');
    }
    if (res.statusCode != 201 && res.statusCode != 200) {
      return DprSaveResult(
        error: errorMessage(res, fallback: 'Could not create the DPR'),
      );
    }
    final body = decodeBody(res);
    final id = body is Map ? (body['id'] as num?)?.toInt() : null;
    return DprSaveResult(ok: true, id: id);
  }

  /// Prefer [draftFromAnalysis] + [submitDraft] so the engineer can edit on device.
  @Deprecated('Use draftFromAnalysis and submitDraft after mobile review')
  static Future<DprSaveResult> createFromAnalysis(
    AuthService auth, {
    required SiteTask task,
    required Map<String, dynamic> analysis,
    required String summary,
    required List<String> findings,
    required String remarks,
    required double progressPercent,
    ProjectMilestone? milestone,
    double? lat,
    double? lon,
  }) async {
    final draft = draftFromAnalysis(
      auth,
      task: task,
      analysis: analysis,
      summary: summary,
      findings: findings,
      remarks: remarks,
      progressPercent: progressPercent,
      milestone: milestone,
      lat: lat,
      lon: lon,
    );
    return submitDraft(auth, draft);
  }
}