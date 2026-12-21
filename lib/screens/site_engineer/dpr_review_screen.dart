import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/dpr_draft.dart';
import '../../services/auth_service.dart';
import '../../services/dpr_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_kit.dart';

/// F06 DPR form pre-filled from AI photo analysis — engineer edits, then submits.
class DprReviewScreen extends StatefulWidget {
  final DprDraft initial;

  const DprReviewScreen({super.key, required this.initial});

  @override
  State<DprReviewScreen> createState() => _DprReviewScreenState();
}

class _DprReviewScreenState extends State<DprReviewScreen> {
  late DprDraft _d;
  bool _submitting = false;
  String? _error;

  late final TextEditingController _projectCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _jobCtrl;
  late final TextEditingController _contractorCtrl;
  late final TextEditingController _siteCtrl;
  late final TextEditingController _workAreaCtrl;
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _supervisorCtrl;
  late final TextEditingController _equipSummaryCtrl;
  late final TextEditingController _activityCtrl;
  late final TextEditingController _deliverablesCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _nextDayCtrl;
  late final TextEditingController _activityRemarksCtrl;
  late final TextEditingController _visibleCountCtrl;
  late final TextEditingController _delayReasonCtrl;

  @override
  void initState() {
    super.initState();
    _d = widget.initial;
    _projectCtrl = TextEditingController(text: _d.projectName);
    _dateCtrl = TextEditingController(text: _d.reportDate);
    _jobCtrl = TextEditingController(text: _d.jobNo);
    _contractorCtrl = TextEditingController(text: _d.contractorName);
    _siteCtrl = TextEditingController(text: _d.siteLocation);
    _workAreaCtrl = TextEditingController(text: _d.workArea);
    _summaryCtrl = TextEditingController(text: _d.aiWorkSummary);
    _supervisorCtrl = TextEditingController(text: _d.supervisorRemarks);
    _equipSummaryCtrl = TextEditingController(text: _d.equipmentUsedSummary);
    _activityCtrl = TextEditingController(text: _d.activityName);
    _deliverablesCtrl = TextEditingController(text: _d.deliverables);
    _targetCtrl = TextEditingController(text: _formatNum(_d.targetAchieved));
    _nextDayCtrl = TextEditingController(text: _d.nextDayPlan);
    _activityRemarksCtrl = TextEditingController(text: _d.activityRemarks);
    _visibleCountCtrl = TextEditingController(
      text: _d.visibleWorkCount != null ? '${_d.visibleWorkCount}' : '',
    );
    _delayReasonCtrl = TextEditingController(text: _d.delayReason);
  }

  String _formatNum(double v) {
    if (v == v.roundToDouble()) return '${v.round()}';
    return v.toString();
  }

  @override
  void dispose() {
    for (final c in [
      _projectCtrl,
      _dateCtrl,
      _jobCtrl,
      _contractorCtrl,
      _siteCtrl,
      _workAreaCtrl,
      _summaryCtrl,
      _supervisorCtrl,
      _equipSummaryCtrl,
      _activityCtrl,
      _deliverablesCtrl,
      _targetCtrl,
      _nextDayCtrl,
      _activityRemarksCtrl,
      _visibleCountCtrl,
      _delayReasonCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncFromFields() {
    _d
      ..projectName = _projectCtrl.text.trim()
      ..reportDate = _dateCtrl.text.trim()
      ..jobNo = _jobCtrl.text.trim()
      ..contractorName = _contractorCtrl.text.trim()
      ..siteLocation = _siteCtrl.text.trim()
      ..workArea = _workAreaCtrl.text.trim()
      ..aiWorkSummary = _summaryCtrl.text.trim()
      ..supervisorRemarks = _supervisorCtrl.text.trim()
      ..equipmentUsedSummary = _equipSummaryCtrl.text.trim()
      ..activityName = _activityCtrl.text.trim()
      ..deliverables = _deliverablesCtrl.text.trim()
      ..targetAchieved = double.tryParse(_targetCtrl.text.replaceAll(',', '')) ?? 0
      ..nextDayPlan = _nextDayCtrl.text.trim()
      ..activityRemarks = _activityRemarksCtrl.text.trim()
      ..visibleWorkCount = int.tryParse(_visibleCountCtrl.text.replaceAll(',', ''))
      ..delayReason = _delayReasonCtrl.text.trim();
  }

  Future<void> _pickDate() async {
    final parts = _dateCtrl.text.split('-');
    var initial = DateTime.now();
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        initial = DateTime(y, m, d);
      }
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _dateCtrl.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    _syncFromFields();
    if (_d.reportDate.isEmpty) {
      setState(() => _error = 'Report date is required.');
      return;
    }
    if (_d.workArea.isEmpty && _d.activityName.isEmpty) {
      setState(() => _error = 'Work area or activity name is required.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final auth = context.read<AuthService>();
    final res = await DprApi.submitDraft(auth, _d);
    if (!mounted) return;
    if (res.ok) {
      Navigator.pop(context, res.id);
      return;
    }
    setState(() {
      _submitting = false;
      _error = res.error ?? 'Could not submit the DPR.';
    });
  }

  InputDecoration _deco(String label, {String? hint, bool ai = false}) => InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: ai
            ? Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(Icons.auto_awesome_rounded, size: 18, color: AppTheme.aiColor),
              )
            : null,
        suffixIconConstraints: ai ? const BoxConstraints(minWidth: 32) : null,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Daily Progress Report'),
        actions: [
          TextButton(
            onPressed: _submitting ? null : () => Navigator.pop(context),
            child: const Text('SKIP'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          AppCard(
            borderColor: AppTheme.aiColor.withOpacity(0.4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: AppTheme.aiColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Filled from your photo analysis. Review every field, edit as needed, then submit to the server (same F06 form as the web app).',
                    style: TextStyle(color: AppTheme.textSecondary, height: 1.45, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded, color: Color(0xFFFF5252), size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!, style: TextStyle(color: AppTheme.textPrimary))),
                ],
              ),
            ),
          ],
          const SectionTitle('Report header'),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _projectCtrl,
                  readOnly: true,
                  decoration: _deco('Project'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dateCtrl,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: _deco('Report date (YYYY-MM-DD)'),
                      ),
                    ),
                    IconButton(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: _jobCtrl, decoration: _deco('Job no.')),
                const SizedBox(height: 12),
                TextField(controller: _contractorCtrl, decoration: _deco('Contractor')),
                const SizedBox(height: 12),
                TextField(controller: _siteCtrl, decoration: _deco('Site location')),
                const SizedBox(height: 12),
                TextField(controller: _workAreaCtrl, decoration: _deco('Work area', ai: true)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _d.shift == 'Night' ? 'Night' : 'Day',
                  decoration: _deco('Shift'),
                  items: const [
                    DropdownMenuItem(value: 'Day', child: Text('Day')),
                    DropdownMenuItem(value: 'Night', child: Text('Night')),
                  ],
                  onChanged: (v) => setState(() => _d.shift = v ?? 'Day'),
                ),
              ],
            ),
          ),
          const SectionTitle('Work summary'),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _summaryCtrl,
                  minLines: 3,
                  maxLines: 8,
                  decoration: _deco('AI work summary', ai: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _supervisorCtrl,
                  minLines: 2,
                  maxLines: 5,
                  decoration: _deco('Supervisor remarks'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _equipSummaryCtrl,
                  decoration: _deco('Equipment used (summary)', ai: true),
                ),
              ],
            ),
          ),
          const SectionTitle('Activity line'),
          AppCard(
            child: Column(
              children: [
                TextField(controller: _activityCtrl, decoration: _deco('Activity', ai: true)),
                const SizedBox(height: 12),
                TextField(
                  controller: _deliverablesCtrl,
                  minLines: 3,
                  maxLines: 8,
                  decoration: _deco('Deliverables / findings', ai: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _targetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _deco('Target achieved (qty or %)', ai: true),
                ),
                const SizedBox(height: 12),
                TextField(controller: _nextDayCtrl, decoration: _deco('Next day plan', ai: true)),
                const SizedBox(height: 12),
                TextField(
                  controller: _activityRemarksCtrl,
                  minLines: 2,
                  maxLines: 5,
                  decoration: _deco('Activity remarks'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _visibleCountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _deco('Visible work count', ai: true),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visible work confirmed'),
                  value: _d.visibleWorkConfirmed,
                  onChanged: (v) => setState(() => _d.visibleWorkConfirmed = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Activity delayed'),
                  value: _d.isDelayed,
                  onChanged: (v) => setState(() => _d.isDelayed = v),
                ),
                if (_d.isDelayed)
                  TextField(
                    controller: _delayReasonCtrl,
                    decoration: _deco('Delay reason'),
                  ),
              ],
            ),
          ),
          if (_d.materialLines.isNotEmpty) ...[
            const SectionTitle('Materials (from AI quantities)'),
            AppCard(
              child: Column(
                children: [
                  for (var i = 0; i < _d.materialLines.length; i++) ...[
                    if (i > 0) const Divider(height: 24),
                    _MaterialEditor(
                      line: _d.materialLines[i],
                      onChanged: () => setState(() {}),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_d.manpowerRows.isNotEmpty) ...[
            const SectionTitle('Manpower'),
            AppCard(
              child: Column(
                children: [
                  for (final row in _d.manpowerRows) ...[
                    TextField(
                      readOnly: true,
                      controller: TextEditingController(text: row.trade),
                      decoration: _deco('Trade', ai: true),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: '${row.skilled}',
                            keyboardType: TextInputType.number,
                            decoration: _deco('Skilled'),
                            onChanged: (v) => row.skilled = int.tryParse(v) ?? 0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            initialValue: '${row.unskilled}',
                            keyboardType: TextInputType.number,
                            decoration: _deco('Unskilled'),
                            onChanged: (v) => row.unskilled = int.tryParse(v) ?? 0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            initialValue: '${row.supervisors}',
                            keyboardType: TextInputType.number,
                            decoration: _deco('Supervisors'),
                            onChanged: (v) => row.supervisors = int.tryParse(v) ?? 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 12 + MediaQuery.of(context).padding.bottom * 0),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_submitting ? 'SUBMITTING DPR…' : 'SUBMIT DPR'),
            ),
          ),
        ),
      ),
    );
  }
}

class _MaterialEditor extends StatelessWidget {
  final DprMaterialLine line;
  final VoidCallback onChanged;

  const _MaterialEditor({required this.line, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          initialValue: line.materialName,
          decoration: const InputDecoration(labelText: 'Material'),
          onChanged: (v) {
            line.materialName = v;
            onChanged();
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: line.quantityConsumed == line.quantityConsumed.roundToDouble()
                    ? '${line.quantityConsumed.round()}'
                    : '${line.quantityConsumed}',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Qty consumed'),
                onChanged: (v) {
                  line.quantityConsumed = double.tryParse(v.replaceAll(',', '')) ?? 0;
                  onChanged();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                initialValue: line.unit,
                decoration: const InputDecoration(labelText: 'Unit'),
                onChanged: (v) {
                  line.unit = v;
                  onChanged();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}