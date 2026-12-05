// Lab 10 - lib/main.dart: Ung dung quan ly chi tieu ca nhan
// Chay truoc: flutter pub add provider
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------- Model ----------
enum LoaiGiaoDich { thu, chi }

class GiaoDich {
  final String moTa;
  final double soTien;
  final LoaiGiaoDich loai;
  final DateTime ngay;

  GiaoDich({
    required this.moTa,
    required this.soTien,
    required this.loai,
    DateTime? ngay,
  }) : ngay = ngay ?? DateTime.now();
}

class ChiTieuModel extends ChangeNotifier {
  final List<GiaoDich> _ds = [];

  List<GiaoDich> get danhSach => List.unmodifiable(_ds.reversed);

  double get tongThu => _ds
      .where((g) => g.loai == LoaiGiaoDich.thu)
      .fold(0.0, (tong, g) => tong + g.soTien);

  double get tongChi => _ds
      .where((g) => g.loai == LoaiGiaoDich.chi)
      .fold(0.0, (tong, g) => tong + g.soTien);

  double get soDu => tongThu - tongChi;

  void them(GiaoDich gd) {
    _ds.add(gd);
    notifyListeners();
  }

  void xoa(GiaoDich gd) {
    _ds.remove(gd);
    notifyListeners();
  }
}

// Dinh dang tien: 1500000 -> 1.500.000
String dinhDangTien(double v) {
  final s = v.abs().toStringAsFixed(0);
  final r = s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  return '${v < 0 ? '-' : ''}$r d';
}

// ---------- App ----------
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ChiTieuModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chi Tieu',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const TrangDanhSach(),
    );
  }
}

// ---------- Man hinh danh sach ----------
class TrangDanhSach extends StatefulWidget {
  const TrangDanhSach({super.key});

  @override
  State<TrangDanhSach> createState() => _TrangDanhSachState();
}

class _TrangDanhSachState extends State<TrangDanhSach> {
  LoaiGiaoDich? _loc; // null = tat ca (bai tap mo rong 1)

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ChiTieuModel>();
    final ds = model.danhSach
        .where((g) => _loc == null || g.loai == _loc)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('So du: ${dinhDangTien(model.soDu)}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Thong ke',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TrangThongKe()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tat ca'),
                  selected: _loc == null,
                  onSelected: (_) => setState(() => _loc = null),
                ),
                ChoiceChip(
                  label: const Text('Thu'),
                  selected: _loc == LoaiGiaoDich.thu,
                  onSelected: (_) => setState(() => _loc = LoaiGiaoDich.thu),
                ),
                ChoiceChip(
                  label: const Text('Chi'),
                  selected: _loc == LoaiGiaoDich.chi,
                  onSelected: (_) => setState(() => _loc = LoaiGiaoDich.chi),
                ),
              ],
            ),
          ),
          Expanded(
            child: ds.isEmpty
                ? const Center(child: Text('Chua co giao dich nao'))
                : ListView.builder(
                    itemCount: ds.length,
                    itemBuilder: (context, index) {
                      final g = ds[index];
                      final laThu = g.loai == LoaiGiaoDich.thu;
                      return ListTile(
                        leading: Icon(
                          laThu ? Icons.arrow_downward : Icons.arrow_upward,
                          color: laThu ? Colors.green : Colors.red,
                        ),
                        title: Text(g.moTa),
                        subtitle: Text(
                            '${g.ngay.day}/${g.ngay.month}/${g.ngay.year}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${laThu ? '+' : '\u2212'}${dinhDangTien(g.soTien)}',
                              style: TextStyle(
                                color: laThu ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  context.read<ChiTieuModel>().xoa(g),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TrangThemGiaoDich()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------- Man hinh them giao dich ----------
class TrangThemGiaoDich extends StatefulWidget {
  const TrangThemGiaoDich({super.key});

  @override
  State<TrangThemGiaoDich> createState() => _TrangThemGiaoDichState();
}

class _TrangThemGiaoDichState extends State<TrangThemGiaoDich> {
  final _controllerMoTa = TextEditingController();
  final _controllerSoTien = TextEditingController();
  LoaiGiaoDich _loai = LoaiGiaoDich.chi;
  String? _loiMoTa;
  String? _loiSoTien;

  @override
  void dispose() {
    _controllerMoTa.dispose();
    _controllerSoTien.dispose();
    super.dispose();
  }

  void _luu() {
    final moTa = _controllerMoTa.text.trim();
    final soTien = double.tryParse(_controllerSoTien.text.trim());

    setState(() {
      _loiMoTa = moTa.isEmpty ? 'Mo ta khong duoc de trong' : null;
      _loiSoTien =
          (soTien == null || soTien <= 0) ? 'So tien phai la so duong' : null;
    });
    if (_loiMoTa != null || _loiSoTien != null) return;

    context.read<ChiTieuModel>().them(
          GiaoDich(moTa: moTa, soTien: soTien!, loai: _loai),
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Them giao dich')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controllerMoTa,
              decoration: InputDecoration(
                labelText: 'Mo ta',
                errorText: _loiMoTa,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controllerSoTien,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'So tien',
                errorText: _loiSoTien,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Khoan thu'),
                  selected: _loai == LoaiGiaoDich.thu,
                  onSelected: (_) => setState(() => _loai = LoaiGiaoDich.thu),
                ),
                ChoiceChip(
                  label: const Text('Khoan chi'),
                  selected: _loai == LoaiGiaoDich.chi,
                  onSelected: (_) => setState(() => _loai = LoaiGiaoDich.chi),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _luu, child: const Text('Luu')),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Man hinh thong ke ----------
class TrangThongKe extends StatelessWidget {
  const TrangThongKe({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ChiTieuModel>();
    final tong = m.tongThu + m.tongChi;
    final tyLeThu = tong == 0 ? 0.0 : m.tongThu / tong;
    final tyLeChi = tong == 0 ? 0.0 : m.tongChi / tong;

    return Scaffold(
      appBar: AppBar(title: const Text('Thong ke')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tong thu: ${dinhDangTien(m.tongThu)}',
                style: const TextStyle(fontSize: 18, color: Colors.green)),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: tyLeThu, color: Colors.green),
            const SizedBox(height: 20),
            Text('Tong chi: ${dinhDangTien(m.tongChi)}',
                style: const TextStyle(fontSize: 18, color: Colors.red)),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: tyLeChi, color: Colors.red),
            const SizedBox(height: 28),
            Text('So du: ${dinhDangTien(m.soDu)}',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
