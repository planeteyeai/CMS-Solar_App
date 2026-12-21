import '../config/api_config.dart';
import '../models/milestone.dart';
import 'api_helpers.dart';
import 'auth_service.dart';

class MilestoneException implements Exception {
  final String message;
  const MilestoneException(this.message);
  @override
  String toString() => message;
}

/// Live milestones from the hosted Milestone Center (updated by superadmin).
class MilestoneApi {
  MilestoneApi._();

  static Future<List<ProjectMilestone>> fetch(
    AuthService auth, {
    int? projectId,
  }) async {
    final qp = <String, String>{};
    if (projectId != null && projectId > 0) qp['project'] = '$projectId';
    final uri = Uri.parse(ApiConfig.milestonesUrl).replace(
      queryParameters: qp.isEmpty ? null : qp,
    );
    final res = await auth.authenticatedGet(uri.toString());
    if (res == null) {
      throw const MilestoneException('Could not reach the server for milestones.');
    }
    if (res.statusCode == 404 || res.statusCode == 503) return const [];
    if (res.statusCode != 200) {
      throw MilestoneException(
        errorMessage(res, fallback: 'Could not load milestones'),
      );
    }
    final decoded = decodeBody(res);
    final list = decoded is List
        ? decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : extractList(decoded, keys: const ['results', 'data', 'milestones']);
    return list.map(ProjectMilestone.fromJson).toList();
  }

  /// Leaf milestones for a project (parents are WBS folders, not work items).
  static Future<List<ProjectMilestone>> fetchWorkItems(
    AuthService auth, {
    required int projectId,
  }) async {
    final all = await fetch(auth, projectId: projectId);
    final leaves = all.where((m) => m.isLeaf && m.name.isNotEmpty).toList();
    leaves.sort((a, b) {
      final aw = a.wbsCode.compareTo(b.wbsCode);
      if (aw != 0) return aw;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return leaves;
  }
}
