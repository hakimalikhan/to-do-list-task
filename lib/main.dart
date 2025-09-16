import 'package:flutter/material.dart';


void main() {
  runApp(const MyApp());
}

class Task {
  String id;
  String title;
  bool isCompleted;

  Task({required this.id, required this.title, this.isCompleted = false});
}

class User {
  String name;
  String email;
  String avatarUrl;

  User({
    required this.name,
    required this.email,
    required this.avatarUrl,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  List<Task> tasks = [];
  final User user = User(
    name: "Alikhan",
    email: "alikhan@example.com",
    avatarUrl: "https://i.pravatar.cc/150?img=3",
  );

  void _addTask(String title) {
  setState(() {
    tasks.add(Task(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title));
  });
}

  void _toggleTask(String id) {
    setState(() {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        tasks[index].isCompleted = !tasks[index].isCompleted;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      TasksScreen(tasks: tasks, onAddTask: _addTask, onToggleTask: _toggleTask),
      ProfileScreen(user: user, tasks: tasks),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Tasks"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  final List<Task> tasks;
  final Function(String) onAddTask;
  final Function(String) onToggleTask;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onToggleTask,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Tasks")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Completed: ${tasks.where((t) => t.isCompleted).length} / ${tasks.length}",
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return CheckboxListTile(
                  title: Text(task.title),
                  value: task.isCompleted,
                  onChanged: (_) => onToggleTask(task.id),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          String newTask = "";
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Add Task"),
              content: TextField(
                onChanged: (value) => newTask = value,
                decoration: const InputDecoration(hintText: "Task title"),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    if (newTask.isNotEmpty) onAddTask(newTask);
                    Navigator.pop(context);
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final User user;
  final List<Task> tasks;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.isCompleted).length;
    final inProgress = tasks.length - completed;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(user.avatarUrl),
            ),
            const SizedBox(height: 16),
            Text(user.name, style: const TextStyle(fontSize: 22)),
            Text(user.email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statItem("Total", tasks.length),
                _statItem("Done", completed),
                _statItem("In Progress", inProgress),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Coming soon...")),
                );
              },
              child: const Text("Edit Profile"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, int value) {
    return Column(
      children: [
        Text(value.toString(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}
