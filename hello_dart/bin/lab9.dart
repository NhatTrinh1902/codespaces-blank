// Lab 9 - lib/main.dart: Goi API + JSON + FutureBuilder
// Chay truoc: flutter pub add http
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ---------- Model ----------
class BaiViet {
  final int id;
  final String tieuDe;
  final String noiDung;

  BaiViet({required this.id, required this.tieuDe, required this.noiDung});

  factory BaiViet.fromJson(Map<String, dynamic> json) {
    return BaiViet(
      id: json['id'] as int,
      tieuDe: json['title'] as String,
      noiDung: json['body'] as String,
    );
  }
}

// ---------- API (co timeout - bai tap 3) ----------
Future<List<BaiViet>> taiDanhSachBaiViet() async {
  try {
    final response = await http
        .get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=15'))
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('Loi tai du lieu: ma HTTP ${response.statusCode}');
    }

    final List<dynamic> duLieuJson = jsonDecode(response.body);
    return duLieuJson.map((item) => BaiViet.fromJson(item)).toList();
  } on TimeoutException {
    throw Exception('Het thoi gian cho (5 giay), vui long thu lai.');
  }
}

// ---------- App ----------
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bai viet',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TrangBaiViet(),
    );
  }
}

class TrangBaiViet extends StatefulWidget {
  const TrangBaiViet({super.key});

  @override
  State<TrangBaiViet> createState() => _TrangBaiVietState();
}

class _TrangBaiVietState extends State<TrangBaiViet> {
  late Future<List<BaiViet>> _future;

  @override
  void initState() {
    super.initState();
    _future = taiDanhSachBaiViet();
  }

  // Bai tap 1
  void _taiLai() {
    setState(() => _future = taiDanhSachBaiViet());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sach bai viet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tai lai',
            onPressed: _taiLai,
          ),
        ],
      ),
      body: FutureBuilder<List<BaiViet>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Da co loi: ${snapshot.error}'),
                  ),
                  ElevatedButton(
                      onPressed: _taiLai, child: const Text('Thu lai')),
                ],
              ),
            );
          }
          final ds = snapshot.data!;
          return ListView.builder(
            itemCount: ds.length,
            itemBuilder: (context, index) => ListTile(
              leading: CircleAvatar(child: Text('${ds[index].id}')),
              title: Text(ds[index].tieuDe),
              subtitle: Text(
                ds[index].noiDung,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Bai tap 2: man hinh chi tiet
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => TrangChiTietBaiViet(baiViet: ds[index])),
              ),
            ),
          );
        },
      ),
    );
  }
}

class TrangChiTietBaiViet extends StatelessWidget {
  final BaiViet baiViet;
  const TrangChiTietBaiViet({super.key, required this.baiViet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bai viet #${baiViet.id}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(baiViet.tieuDe,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(baiViet.noiDung, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// ---------- Bai tap 4: model NguoiDung (/users) ----------
class NguoiDung {
  final int id;
  final String ten;
  final String email;

  NguoiDung({required this.id, required this.ten, required this.email});

  factory NguoiDung.fromJson(Map<String, dynamic> json) => NguoiDung(
        id: json['id'] as int,
        ten: json['name'] as String,
        email: json['email'] as String,
      );
}

Future<List<NguoiDung>> taiDanhSachNguoiDung() async {
  final response = await http
      .get(Uri.parse('https://jsonplaceholder.typicode.com/users'))
      .timeout(const Duration(seconds: 5));
  if (response.statusCode != 200) {
    throw Exception('Loi tai du lieu: ma HTTP ${response.statusCode}');
  }
  final List<dynamic> json = jsonDecode(response.body);
  return json.map((e) => NguoiDung.fromJson(e)).toList();
}
