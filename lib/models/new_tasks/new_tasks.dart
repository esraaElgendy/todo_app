import 'package:flutter/material.dart';
import 'package:todo_app/shared/components/components.dart';
import 'package:todo_app/shared/components/constsnts.dart';

class NewTasks extends StatelessWidget {



  @override
  Widget build(BuildContext context) {
    return ListView.separated(
        itemBuilder:(context, index) {
         return buildTaskItem();
        },
        separatorBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: Container(
              width: double.infinity,
              height: 1,
              color: Colors.grey.shade300,
            ),
          );
        },
        itemCount: tasks.length
    );
   
  }
}
