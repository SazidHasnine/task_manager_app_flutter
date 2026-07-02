class TaskModel {

  TaskModel({this.id, required this.title, required this.isDone});

  final int ? id;
  final String title;
  final bool isDone;

  Map<String, dynamic> toMap(){
    return {
      'id': id,
      'title': title,
      'isDone' : isDone ? 1 : 0,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic>map){
    return TaskModel(
      id : map['id'],
      title : map['title'],
      isDone: map['isDone'] == 1,
    );
  }
}