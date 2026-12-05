// Lab 7 - lib/main.dart: Todo List chi dung setState
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TrangTodo(),
    );
  }
}

class CongViec {
  String tieuDe;
  bool hoanThanh;
  CongViec(this.tieuDe, {this.hoanThanh = false});
}

class TrangTodo extends StatefulWidget {
  const TrangTodo({super.key});

  @override
  State<TrangTodo> createState() => _TrangTodoState();
}

class _TrangTodoState extends State<TrangTodo> {
  final List<CongViec> _dsCongViec = [
    CongViec('Hoc Dart co ban'),
    CongViec('Hoc Flutter widget'),
  ];
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _themCongViec() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _dsCongViec.add(CongViec(_controller.text.trim()));
      _controller.clear();
    });
  }

  void _toggleHoanThanh(int index) {
    setState(() {
      _dsCongViec[index].hoanThanh = !_dsCongViec[index].hoanThanh;
    });
  }

  void _xoaCongViec(int index) {
    setState(() => _dsCongViec.removeAt(index));
  }

  // Bai tap 2
  void _xoaDaHoanThanh() {
    setState(() => _dsCongViec.removeWhere((cv) => cv.hoanThanh));
  }

  @override
  Widget build(BuildContext context) {
    final conLai = _dsCongViec.where((cv) => !cv.hoanThanh).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sach cong viec')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _themCongViec(),
                    decoration: const InputDecoration(
                      hintText: 'Nhap cong viec moi...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                    onPressed: _themCongViec, child: const Text('Them')),
              ],
            ),
          ),
          // Bai tap 1: dem con lai
          Text('Con lai: $conLai / ${_dsCongViec.length} cong viec',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          // Bai tap 2: xoa tat ca da xong
          TextButton.icon(
            onPressed: _xoaDaHoanThanh,
            icon: const Icon(Icons.clear_all),
            label: const Text('Xoa tat ca cong viec da hoan thanh'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _dsCongViec.length,
              itemBuilder: (context, index) {
                final cv = _dsCongViec[index];
                // Bai tap 3: Dismissible - vuot de xoa
                return Dismissible(
                  key: ObjectKey(cv),
                  background: Container(color: Colors.red),
                  onDismissed: (_) => _xoaCongViec(index),
                  child: ListTile(
                    leading: Checkbox(
                      value: cv.hoanThanh,
                      onChanged: (_) => _toggleHoanThanh(index),
                    ),
                    title: Text(
                      cv.tieuDe,
                      style: TextStyle(
                        decoration: cv.hoanThanh
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: cv.hoanThanh ? Colors.grey : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _xoaCongViec(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
