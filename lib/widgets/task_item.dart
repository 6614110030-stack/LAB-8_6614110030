import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskItem extends StatelessWidget {
  final Task task;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;
  final Key? key;
  final int index; // 1. เพิ่มตัวรับ index

  const TaskItem({
    this.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.index, // 2. รับค่า index เข้ามา
  }) : super(key: key);

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: _getPriorityColor(task.priority), width: 6),
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),

          // 🔥 จุดที่แก้ไข: เปลี่ยนจาก Checkbox อย่างเดียว เป็น Row (Checkbox + Emoji)
          leading: Row(
            mainAxisSize:
                MainAxisSize.min, // สำคัญมาก! เพื่อไม่ให้กินพื้นที่เกิน
            children: [
              Checkbox(
                value: task.isCompleted,
                onChanged: onToggle,
                activeColor: _getPriorityColor(task.priority),
                shape: const CircleBorder(),
              ),
              const SizedBox(width: 8),
              // ส่วนแสดงผล Emoji
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  task.emoji, // ดึงค่าจาก Model มาโชว์
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),

          title: Text(
            task.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? Colors.grey : Colors.black87,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description.isNotEmpty)
                Text(
                  task.description,
                  style: TextStyle(color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (task.dueDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      size: 14,
                      color: Colors.blue.shade400,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ปุ่มลบ
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: onDelete,
                tooltip: 'ลบ',
              ),
              const SizedBox(width: 4),

              // ปุ่มลากย้ายตำแหน่ง (Drag Handle)
              ReorderableDragStartListener(
                index: index, // ส่ง index ให้มันรู้ว่าลากตัวไหน
                child: const Icon(Icons.drag_handle, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
