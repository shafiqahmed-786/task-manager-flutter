import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  DateTime? _selectedDate;
  TaskStatus _selectedStatus = TaskStatus.todo;
  String? _blockedByTaskId;

  bool _isLoading = false;

  // ✅ Draft Keys
  static const String _draftTitle = "draft_title";
  static const String _draftDesc = "draft_desc";
  static const String _draftDate = "draft_date";
  static const String _draftStatus = "draft_status";
  static const String _draftBlocked = "draft_blocked";

  // ✅ INIT STATE
  @override
  void initState() {
    super.initState();

    final task = widget.task;

    if (task != null) {
      _titleController.text = task.title;
      _descController.text = task.description;
      _selectedDate = task.dueDate;
      _selectedStatus = task.status;
      _blockedByTaskId = task.blockedByTaskId;
    }

    _loadDraft(); // ✅ Load draft
  }

  // 📥 Load Draft
  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();

    if (widget.task != null) return;

    setState(() {
      _titleController.text = prefs.getString(_draftTitle) ?? '';
      _descController.text = prefs.getString(_draftDesc) ?? '';

      final dateString = prefs.getString(_draftDate);
      if (dateString != null) {
        _selectedDate = DateTime.parse(dateString);
      }

      final statusIndex = prefs.getInt(_draftStatus);
      if (statusIndex != null) {
        _selectedStatus = TaskStatus.values[statusIndex];
      }

      _blockedByTaskId = prefs.getString(_draftBlocked);
    });
  }

  // 💾 Save Draft
  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_draftTitle, _titleController.text);
    await prefs.setString(_draftDesc, _descController.text);

    if (_selectedDate != null) {
      await prefs.setString(_draftDate, _selectedDate!.toIso8601String());
    }

    await prefs.setInt(_draftStatus, _selectedStatus.index);

    if (_blockedByTaskId != null) {
      await prefs.setString(_draftBlocked, _blockedByTaskId!);
    }
  }

  // 🧹 Clear Draft
  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_draftTitle);
    await prefs.remove(_draftDesc);
    await prefs.remove(_draftDate);
    await prefs.remove(_draftStatus);
    await prefs.remove(_draftBlocked);
  }

  // 📅 Date Picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _saveDraft(); // ✅ persist
    }
  }

  // 💾 Save / Update Task
  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a due date")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (widget.task == null) {
      final newTask = Task(
        id: generateId(),
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        dueDate: _selectedDate!,
        status: _selectedStatus,
        blockedByTaskId: _blockedByTaskId,
      );

      await ref.read(taskProvider.notifier).addTask(newTask);
    } else {
      final updatedTask = Task(
        id: widget.task!.id,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        dueDate: _selectedDate!,
        status: _selectedStatus,
        blockedByTaskId: _blockedByTaskId,
      );

      await ref.read(taskProvider.notifier).updateTask(updatedTask);
    }

    await _clearDraft(); // ✅ clear draft after success

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);
    final isEdit = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Task" : "Create Task"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 📝 Title
              TextFormField(
                controller: _titleController,
                onChanged: (_) => _saveDraft(),
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Title is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // 📝 Description
              TextFormField(
                controller: _descController,
                onChanged: (_) => _saveDraft(),
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Description is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // 📅 Date Picker
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDate == null
                          ? "No date selected"
                          : "Due: ${_selectedDate!.toLocal().toString().split(' ')[0]}",
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _pickDate,
                    child: const Text("Select Date"),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 🔽 Status Dropdown
              DropdownButtonFormField<TaskStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(),
                ),
                items: TaskStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                  _saveDraft();
                },
              ),

              const SizedBox(height: 16),

              // 🔗 Blocked By Dropdown
              DropdownButtonFormField<String>(
                value: _blockedByTaskId,
                decoration: const InputDecoration(
                  labelText: "Blocked By (optional)",
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text("None"),
                  ),
                  ...tasks
                      .where((t) => t.id != widget.task?.id)
                      .map((task) {
                    return DropdownMenuItem(
                      value: task.id,
                      child: Text(task.title),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _blockedByTaskId = value;
                  });
                  _saveDraft();
                },
              ),

              const SizedBox(height: 24),

              // 💾 Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEdit ? "Update Task" : "Save Task"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}