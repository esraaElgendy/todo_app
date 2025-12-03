import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_app/models/archive_tasks/archive_tasks.dart';
import 'package:todo_app/models/done_tasks/done_tasks.dart';
import 'package:todo_app/models/new_tasks/new_tasks.dart';
import 'package:todo_app/shared/components/components.dart';

import '../shared/components/constsnts.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

//create database
//create table
//open database
//insert to database
//get from database
//update in database
//delete from database

class _MainLayoutState extends State<MainLayout> {
  int currentIndex = 0;

  List<Widget> screens = [
    NewTasks(),
    DoneTasks(),
    ArchiveTasks(),
  ];
  List<String> titles = [
    "New Tasks",
    "Done Tasks",
    "Archive Tasks",
  ];
  //List<Map> tasks = [];
  Database? database;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  bool isButtonSheetShow = false;
  IconData fabIcon = Icons.edit;
  var titleController = TextEditingController();
  var timeController = TextEditingController();
  var dataController = TextEditingController();
  var formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    createDatabase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      key: scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text(titles[currentIndex],
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            )),
      ),
      floatingActionButton: FloatingActionButton(
        clipBehavior: Clip.hardEdge,
        backgroundColor: Colors.red,
        // onPressed: () async {
        //   try {
        //     var name = await getName();
        //     print(name);
        //     //throw ("Error");
        //   } catch (e) {
        //     print(e.toString());
        //   }
        // },
        onPressed: () {
          if (scaffoldKey.currentState != null) {
            if (isButtonSheetShow) {
              if (formKey.currentState?.validate() ?? false) {
                insertToDatabase(
                        title: titleController.text,
                        date: dataController.text,
                        time: timeController.text)
                    .then(
                  (value) {
                    Navigator.pop(context);
                    isButtonSheetShow = false;
                    setState(() {
                      fabIcon = Icons.edit;
                    });
                  },
                );
              }
            } else {
              scaffoldKey.currentState!
                  .showBottomSheet(
                    elevation: 20.0,
                    (context) {
                      return Container(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Form(
                            key: formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                defaultFormField(
                                    controller: titleController,
                                    type: TextInputType.text,
                                    label: "Task Title",
                                    prefix: Icons.title,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Email must not be empty";
                                      }
                                    }),
                                SizedBox(
                                  height: 15,
                                ),
                                defaultFormField(
                                    onTap: () {
                                      showTimePicker(
                                        context: context,
                                        initialTime: TimeOfDay.now(),
                                      ).then((value) {
                                        timeController.text =
                                            value!.format(context).toString();
                                        print(value.format(context));
                                      });
                                    },
                                    controller: timeController,
                                    type: TextInputType.datetime,
                                    label: "Task Time",
                                    prefix: Icons.timer,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Time must not be empty";
                                      }
                                    }),
                                SizedBox(
                                  height: 15,
                                ),
                                defaultFormField(
                                    onTap: () {
                                      showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.parse("2030-01-01"),
                                      ).then((value) {
                                        dataController.text =
                                            (DateFormat.yMMMd().format(value!));

                                        // dataController.text =
                                        //     value.toString().substring(0, 10);
                                      });
                                    },
                                    controller: dataController,
                                    type: TextInputType.datetime,
                                    label: "Task Date",
                                    prefix: Icons.calendar_today,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Data must not be empty";
                                      }
                                    })
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )
                  .closed
                  .then(
                    (value) {
                      //Navigator.pop(context);
                      isButtonSheetShow = false;
                      setState(() {
                        fabIcon = Icons.edit;
                      });
                    },
                  );

              isButtonSheetShow = true;
              setState(() {
                fabIcon = Icons.add;
              });
            }
          }
        },

        child: Icon(
          fabIcon,
          color: Colors.white,
          size: 33,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        fixedColor: Colors.red,
        //backgroundColor: Colors.red,
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (value) {
          setState(() {
            currentIndex = value;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Done',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.archive_outlined),
            label: 'Archived',
          ),
        ],
      ),
      body: screens[currentIndex],
    );
  }

  // Future<String> getName() async {
  //   return "Esraa Elgendy ";
  // }

  void createDatabase() async {
    database = await openDatabase('todo.db', version: 1,
        onCreate: (database, version) /*async*/ {
      //اقدر هنا اعمل async &await  بس انا عملت .then().catchError()
      print("database created");
      /*await*/ database
          .execute(
        'CREATE TABLE tasks (id INTEGER PRIMARY KEY, title TEXT, date TEXT, time TEXT, status TEXT)',
      )
          .then((value) {
        print("table created");
      }).catchError((error) {
        print("Error when creating table${error.toString()}");
      });
    }, onOpen: (database) {
      getDataFromDatabase(database).then(
        (value) {
          tasks = value;
          print(tasks[0]["title"]);
        },
      );
      print("database opened");
    });
  }

  Future insertToDatabase(
      {String? id,
      required String title,
      required String date,
      required String time}) async {
    return await database!.transaction((txn) {
      return txn
          .rawInsert(
              "INSERT INTO tasks(title,data,time,status) VALUES('$title','$date','$time','new')")
          .then(
        (value) {
          print("$value insert successfuly");
        },
      ).catchError((error) {
        print("Error when Inserting new record${error.toString()}");
      });
    });
  }

  Future getDataFromDatabase(database) async {
    return await database!.rawQuery("SELECT * FROM tasks");
  }

  void updateInDatabase() {}
  void deleteFromDatabase() {}
}
