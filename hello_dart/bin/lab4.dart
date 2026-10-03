import 'dart:io';

// ===== Bước 1: Lớp cơ bản =====
class TaiKhoan {
  final String chuTaiKhoan;
  double soDu;

  TaiKhoan(this.chuTaiKhoan, {this.soDu = 0});

  void napTien(double soTien) {
    soDu += soTien;
    print('$chuTaiKhoan nap $soTien, so du moi: $soDu');
  }

  bool rutTien(double soTien) {
    if (soTien > soDu) {
      print('$chuTaiKhoan rut that bai: khong du so du');
      return false;
    }
    soDu -= soTien;
    return true;
  }

  @override
  String toString() => 'TaiKhoan($chuTaiKhoan, so du: $soDu)';
}

// ===== Bước 2: Kế thừa và đa hình =====
class TaiKhoanTietKiem extends TaiKhoan {
  final double laiSuatNam;

  TaiKhoanTietKiem(super.chuTaiKhoan, this.laiSuatNam, {super.soDu});

  void congLaiThang() {
    final tien = soDu * laiSuatNam / 12;
    napTien(tien);
  }

  @override
  bool rutTien(double soTien) {
    print('Luu y: rut tu tai khoan tiet kiem co the mat lai suat.');
    return super.rutTien(soTien);
  }
}

// ===== Bước 3: Lớp trừu tượng =====
abstract class CoTheInSaoKe {
  String inSaoKe();
}

class TaiKhoanThanhToan extends TaiKhoan implements CoTheInSaoKe {
  TaiKhoanThanhToan(super.chuTaiKhoan, {super.soDu});

  @override
  String inSaoKe() => 'Sao ke: $chuTaiKhoan - So du hien tai: $soDu';
}

// ===== Bước 4: Mixin =====
mixin GhiNhatKy {
  final List<String> nhatKy = [];
  void ghi(String noiDung) {
    nhatKy.add(noiDung);
    print('[LOG] $noiDung');
  }
}

class TaiKhoanVIP extends TaiKhoan with GhiNhatKy {
  TaiKhoanVIP(super.chuTaiKhoan, {super.soDu});

  @override
  void napTien(double soTien) {
    super.napTien(soTien);
    ghi('Nap $soTien vao tai khoan VIP');
  }
}

// ===== Bài tập cuối lab =====

// Bài 1: tài khoản trả góp
class TaiKhoanTraGop extends TaiKhoan {
  double soNoConLai;

  TaiKhoanTraGop(super.chuTaiKhoan, this.soNoConLai, {super.soDu});

  @override
  bool rutTien(double soTien) {
    final ketQua = super.rutTien(soTien);
    if (ketQua && soNoConLai > 0) {
      final tienTru = soTien < soNoConLai ? soTien : soNoConLai;
      soNoConLai -= tienTru;
      print('$chuTaiKhoan da tra $tienTru vao no, con lai: $soNoConLai');
    }
    return ketQua;
  }
}

// Bài 2: in báo cáo đa hình
void inTongKet(List<TaiKhoan> danhSach) {
  for (final tk in danhSach) {
    print(tk.toString());
  }
}

// Bài 4 (nâng cao): mixin cảnh báo giao dịch lớn
mixin KiemTraGianLan {
  void canhBao(double soTien) {
    if (soTien > 50000000) {
      print('CANH BAO: giao dich $soTien vuot muc an toan!');
    }
  }
}

class TaiKhoanVIPAnToan extends TaiKhoan with GhiNhatKy, KiemTraGianLan {
  TaiKhoanVIPAnToan(super.chuTaiKhoan, {super.soDu});

  @override
  bool rutTien(double soTien) {
    canhBao(soTien);
    final ketQua = super.rutTien(soTien);
    if (ketQua) ghi('Rut $soTien khoi tai khoan VIP');
    return ketQua;
  }
}

void main() {
  // ----- Bước 1 -----
  final tk1 = TaiKhoan('An', soDu: 1000000);
  tk1.napTien(500000);
  tk1.rutTien(2000000); // that bai, khong du so du
  tk1.rutTien(300000);
  print(tk1); // Dart tu goi toString()

  print('---');

  // ----- Bước 2 -----
  final tkTietKiem = TaiKhoanTietKiem('Binh', 0.06, soDu: 10000000);
  tkTietKiem.congLaiThang();
  tkTietKiem.congLaiThang();
  tkTietKiem.rutTien(2000000); // van goi duoc rutTien cua lop cha qua super

  print('---');

  // ----- Bước 3 -----
  // CoTheInSaoKe(); // neu bo comment dong nay se loi bien dich: khong the khoi tao lop truu tuong
  final tkThanhToan = TaiKhoanThanhToan('Chi', soDu: 3000000);
  print(tkThanhToan.inSaoKe());

  print('---');

  // ----- Bước 4 -----
  final tkVip = TaiKhoanVIP('Dung', soDu: 5000000);
  tkVip.napTien(1000000);
  tkVip.napTien(2000000);
  print('Nhat ky: ${tkVip.nhatKy}');

  print('=== Bai tap cuoi lab ===');

  // ----- Bài 1 -----
  final tkTraGop = TaiKhoanTraGop('Em', 5000000, soDu: 2000000);
  tkTraGop.rutTien(1000000);
  tkTraGop.rutTien(4000000);

  print('---');

  // ----- Bài 2: đa hình -----
  final danhSach = <TaiKhoan>[tk1, tkTietKiem, tkThanhToan, tkVip, tkTraGop];
  inTongKet(danhSach);

  print('---');

  // ----- Bài 4: mixin canh bao -----
  final tkAnToan = TaiKhoanVIPAnToan('Giang', soDu: 100000000);
  tkAnToan.rutTien(60000000); // vuot 50 trieu -> canh bao
  tkAnToan.rutTien(1000000);  // binh thuong

  print('---');

  // ----- Test nhap tay -----
  print('=== Test nhap tay ===');
  final tkTest = TaiKhoan('Ban', soDu: 1000000);
  print('So du ban dau: ${tkTest.soDu}');

  stdout.write('Nhap so tien muon nap: ');
  final soTienNap = double.tryParse(stdin.readLineSync() ?? '');
  if (soTienNap != null) tkTest.napTien(soTienNap);

  stdout.write('Nhap so tien muon rut: ');
  final soTienRut = double.tryParse(stdin.readLineSync() ?? '');
  if (soTienRut != null) tkTest.rutTien(soTienRut);

  print(tkTest);
}