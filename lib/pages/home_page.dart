import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_todo_app/models/task.dart';
import 'package:flutter_todo_app/services/database_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseService _databaseSerive = DatabaseService.instance;
  String? _task = null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(floatingActionButton: _addTaskButton(), body: _taskList());
  }

  /*Widget _addTaskButton() {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
            context: context,
            builder: (_) => AlertDialog(
                  title: const Text('Add Task'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        onChanged: (value) {
                          setState(() {
                            _task = value;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Task Content',
                          //border: OutlineInputBorder(),
                        ),
                      ),
                      MaterialButton(
                        color: Theme.of(context).primaryColor,
                        onPressed: () {
                          if (_task == null || _task == "") return;
                          _databaseSerive.addTask(_task!);

                          setState(() {
                            _task = null;
                          });

                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Done",
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                ));
      },
      child: const Icon(
        Icons.add,
      ),
    );
  }*/

  Widget _addTaskButton() {
    return FloatingActionButton(
      backgroundColor: Colors.teal, // 改靚色
      elevation: 8, // 陰影更明顯
      child: const Icon(Icons.add, size: 30),
      onPressed: () {
        String newTask = ''; // 用本地變數儲輸入內容

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              // 彈出框圓角
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Add Task'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true, // 自動聚焦，彈出即打字
                  onChanged: (value) {
                    newTask = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Task Content',
                    border: OutlineInputBorder(
                      // 加邊框
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          const BorderSide(color: Colors.teal, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (newTask.trim().isEmpty){
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Colors.white),
                                SizedBox(width: 10),
                                Text('任務內容不能留空哦！'),
                              ],
                            ),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,  // 浮起式，更靚
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            duration: const Duration(seconds: 3),
                          ),
                            
                          );
                        return;
                      } // 空就唔加

                      _databaseSerive.addTask(newTask.trim());
                      setState(() {}); // 刷新列表（因為 FutureBuilder 會重新讀）

                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Done',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms).moveY(begin: 60, end: 0, curve: Curves.easeOutBack),
        );
      },
    );
  }

  /*Widget _taskList(){
      return FutureBuilder(
      future: _databaseSerive.getTasks(), 
      builder: (context, snapshot)
      {
        return ListView.builder(
          itemCount: snapshot.data?.length ?? 0,
          itemBuilder: (context, index){
            Task task = snapshot.data![index];
            return ListTile(
              onLongPress: (){
                _databaseSerive.deleteTask(task.id);
                setState(() {
                  
                });
              },
              title: Text(task.content),
              trailing: Checkbox(value: task.status == 1, 
              onChanged: (value){
                _databaseSerive.updateTaskStatus(task.id, value == true? 1:0 );
                setState(() {
                });
              }),
              
            );
          }
          );
      });
    }*/

  Widget _taskList() {
    return FutureBuilder(
        future: _databaseSerive.getTasks(),
        builder: (context, snapshot) {
          return ListView.builder(
              itemCount: snapshot.data?.length ?? 0,
              itemBuilder: (context, index) {
                Task task = snapshot.data![index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6), // 卡片外邊距
                  elevation: 4, // 陰影深度（越大越立體）
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16), // 圓角
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10), // 內邊距
                    onLongPress: () {
                      _databaseSerive.deleteTask(task.id); // 記得改返 service 名
                      setState(() {}); // 長按刪除後刷新畫面
                    },
                    title: Text(
                      task.content,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Checkbox(
                      value: task.status == 1,
                      activeColor: Colors.teal, // 打勾時顏色（可自訂）
                      onChanged: (bool? value) {
                        if (value != null) {
                          _databaseSerive.updateTaskStatus(
                              task.id, value ? 1 : 0);
                          setState(() {
                            //task.status = value ? 1 : 0; // 即時更新 UI
                          });
                        }
                      },
                    ),
                  ),
                );
                /*return ListTile(
              onLongPress: (){
                _databaseSerive.deleteTask(task.id);
                setState(() {
                  
                });
              },
              title: Text(task.content),
              trailing: Checkbox(value: task.status == 1, 
              onChanged: (value){
                _databaseSerive.updateTaskStatus(task.id, value == true? 1:0 );
                setState(() {
                });
              }),
              
            );*/
              });
        });
  }
}
