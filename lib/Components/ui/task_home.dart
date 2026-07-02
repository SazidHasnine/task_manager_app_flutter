import 'package:flutter/material.dart';
import 'package:task_manager_app/Components/db/task_database.dart';
import 'package:task_manager_app/Components/models/task_model.dart';

class TaskHome extends StatefulWidget {
  const TaskHome({super.key});

  @override
  State<TaskHome> createState() => _TaskHomeState();
}

class _TaskHomeState extends State<TaskHome> {
  List<TaskModel> tasks = [];
  TextEditingController taskController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    refreshTask();
  }

  Future<void> refreshTask() async {
    tasks = await TaskDatabase.getTask();
    setState(() {

    });
  }
  
  Future<void> addTask() async {
    if (taskController.text.isNotEmpty) {
      await TaskDatabase.insertTask(
          TaskModel(title: taskController.text, isDone: false)
      );
      taskController.clear();
      await refreshTask();
    }
  }

  Future<void> deleteTask(int id) async {
      await TaskDatabase.deleteTask(id);
      taskController.clear();
      await refreshTask();
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    await TaskDatabase.updateTask(
      TaskModel(title: task.title, isDone: !task.isDone, id: task.id)
    );
    await refreshTask();
  }

  void _showEditDialog(TaskModel task){
    final editController = TextEditingController(text: task.title);

    showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: const Text("Edit Task"),
            content: TextFormField(
              controller: editController,
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
              ),
              ElevatedButton(
                  onPressed: () async {
                    await TaskDatabase.updateTask(
                      TaskModel(
                          id: task.id,
                          title: editController.text,
                          isDone: task.isDone,
                      )
                    );
                    if (!mounted) return;
                    Navigator.pop(context);
                    refreshTask();
                  },
                  child: Text('OK'),
              ),
            ],
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Home with DB", style: TextStyle(fontWeight: FontWeight.bold),),
        centerTitle: true,
        foregroundColor: Colors.lightBlue,
        backgroundColor: Colors.deepOrangeAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: taskController,
                    decoration: InputDecoration(
                      hintText: 'Enter Task',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(onPressed: addTask,
                    icon: Icon(Icons.add)),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index){
                  final task = tasks[index];
                  return Card(
                    child: ListTile(
                      leading: Checkbox(value: task.isDone, onChanged: (_)=> toggleTaskStatus(task)),
                      title: Text(task.title, style: TextStyle(
                        color: task.isDone ? Colors.grey : Colors.black,
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                      ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(onPressed: () => _showEditDialog(task),
                            icon: Icon(Icons.edit_note, color: Colors.orangeAccent,),),
                          IconButton(onPressed: (){
                            deleteTask(task.id!);
                          }, icon: Icon(Icons.delete, color: Colors.red ))
                        ],
                      ),
                    ),
                  );
                }
            ),
          )
        ],
      ),
    );
  }
}