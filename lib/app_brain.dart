import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:todo_starter/models/task_model.dart';

class AppBrain {
  ValueNotifier<List<TaskModel>> tasks = ValueNotifier([]);

  void addTask(TaskModel task) async {
  try {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("tasks")
        .doc(task.id) 
        .set({
          'title': task.title,
          'description': task.description,
          'isCompleted': task.isCompleted,
          'id': task.id,
          'createdAt': FieldValue.serverTimestamp(), 
        });

    tasks.value = [...tasks.value, task];
  } catch (e) {
    print("this is an error in $e");
  }
}


  void deleteTask(TaskModel task) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("tasks")
          .doc(task.id)
          .delete();

      tasks.value = tasks.value.where((t) => t.id != task.id).toList();
    } catch (e) {
      print("error while deleting task: $e");
    }
  }

  void completeTask(int index) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final task = tasks.value[index];
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("tasks")
          .doc(task.id)
          .update({'isCompleted': !task.isCompleted});

    
      List<TaskModel> updatedTasks = List.from(tasks.value);
      updatedTasks[index] = TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        isCompleted: !task.isCompleted,
      );
      tasks.value = updatedTasks;
    } 
    catch (e) {
      print(e);
    }
  }

  
Future<void> getTasks() async {
  try {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final querySnapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("tasks")
        .orderBy('createdAt', descending: true)
        .get();

    final fetchedTasks = querySnapshot.docs.map((doc) {
      final data = doc.data();

      return TaskModel(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        isCompleted: data['isCompleted'] ?? false,
      );
    }).toList();

    tasks.value = fetchedTasks;
  } catch (e) {
    print('Error getting tasks: $e');
  }
}




Future<void> deleteAllTasks() async {
  try {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final tasksRef = FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("tasks");

    final snapshot = await tasksRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
    tasks.value = [];
    debugPrint("All tasks deleted");
  } catch (e) {
    debugPrint("Error deleting all tasks: $e");
  }
}


  void removeTask(String id) {
    tasks.value = tasks.value.where((t) => t.id != id).toList();
  }
}
