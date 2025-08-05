class QrCode {
  final int id;
  final String nama;
  final String nim;

  QrCode({required this.id, required this.nama, required this.nim});

  factory QrCode.fromJson(Map<String, dynamic> json) {
    return QrCode(id: json['id'], nama: json['nama'], nim: json['nim']);
  }
}
