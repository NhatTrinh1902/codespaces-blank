// Lab 5 - Future, async/await, Stream  (chay: dart run bin/lab5.dart)
import 'dart:async';

// ---------- Buoc 1 ----------
Future<String> taiDuLieuNguoiDung(int id) async {
  print('Dang tai du lieu nguoi dung $id...');
  await Future.delayed(Duration(seconds: 2)); // gia lap do tre mang
  return 'Nguoi dung #$id: Nguyen Van A';
}

// ---------- Buoc 3 ----------
Future<String> taiDuLieuCoTheLoi(int id) async {
  await Future.delayed(Duration(seconds: 1));
  if (id <= 0) {
    throw Exception('ID khong hop le: $id');
  }
  return 'Du lieu cho ID $id';
}

// ---------- Buoc 4 ----------
Stream<int> demNguoc(int tu) async* {
  for (var i = tu; i >= 0; i--) {
    await Future.delayed(Duration(seconds: 1));
    yield i;
  }
}

// ---------- Bai tap 1 ----------
Future<bool> moPhongDangNhap(String user, String pass) async {
  await Future.delayed(Duration(seconds: 1));
  if (pass == '123456') return true;
  throw Exception('Sai mat khau cho tai khoan $user');
}

// ---------- Bai tap 3 ----------
bool laSoNguyenTo(int n) {
  if (n < 2) return false;
  for (var i = 2; i * i <= n; i++) {
    if (n % i == 0) return false;
  }
  return true;
}

Stream<int> phatSoNguyenTo(int gioiHan) async* {
  for (var n = 2; n <= gioiHan; n++) {
    if (laSoNguyenTo(n)) {
      await Future.delayed(Duration(milliseconds: 500));
      yield n;
    }
  }
}

void main() async {
  // Buoc 1
  print('=== Buoc 1: async/await ===');
  print('Bat dau chuong trinh');
  final ketQua = await taiDuLieuNguoiDung(7);
  print(ketQua);
  print('Ket thuc chuong trinh');

  // Buoc 2
  print('\n=== Buoc 2: Future.wait (song song) ===');
  var batDau = DateTime.now();
  final dsKetQua = await Future.wait([
    taiDuLieuNguoiDung(1),
    taiDuLieuNguoiDung(2),
    taiDuLieuNguoiDung(3),
  ]);
  print(dsKetQua);
  print('Tong thoi gian: ${DateTime.now().difference(batDau).inSeconds} giay');

  // Buoc 3
  print('\n=== Buoc 3: try/catch bat dong bo ===');
  for (final id in [5, -1]) {
    try {
      print(await taiDuLieuCoTheLoi(id));
    } catch (e) {
      print('Da bat duoc loi: $e');
    }
  }

  // Buoc 4
  print('\n=== Buoc 4: Stream ===');
  await for (final giaTri in demNguoc(5)) {
    print('Con lai: $giaTri');
  }
  print('Het gio!');

  // Bai tap 1
  print('\n=== Bai tap 1: dang nhap ===');
  for (final pass in ['123456', 'sai']) {
    try {
      final ok = await moPhongDangNhap('an', pass);
      print('Dang nhap thanh cong: $ok');
    } catch (e) {
      print('Dang nhap that bai: $e');
    }
  }

  // Bai tap 2: song song vs tuan tu
  print('\n=== Bai tap 2: song song vs tuan tu ===');
  batDau = DateTime.now();
  await Future.wait([for (var i = 1; i <= 5; i++) taiDuLieuNguoiDung(i)]);
  print('Song song: ${DateTime.now().difference(batDau).inSeconds} giay');

  batDau = DateTime.now();
  for (var i = 1; i <= 5; i++) {
    await taiDuLieuNguoiDung(i);
  }
  print('Tuan tu: ${DateTime.now().difference(batDau).inSeconds} giay');

  // Bai tap 3
  print('\n=== Bai tap 3: Stream so nguyen to ===');
  await for (final p in phatSoNguyenTo(30)) {
    print('So nguyen to: $p');
  }
}
