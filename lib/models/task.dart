enum TaskPriority { low, medium, high }

class Task {
  final String id;
  String title;
  String description;
  bool isCompleted;
  final DateTime createdAt;
  DateTime? dueDate; // วันกำหนดส่ง
  TaskPriority priority; // ระดับความสำคัญ
  String emoji; // 🔥 1. เพิ่ม: ตัวแปรเก็บอีโมจิ

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    DateTime? createdAt,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.emoji = '📝', // 🔥 2. เพิ่ม: กำหนดค่าเริ่มต้นเป็นรูปสมุดจด
  }) : createdAt = createdAt ?? DateTime.now();

  factory Task.create({
    required String title,
    String description = '',
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    String emoji = '📝', // 🔥 3. เพิ่ม: รับค่าอีโมจิมาตอนสร้าง
  }) {
    return Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      emoji: emoji, // 🔥 4. ส่งค่าไปที่ Constructor หลัก
    );
  }

  Task copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    TaskPriority? priority,
    String? emoji, // 🔥 5. เพิ่ม: ให้รองรับการแก้ไขอีโมจิ
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      emoji:
          emoji ??
          this.emoji, // 🔥 6. ถ้ามีการส่งค่าใหม่มาให้ใช้ค่าใหม่ ถ้าไม่มีใช้ค่าเดิม
    );
  }
}
