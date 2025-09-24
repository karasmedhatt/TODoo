import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:todo_starter/main.dart';
import 'package:todo_starter/models/task_model.dart';
import 'package:todo_starter/screens/signup_screen.dart';
import 'package:todo_starter/widgets/custom_textfield.dart';
import 'package:todo_starter/widgets/task_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isDeleting = false;

  final _nameController = TextEditingController();
  final _subtitleController = TextEditingController();

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    appBrain.getTasks();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _deleteAllTasks() async {
    setState(() => _isDeleting = true);
    try {
      await appBrain.deleteAllTasks();

      _fadeController.forward(from: 0);
      setState(() => _isDeleting = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              'All tasks deleted successfully',
              style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isDeleting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          
          SnackBar(
              backgroundColor: const Color.fromARGB(255, 173, 0, 0),
            content: Text(
              'Error deleting tasks: $e',
              style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
            ),
          ),
        );
      }
    }
  }

  void _showAddTaskSheet() {
    _nameController.clear();
    _subtitleController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextfield(
                  controller: _nameController,
                  hintText: "Task title",
                  prefixIcon: Icons.task_alt,
                ),
                const SizedBox(height: 10),
                CustomTextfield(
                  controller: _subtitleController,
                  hintText: "Task description",
                  prefixIcon: Icons.description,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final taskId =
                          DateTime.now().millisecondsSinceEpoch.toString();
                      final newTask = TaskModel(
                        id: taskId,
                        title: _nameController.text.trim(),
                        description: _subtitleController.text.trim(),
                        isCompleted: false,
                      );
                      appBrain.addTask(newTask);
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Add task"),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepPurple,
                      side: const BorderSide(color: Colors.deepPurple),
                    ),
                    child: const Text("Cancel"),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskSheet,
        shape: const CircleBorder(),
        elevation: 1,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 30),
      ),
      appBar: AppBar(
        title: const Text("Todo Screen", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('Delete all tasks?'),
                      content: const Text(
                        'This will permanently remove all tasks.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
              );
              if (confirm == true) _deleteAllTasks();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => SignupScreen()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: appBrain.tasks,
        builder: (context, value, child) {
          final tasks = appBrain.tasks.value;

          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 280,
                    child:
                        _isDeleting
                            ? Lottie.asset(
                              'image/Trash Delete Can.json',
                              width: 280,
                            )
                            : (_fadeController.isAnimating ||
                                    _fadeController.value > 0
                                ? FadeTransition(
                                  opacity: _fadeAnimation,
                                  child: Lottie.asset(
                                    'image/logo.json',
                                    width: 280,
                                  ),
                                )
                                : Lottie.asset(
                                  'image/logo.json',
                                  width: 280,
                                )),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    "Press the + button to create a task",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 20),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              return TaskItem(model: tasks[index]);
            },
          );
        },
      ),
    );
  }
}
