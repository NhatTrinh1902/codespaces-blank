// Lab 6 - lib/main.dart: The gioi thieu ban than
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ho So Ca Nhan',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TrangHoSo(),
    );
  }
}

class TrangHoSo extends StatelessWidget {
  const TrangHoSo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ho So Sinh Vien')),
      body: Center(
        // Bai tap 4: SingleChildScrollView tranh loi overflow khi noi dung dai
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              // Bai tap 2: anh mang
              CircleAvatar(
                radius: 50,
                backgroundImage:
                    NetworkImage('https://i.pravatar.cc/200?img=12'),
              ),
              SizedBox(height: 16),
              Text('Nguyen Van A',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text('Lop: CNTT-K20'),
              SizedBox(height: 12),
              // Bai tap 1: Row email + phone
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.email),
                  SizedBox(width: 6),
                  Text('a.nguyen@example.com'),
                ],
              ),
              SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone),
                  SizedBox(width: 6),
                  Text('0901 234 567'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
