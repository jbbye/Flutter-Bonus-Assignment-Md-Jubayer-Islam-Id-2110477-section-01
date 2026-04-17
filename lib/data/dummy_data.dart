import 'package:flutter_ui_class/models/card_data_model.dart';

class DummyData {
  List<CardDataModel> tasks = [
    CardDataModel(
      title: "Task 1",
      description: "This is the first task",
      phoneNumber: '',
      password: '',
    ),
    CardDataModel(
      title: "Task 2",
      description: "This is the second task",
      phoneNumber: '',
      password: '',
    ),
    CardDataModel(
      title: "Task 3",
      description: "This is the third task",
      phoneNumber: '',
      password: '',
    ),
    CardDataModel(
      title: "Task 4",
      description: "This is the fourth task",
      phoneNumber: '',
      password: '',
    ),
    CardDataModel(
      title: "Task 5",
      description: "This is the fifth task",
      phoneNumber: '',
      password: '',
    ),
    CardDataModel(
      title: "Task 6",
      description: "Custom TASK",
      phoneNumber: '',
      password: '',
    ),
  ];

  void addTaskExternal(CardDataModel task) {
    tasks.add(task);
  }

  void addTaskAuto() {
    tasks.add(
      CardDataModel(
        title: "Task ${tasks.length + 1}",
        description: "This is task ${tasks.length + 1}",
        phoneNumber: '',
        password: '',
      ),
    );

    print("Added Task ${tasks.length}");
    print(tasks.last);
  }
}
