import 'dart:convert';

class Task {
  int? id;
  String title;
  bool done;

  Task({this.id, required this.title, this.done = false});

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] is int ? json['id'] : (json['id'] != null ? int.parse(json['id'].toString()) : null),
        title: json['title'],
        done: json['done'] == 1 || json['done'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done ? 1 : 0,
      };

  String toRawJson() => json.encode(toJson());

  factory Task.fromRawJson(String str) => Task.fromJson(json.decode(str));
}
