import 'package:flutter/material.dart';
import '../core/services/task_service.dart';
import '../../theme/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  int importance = 3;
  int difficulty = 1;
  int urgency = 2;
  int selectedDeadline = 0;

  final _titleController = TextEditingController();

  String importanceLabel(int v) =>
      ['', 'Low', 'Below Avg', 'Medium', 'High', 'Critical'][v];

  String difficultyLabel(int v) =>
      ['', 'Easy', 'Normal', 'Hard', 'Very Hard', 'Expert'][v];

  String urgencyLabel(int v) =>
      ['', 'Low', 'Med-Low', 'Medium', 'High', 'Critical'][v];

  Color ratingColor(int v) {
    if (v <= 2) return AppTheme.accentGreen;
    if (v == 3) return AppTheme.primary;
    if (v == 4) return AppTheme.mediumPriority;
    return AppTheme.highPriority;
  }

  double get previewScore =>
      ((importance + urgency) / difficulty);

  
  String generateDeadline() {
    final now = DateTime.now();

    if (selectedDeadline == 0) {
      return now.toIso8601String();
    } else if (selectedDeadline == 1) {
      return now.add(const Duration(days: 1)).toIso8601String();
    } else {
      return now.add(const Duration(days: 7)).toIso8601String();
    }
  }

  Future<void> addTask() async {
    if (_titleController.text.isEmpty) return;

    try {
      await TaskService.createTask(
        title: _titleController.text,
        importance: importance,
        difficulty: difficulty,
        urgency: urgency,
        deadline: generateDeadline(),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: Column(
        children: [
          /// HEADER
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Add New Task',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ]),
              ),
            ),
          ),

          /// BODY
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                children: [

                  /// TITLE INPUT
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _titleController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'What needs to be done?',
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// SCORE PREVIEW
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppTheme.primary, Color(0xFF8B7CF8)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text('🤖', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Priority Score Preview',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        Text(
                          previewScore.toStringAsFixed(1),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  _RatingCard(
                      label: "Importance",
                      value: importance,
                      valueLabel: importanceLabel(importance),
                      valueColor: ratingColor(importance),
                      onChanged: (v) =>
                          setState(() => importance = v)),

                  const SizedBox(height: 10),

                  _RatingCard(
                      label: "Difficulty",
                      value: difficulty,
                      valueLabel: difficultyLabel(difficulty),
                      valueColor: ratingColor(difficulty),
                      onChanged: (v) =>
                          setState(() => difficulty = v)),

                  const SizedBox(height: 10),

                  _RatingCard(
                      label: "Urgency",
                      value: urgency,
                      valueLabel: urgencyLabel(urgency),
                      valueColor: ratingColor(urgency),
                      onChanged: (v) =>
                          setState(() => urgency = v)),

                  const SizedBox(height: 14),

                  /// DEADLINE
                  Row(
                    children: [
                      _DeadlineChip(
                          label: "Today",
                          isActive: selectedDeadline == 0,
                          onTap: () =>
                              setState(() => selectedDeadline = 0)),
                      const SizedBox(width: 10),
                      _DeadlineChip(
                          label: "Tomorrow",
                          isActive: selectedDeadline == 1,
                          onTap: () =>
                              setState(() => selectedDeadline = 1)),
                      const SizedBox(width: 10),
                      _DeadlineChip(
                          label: "Next Week",
                          isActive: selectedDeadline == 2,
                          onTap: () =>
                              setState(() => selectedDeadline = 2)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  /// ADD BUTTON
                  GestureDetector(
                    onTap: addTask,
                    child: Container(
                      width: double.infinity,
                      padding:
                          const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [
                          AppTheme.primary,
                          AppTheme.primaryDark
                        ]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text(
                          '✚ Add Task',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// RATING CARD
class _RatingCard extends StatelessWidget {
  final String label;
  final String valueLabel;
  final int value;
  final Color valueColor;
  final ValueChanged<int> onChanged;

  const _RatingCard({
    required this.label,
    required this.value,
    required this.valueLabel,
    required this.valueColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(valueLabel,
                  style: TextStyle(color: valueColor)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(5, (i) {
              final active = i < value;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(i + 1),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 3),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.primary
                          : Colors.grey.shade200,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: Center(
                        child: Text('${i + 1}',
                            style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : Colors.black))),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// DEADLINE CHIP
class _DeadlineChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _DeadlineChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
                isActive ? const Color(0xFFEDE9FF) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isActive
                    ? AppTheme.primary
                    : Colors.grey),
          ),
          child: Center(child: Text(label)),
        ),
      ),
    );
  }
}