// Lab 8 - lib/main.dart: Provider + Navigation
// Chay truoc: flutter pub add provider
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------- Model ----------
class CongViec {
  String tieuDe;
  bool hoanThanh;
  CongViec(this.tieuDe, {this.hoanThanh = false});
}

class TodoModel extends ChangeNotifier {
  final List<CongViec> _ds = [
    CongViec('Hoc Dart co ban', hoanThanh: true),
    CongViec('Hoc Provider'),
  ];

  List<CongViec> get danhSach => List.unmodifiable(_ds);

  void them(String tieuDe) {
    if (tieuDe.trim().isEmpty) return;
    _ds.add(CongViec(tieuDe.trim()));
    notifyListeners();
  }

  void toggle(int index) {
    _ds[index].hoanThanh = !_ds[index].hoanThanh;
    notifyListeners();
  }

  void xoa(int index) {
    _ds.removeAt(index);
    notifyListeners();
  }

  // Bai tap 1
  void suaTieuDe(int index, String tieuDeMoi) {
    if (tieuDeMoi.trim().isEmpty) return;
    _ds[index].tieuDe = tieuDeMoi.trim();
    notifyListeners();
  }

  int get soConLai => _ds.where((cv) => !cv.hoanThanh).length;
}

// Bai tap 2: ThemeModel
class ThemeModel extends ChangeNotifier {
  bool _toi = false;
  bool get toi => _toi;
  ThemeMode get mode => _toi ? ThemeMode.dark : ThemeMode.light;

  void doi() {
    _toi = !_toi;
    notifyListeners();
  }
}

// ---------- App ----------
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TodoModel()),
        ChangeNotifierProvider(create: (_) => ThemeModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeModel>();
    return MaterialApp(
      title: 'Todo Provider',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: theme.mode,
      home: const TrangDanhSach(),
    );
  }
}

// ---------- Man hinh danh sach ----------
class TrangDanhSach extends StatelessWidget {
  const TrangDanhSach({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TodoModel>(); // lang nghe thay doi

    return Scaffold(
      appBar: AppBar(
        title: Text('Con lai: ${model.soConLai} viec'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => context.read<ThemeModel>().doi(),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: model.danhSach.length,
        itemBuilder: (context, index) {
          final cv = model.danhSach[index];
          return ListTile(
            leading: Checkbox(
              value: cv.hoanThanh,
              onChanged: (_) => context.read<TodoModel>().toggle(index),
            ),
            title: Text(
              cv.tieuDe,
              style: TextStyle(
                decoration:
                    cv.hoanThanh ? TextDecoration.lineThrough : null,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => context.read<TodoModel>().xoa(index),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TrangChiTiet(index: index)),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _hienHopThoaiThem(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _hienHopThoaiThem(BuildContext context) {
    final ctl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cong viec moi'),
        content: TextField(controller: ctl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () {
              context.read<TodoModel>().them(ctl.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Them'),
          ),
        ],
      ),
    );
  }
}

// ---------- Man hinh chi tiet ----------
class TrangChiTiet extends StatelessWidget {
  final int index;
  const TrangChiTiet({super.key, required this.index});

  void _hienHopThoaiSua(BuildContext context, String hienTai) {
    final ctl = TextEditingController(text: hienTai);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sua cong viec'),
        content: TextField(controller: ctl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () {
              context.read<TodoModel>().suaTieuDe(index, ctl.text);
              Navigator.pop(dialogContext);
            },
            child: const Text('Luu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.watch<TodoModel>().danhSach;
    if (index >= ds.length) {
      return const Scaffold(body: Center(child: Text('Khong ton tai')));
    }
    final cv = ds[index];

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiet cong viec')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tieu de: ${cv.tieuDe}', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text('Trang thai: ${cv.hoanThanh ? "Da xong" : "Chua xong"}'),
            const SizedBox(height: 24),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Quay lai'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => _hienHopThoaiSua(context, cv.tieuDe),
                  child: const Text('Sua'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
