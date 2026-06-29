import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class HomePageScreen extends StatelessWidget {
  const HomePageScreen({super.key});

  bool _isOverdue(DateTime dueDate, bool isCompleted) {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _confirmDelete(BuildContext context, String docId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            SizedBox(width: 10),
            Text('Delete Task'),
          ],
        ),
        content: Text('Are you sure you want to delete "$title"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AppFirebaseService().deleteTask(docId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = AppFirebaseService();
    final user = firebaseService.currentUser;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFEEF2F6),
              Colors.indigo.shade50.withValues(alpha: 0.4),
              const Color(0xFFF8FAFC),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Creative Header/AppBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Dashboard',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E293B),
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Organize your day efficiently',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.indigo.shade600,
                          ),
                        ),
                      ],
                    ),
                    // Elegant Logout Button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withValues(alpha: 0.08),
                            spreadRadius: 2,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.logout, color: Colors.indigo),
                        tooltip: 'Logout',
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text('Logout'),
                              content: const Text('Are you sure you want to log out?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.indigo,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Logout'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await firebaseService.signOut();
                          }
                        },
                      ),
                    )
                  ],
                ),
              ),

              // Task List Content
              Expanded(
                child: user == null
                    ? const Center(child: Text('User not logged in.'))
                    : StreamBuilder<QuerySnapshot>(
                        stream: firebaseService.getTasksStream(user.uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Text(
                                  'Error loading tasks. Please verify database configurations.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.red.shade600, fontWeight: FontWeight.w600),
                                ),
                              ),
                            );
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.withValues(alpha: 0.05),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.note_add_outlined, size: 64, color: Colors.indigo.shade300),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'No Tasks Found',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap the button below to add your first task.',
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                                  ),
                                ],
                              ),
                            );
                          }

                          final tasks = snapshot.data!.docs;

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              final docId = task.id;
                              
                              final Map<String, dynamic>? data = task.data() as Map<String, dynamic>?;
                              final title = data != null && data.containsKey('title') ? (data['title'] ?? '') : '';
                              final description = data != null && data.containsKey('description') ? (data['description'] ?? '') : '';
                              final isCompleted = data != null && data.containsKey('isCompleted') ? (data['isCompleted'] ?? false) : false;

                              // Parse due date from Timestamp
                              final Timestamp? dueDateTimestamp = data != null && data.containsKey('dueDate')
                                  ? data['dueDate'] as Timestamp?
                                  : null;
                              final DateTime? dueDate = dueDateTimestamp?.toDate();

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isCompleted
                                        ? Colors.grey.shade200
                                        : Colors.indigo.shade100.withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isCompleted
                                          ? Colors.black.withValues(alpha: 0.02)
                                          : Colors.indigo.withValues(alpha: 0.04),
                                      spreadRadius: 1,
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(
                                          color: isCompleted
                                              ? Colors.grey
                                              : (_isOverdue(dueDate ?? DateTime.now(), isCompleted) && dueDate != null
                                                  ? Colors.redAccent
                                                  : Colors.indigo),
                                          width: 5,
                                        ),
                                      ),
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      leading: Transform.scale(
                                        scale: 1.1,
                                        child: Checkbox(
                                          value: isCompleted,
                                          activeColor: Colors.indigo,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                          onChanged: (val) {
                                            if (val != null) {
                                              firebaseService.toggleTaskStatus(docId: docId, isCompleted: val);
                                            }
                                          },
                                        ),
                                      ),
                                      title: Text(
                                        title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                                          color: isCompleted ? Colors.grey.shade500 : const Color(0xFF1E293B),
                                        ),
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 6.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            if (description.isNotEmpty)
                                              Text(
                                                description,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                                                  color: isCompleted ? Colors.grey.shade400 : const Color(0xFF64748B),
                                                ),
                                              ),
                                            if (dueDate != null) ...[
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.calendar_today_rounded,
                                                    size: 13,
                                                    color: _isOverdue(dueDate, isCompleted)
                                                        ? Colors.redAccent
                                                        : Colors.indigo.shade300,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Due: ${_formatDate(dueDate)}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: _isOverdue(dueDate, isCompleted)
                                                          ? Colors.redAccent
                                                          : Colors.indigo.shade500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_note, color: Colors.blueAccent, size: 28),
                                            tooltip: 'Edit',
                                            onPressed: () => Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => EditTaskScreen(
                                                  docId: docId,
                                                  currentTitle: title,
                                                  currentDesc: description,
                                                  currentDueDate: dueDate,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 24),
                                            tooltip: 'Delete',
                                            onPressed: () => _confirmDelete(context, docId, title),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        icon: const Icon(Icons.add_task),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}