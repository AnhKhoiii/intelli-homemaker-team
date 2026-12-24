import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/task_assignee.dart';
import '../../domain/task_draft.dart';
import '../../domain/task_item.dart';
import 'task_assignee_dropdown.dart';

class TaskForm extends StatefulWidget {
  const TaskForm({
    super.key,
    this.initialTask,
    required this.currentScope,
    required this.availableAssignees,
    required this.onClose,
    required this.onSave,
  });

  final TaskItem? initialTask;
  final TaskScope currentScope;
  final List<TaskAssignee> availableAssignees;
  final VoidCallback onClose;
  final Future<void> Function(TaskDraft draft) onSave;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  late TextEditingController _titleController;
  late TextEditingController _qtyController;
  late String _selectedUnit;
  DateTime? _selectedDate;
  TaskAssignee? _selectedAssignee;
  bool _isSubmitting = false;
  String? _errorMessage;

  final List<String> _units = ['cái', 'hộp', 'chai', 'gói', 'g', 'kg', 'L'];

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _qtyController = TextEditingController(
      text: task?.quantity != null
          ? (task!.quantity! % 1 == 0
                ? task.quantity!.toInt().toString()
                : task.quantity!.toString())
          : '',
    );
    _selectedUnit = task?.unit ?? 'cái';
    if (!_units.contains(_selectedUnit)) {
      _units.insert(0, _selectedUnit);
    }
    _selectedDate = task?.dueDate;

    if (widget.currentScope == TaskScope.family) {
      if (task?.assignee != null) {
        _selectedAssignee = widget.availableAssignees.firstWhere(
          (a) => a.id == task!.assignee!.id,
          orElse: () => task!.assignee!,
        );
      } else if (widget.availableAssignees.isNotEmpty) {
        _selectedAssignee = widget.availableAssignees.first;
      }
    } else {
      _selectedAssignee = null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? now;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  String get _formattedDate {
    if (_selectedDate == null) return 'Không có hạn';
    return '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}';
  }

  String _messageFor(TaskInputIssue issue) => switch (issue) {
    TaskInputIssue.emptyTitle => 'Vui lòng nhập tên công việc',
    TaskInputIssue.invalidQuantity => 'Số lượng phải là số dương',
  };

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final qtyText = _qtyController.text.trim();
    final double? qty = qtyText.isEmpty
        ? null
        : (double.tryParse(qtyText) ?? double.nan);
    final issue = findTaskInputIssue(title: title, quantity: qty);
    if (issue != null) {
      setState(() => _errorMessage = _messageFor(issue));
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final draft = TaskDraft(
        title: title,
        scope: widget.currentScope,
        quantity: qty,
        unit: qty != null ? _selectedUnit : null,
        dueDate: _selectedDate,
        assignee: widget.currentScope == TaskScope.family
            ? _selectedAssignee
            : null,
      );
      await widget.onSave(draft);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'Không thể lưu công việc: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.initialTask != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUpdate ? 'Sửa công việc' : 'Thêm công việc',
                    style: const TextStyle(
                      fontSize: 21.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                'Tên công việc',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Ví dụ: Mua sữa chua Hy Lạp',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Số lượng (tùy chọn)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Đơn vị',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedUnit,
                          items: _units
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedUnit = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hạn hoàn thành (tùy chọn)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  if (_selectedDate != null)
                    TextButton(
                      onPressed: () => setState(() => _selectedDate = null),
                      child: const Text(
                        'Xóa ngày',
                        style: TextStyle(fontSize: 12, color: AppColors.danger),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: ValueKey(_formattedDate),
                initialValue: _formattedDate,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  suffixIcon: Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (widget.currentScope == TaskScope.family) ...[
                const SizedBox(height: 16),
                const Text(
                  'Người thực hiện',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                TaskAssigneeDropdown(
                  selectedAssignee: _selectedAssignee,
                  assignees: widget.availableAssignees,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedAssignee = val);
                  },
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(isUpdate ? 'Lưu thay đổi' : 'Thêm công việc'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
