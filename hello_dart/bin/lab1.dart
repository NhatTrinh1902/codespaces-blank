void main() {
  final ten = 'Sinh vien';
  print('Xin chao, $ten! Day la chuong trinh Dart dau tien.');
  for (var i = 1; i <= 5; i++) {
    print('Dem: $i');
  }

  int tuoi = 20;
  print('Năm sau bạn sẽ ${tuoi + 1} tuổi');
  
  int i = 1;
  while (i <= 10) {
    print('5 x $i = ${5 * i}');
    i++;
  }
}