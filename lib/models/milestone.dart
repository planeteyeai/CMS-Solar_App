/// A contract / WBS milestone from GET /api/projects-data/milestones/.
class ProjectMilestone {
  final String id;
  final int projectId;
  final String projectName;
  final String referenceNo;
  final String name;
  final String description;
  final String status;
  final String category;
  final String wbsCode;
  final int level;
  final bool isParent;
  final String parentRefId;
  final List<int> associatedActivities;
  final double weightage;
  final String? plannedStart;
  final String? plannedCompletion;
  final String? actualCompletion;
  final String responsibleEngineer;
  final String completionCriteria;

  const ProjectMilestone({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.referenceNo,
    required this.name,
    required this.description,
    required this.status,
    required this.category,
    required this.wbsCode,
    required this.level,
    required this.isParent,
    required this.parentRefId,
    required this.associatedActivities,
    required this.weightage,
    required this.plannedStart,
    required this.plannedCompletion,
    required this.actualCompletion,
    required this.responsibleEngineer,
    required this.completionCriteria,
  });

  bool get isCompleted {
    final s = status.toLowerCase();
    return s == 'completed' || s == 'done' || actualCompletion != null;
  }

  bool get isLeaf => !isParent;

  factory ProjectMilestone.fromJson(Map<String, dynamic> j) {
    final acts = <int>[];
    final raw = j['associated_activities'];
    if (raw is List) {
      for (final a in raw) {
        if (a is num) {
          acts.add(a.toInt());
        } else {
          final n = int.tryParse('$a');
          if (n != null) acts.add(n);
        }
      }
    }
    return ProjectMilestone(
      id: '${j['id'] ?? j['_id'] ?? ''}',
      projectId: _toInt(j['project_id'] ?? j['project']),
      projectName: _s(j['project_name']),
      referenceNo: _s(j['reference_no']),
      name: _s(j['milestone_name'] ?? j['name']),
      description: _s(j['description']),
      status: _s(j['status']).isEmpty ? 'Pending' : _s(j['status']),
      category: _s(j['category']),
      wbsCode: _s(j['wbs_code']),
      level: _toInt(j['level']),
      isParent: j['is_parent'] == true,
      parentRefId: _s(j['parent_ref_id']),
      associatedActivities: acts,
      weightage: (j['weightage'] is num) ? (j['weightage'] as num).toDouble() : 0,
      plannedStart: _date(j['planned_start']),
      plannedCompletion: _date(j['planned_completion']),
      actualCompletion: _date(j['actual_completion']),
      responsibleEngineer: _s(j['responsible_engineer']),
      completionCriteria: _s(j['completion_criteria']),
    );
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  static String _s(dynamic v) {
    final s = v?.toString().trim() ?? '';
    return s == 'null' ? '' : s;
  }

  static String? _date(dynamic v) {
    final s = _s(v);
    return s.isEmpty ? null : s;
  }
}
