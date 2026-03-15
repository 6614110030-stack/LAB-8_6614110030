import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_dialog.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // 🔥 1. อัปเดตข้อมูลตัวอย่าง ใส่ Emoji ให้ครบ
  final List<Task> _tasks = [
    Task.create(
      title: 'ส่งงาน Final',
      description: 'วิชา Mobile App',
      priority: TaskPriority.high,
      emoji: '💻', // ใส่คอมพิวเตอร์
    ),
    Task.create(
      title: 'ซื้อของเข้าบ้าน',
      description: 'นม, ไข่, ขนมปัง',
      priority: TaskPriority.low,
      emoji: '🛒', // ใส่รถเข็น
    ),
    Task.create(
      title: 'ออกกำลังกาย',
      priority: TaskPriority.medium,
      emoji: '💪', // ใส่กล้าม
    ),
  ];

  void _addTask(Task task) {
    setState(() => _tasks.insert(0, task));
  }

  void _toggleTask(int index, bool? value) {
    if (value == null) return;
    setState(() => _tasks[index] = _tasks[index].copyWith(isCompleted: value));
  }

  // ฟังก์ชันถามยืนยันก่อนลบ
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ลบรายการนี้?'),
        content: Text('ต้องการลบ "${_tasks[index].title}" ใช่ไหม?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () {
              _deleteTask(index);
              Navigator.of(ctx).pop();
            },
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }

  void _deleteTask(int index) {
    final deletedTask = _tasks[index];
    setState(() => _tasks.removeAt(index));

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบ "${deletedTask.title}" แล้ว'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _tasks.insert(index, deletedTask)),
        ),
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) newIndex -= 1;
      final Task item = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, item);
    });
  }

  Future<void> _showAddTaskDialog() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (context) => const AddTaskDialog(),
    );
    if (task != null) _addTask(task);
  }

  double get _progress {
    if (_tasks.isEmpty) return 0;
    final completed = _tasks.where((t) => t.isCompleted).length;
    return completed / _tasks.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text(
          'My Tasks 📝',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ความคืบหน้า',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${(_progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.purpleAccent,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist_rtl,
                          size: 80,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'ว่างเปล่า... สบายจัง! 🍃',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    // 🔥 ปิดการลากแบบ Default เพื่อให้กดปุ่มลบได้ง่าย
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.only(top: 10, bottom: 80),
                    itemCount: _tasks.length,
                    onReorder: _onReorder,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      return Dismissible(
                        key: Key('dismissible_${task.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade400,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteTask(index),
                        child: TaskItem(
                          key: ValueKey(task.id),
                          task: task,
                          index: index, // ส่ง index ไปให้ TaskItem
                          onToggle: (val) => _toggleTask(index, val),
                          onDelete: () => _confirmDelete(index),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
        backgroundColor: Colors.purpleAccent,
        foregroundColor: Colors.white,
      ),
    );
  }
}
