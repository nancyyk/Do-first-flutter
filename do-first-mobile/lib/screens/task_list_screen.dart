import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme/app_theme.dart';
import '../core/services/session_service.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'complete_screen.dart';
import 'focus_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => TaskListScreenState(); // 🔥 FIX
}

class TaskListScreenState extends State<TaskListScreen> {
  // 🔥 FIX (hapus _)
  List<Task> tasks = [];
  bool loading = true;
  String searchQuery = "";
  String sortBy = "None";

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    final token = await SessionService.getToken();
    final res = await http.get(
      Uri.parse("http://localhost:3000/api/v1/tasks"),
      headers: {"Authorization": "Bearer $token"},
    );

    final List data = jsonDecode(res.body);

    setState(() {
      tasks = data.map((e) => Task.fromJson(e)).toList();
      loading = false;
    });
  }

  // ❌ tidak dipakai lagi
  Future<void> completeTask(Task task) async {}

  List<Task> _processTasks(List<Task> inputTasks) {
    List<Task> filtered = inputTasks.where((t) {
      return !t.isDone &&
          t.title.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    if (sortBy == "Score") {
      filtered.sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));
    }
    return filtered;
  }

  List<Task> get highTasks => _processTasks(
      tasks.where((t) => t.priority == TaskPriority.high).toList());
  List<Task> get mediumTasks => _processTasks(
      tasks.where((t) => t.priority == TaskPriority.medium).toList());
  List<Task> get lowTasks => _processTasks(
      tasks.where((t) => t.priority == TaskPriority.low).toList());

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4338CA),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()));
          fetchTasks();
        },
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: fetchTasks,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                children: [
                  if (highTasks.isNotEmpty)
                    _buildSection("HIGH PRIORITY", highTasks,
                        const Color(0xFFA52422), "${highTasks.length} TASKS"),
                  if (mediumTasks.isNotEmpty)
                    _buildSection("MEDIUM PRIORITY", mediumTasks,
                        const Color(0xFFB05E27), "${mediumTasks.length} TASKS"),
                  if (lowTasks.isNotEmpty)
                    _buildSection("LOW PRIORITY", lowTasks,
                        const Color(0xFF1E7D68), "${lowTasks.length} TASK"),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text("Do",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF3F37C9))),
                    Text("First",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF22C55E))),
                  ],
                ),
                GestureDetector(
                  onTap: () {},
                  child: const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFE5E7EB),
                    backgroundImage:
                        NetworkImage('https://i.pravatar.cc/150?img=3'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text("Your Tasks",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1)),
            const SizedBox(height: 15),
            Container(
              height: 48,
              decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12)),
              child: TextField(
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: const InputDecoration(
                  hintText: "Search tasks...",
                  prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _headerBtn(Icons.filter_list, "Clear", () {
                  setState(() {
                    searchQuery = "";
                    sortBy = "None";
                  });
                }),
                const SizedBox(width: 10),
                _headerBtn(Icons.swap_vert, "By Score", () {
                  setState(() => sortBy = "Score");
                }),
              ],
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
      String title, List<Task> data, Color color, String count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                      width: 5,
                      height: 20,
                      decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 10),
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: color,
                          fontSize: 14)),
                ],
              ),
              Text(count,
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        ...data.map((t) => _buildTaskCard(t)),
      ],
    );
  }

  Widget _buildTaskCard(Task task) {
    final Color pColor = task.priority == TaskPriority.high
        ? const Color(0xFFA52422)
        : task.priority == TaskPriority.medium
            ? const Color(0xFFB05E27)
            : const Color(0xFF1E7D68);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FocusScreen(task: task),
          ),
        ).then((result) {
          if (result == true) {
            fetchTasks(); // 🔥 refresh ONLY jika task selesai
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: pColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(Icons.timer, color: pColor, size: 24),
                ),
                const Spacer(),
                if (task.score != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "SCORE ${task.score!.toStringAsFixed(1)}",
                      style: const TextStyle(
                        color: Color(0xFFA52422),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 15),
            Text(task.title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF111827))),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(task.deadline ?? "No deadline",
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500)),
                const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBtn(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.black87),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
