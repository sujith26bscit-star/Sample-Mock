import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/models/work_record.dart';
import '../state/mendora_controller.dart';

class AddWorkSheet extends StatefulWidget {
  const AddWorkSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final MendoraController controller;
  final WorkRecord? existing;

  @override
  State<AddWorkSheet> createState() => _AddWorkSheetState();
}

class _AddWorkSheetState extends State<AddWorkSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _minutesController;
  late final TextEditingController _savingsController;
  late final TextEditingController _notesController;
  late String _selectedTopicId;
  late RepairStatus _selectedStatus;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _minutesController = TextEditingController(
      text: (existing?.durationMinutes ?? 25).toString(),
    );
    _savingsController = TextEditingController(
      text: existing != null ? existing.costSaved.round().toString() : '60',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedTopicId =
        existing?.topicId ?? widget.controller.topics.first.id;
    _selectedStatus = existing?.status ?? RepairStatus.completed;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _minutesController.dispose();
    _savingsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final title = _titleController.text.trim();
    final minutes =
        (int.tryParse(_minutesController.text.trim()) ?? 25).clamp(1, 999);
    final savings =
        (double.tryParse(_savingsController.text.trim()) ?? 0).clamp(0, 99999).toDouble();
    final notes = _notesController.text.trim();

    if (_isEditing) {
      widget.controller.updateWorkRecord(
        widget.existing!.copyWith(
          title: title,
          topicId: _selectedTopicId,
          status: _selectedStatus,
          durationMinutes: minutes,
          costSaved: savings,
          notes: notes,
        ),
      );
    } else {
      widget.controller.addCustomWork(
        title: title,
        topicId: _selectedTopicId,
        status: _selectedStatus,
        durationMinutes: minutes,
        costSaved: savings,
        notes: notes,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Repair Record' : 'Log a Repair',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Repair title',
                  hintText: 'e.g., Tightened kitchen cabinet hinge',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a short title (at least 3 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedTopicId,
                decoration: const InputDecoration(labelText: 'Topic'),
                items: [
                  for (final topic in widget.controller.topics)
                    DropdownMenuItem(
                      value: topic.id,
                      child: Text(topic.name),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedTopicId = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<RepairStatus>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final status in RepairStatus.values)
                    DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minutesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _savingsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Est. saved (\$)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Tools used, part size, or follow-up reminder',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save Changes' : 'Add to Work Log'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
