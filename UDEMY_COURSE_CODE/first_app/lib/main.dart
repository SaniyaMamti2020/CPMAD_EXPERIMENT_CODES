import 'package:flutter/material.dart';

// void main() {
//   runApp(
//     Container(
//       color:Colors.green,
//     ),
//   );
// }

void main() {
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('This is My First App'),
        ),
        body: Container(
          color:Colors.red,
          child: Center(
            child: 
            Text('Hello from first app', 
              style: TextStyle(
                  fontSize: 30, 
                  color: Colors.white
                ),
            )
          ),
        ),
      ),
    ),
  );
}