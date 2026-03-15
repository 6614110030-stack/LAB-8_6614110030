import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _selectedDate;
  TaskPriority _selectedPriority = TaskPriority.medium; // Default value

  // 🔥 1. เพิ่มรายการ Emoji และตัวแปรเก็บค่าที่เลือก
  final List<String> _emojis = [
    '📝',
    '🛒',
    '💻',
    '💪',
    '🏠',
    '💊',
    '✈️',
    '🎮',
    '🍔',
    '🎉',
  ];
  String _selectedEmoji = '📝';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ฟังก์ชันเลือกวันที่
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final task = Task.create(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _selectedDate,
        priority: _selectedPriority,
        emoji: _selectedEmoji, // 🔥 2. ส่ง Emoji ที่เลือกไปบันทึก
      );
      Navigator.of(context).pop(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('เพิ่มงานใหม่ ✨'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          // ใช้ ScrollView เผื่อคีย์บอร์ดบัง
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔥 3. เพิ่มส่วนเลือก Emoji ไว้ด้านบนสุด
              Center(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: _emojis.map((e) {
                    final isSelected = _selectedEmoji == e;
                    return InkWell(
                      onTap: () => setState(() => _selectedEmoji = e),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.blue.shade100
                              : Colors.grey.shade100,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.blue, width: 2)
                              : null,
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 22)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'ชื่องาน',
                  hintText: 'เช่น ส่งโปรเจกต์ Flutter',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'ระบุชื่อหน่อย' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'รายละเอียด',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // ส่วนเลือกวันที่
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        _selectedDate == null
                            ? 'กำหนดวันส่ง'
                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                      ),
                    ),
                  ),
                  if (_selectedDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () => setState(() => _selectedDate = null),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              const Text(
                'ความสำคัญ:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // ส่วนเลือก Priority
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: TaskPriority.values.map((priority) {
                  return ChoiceChip(
                    label: Text(priority.name.toUpperCase()),
                    selected: _selectedPriority == priority,
                    onSelected: (selected) {
                      if (selected)
                        setState(() => _selectedPriority = priority);
                    },
                    // สีตามความสำคัญ
                    selectedColor: priority == TaskPriority.high
                        ? Colors.red.shade100
                        : (priority == TaskPriority.medium
                              ? Colors.orange.shade100
                              : Colors.green.shade100),
                    labelStyle: TextStyle(
                      color: _selectedPriority == priority
                          ? Colors.black
                          : Colors.grey,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(onPressed: _submit, child: const Text('บันทึก')),
      ],
    );
  }
}
