import 'package:flutter/material.dart';

Widget defaultFormField({
  required TextEditingController controller,
  Function? SuffixPressed,
  required TextInputType type,
  bool isPassword = false,
  required String label,
  required IconData prefix,
  Function? onSubmit,
  Function? onChange,
  Function? onTap,
  required String? Function(String?)? validate,
  IconData? suffix,
  bool isClickable = true,
}) {
  return TextFormField(
    obscureText: isPassword,
    validator: validate,
    controller: controller,
    keyboardType: type,
    onTap: () => onTap?.call(),
    enabled: isClickable,
    decoration: InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey), // اللون الافتراضي
      floatingLabelStyle: TextStyle(color: Colors.red), // عند التركيز
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
      ),
      prefixIcon: Icon(prefix),
      suffixIcon: suffix != null
          ? IconButton(
        onPressed: () => SuffixPressed?.call(),
        icon: Icon(suffix),
      )
          : null,
    ),
  );
}



Widget buildTaskItem(){
  return Padding(
    padding: const EdgeInsets.all(20.0),
    child: Row(
      children: [
        CircleAvatar(
          radius: 40,
          child: Text("02:00 pm"),
        ),
        SizedBox(width: 20,),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("task title",style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),),
            Text("data",style: TextStyle(
                color: Colors.grey
            ),),
          ],
        ),
      ],
    ),
  );
}