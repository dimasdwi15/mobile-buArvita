class Siswa {
  final int? id;
  final String nama;
  final String tingkatan;
  final String tahunMasuk;
  final String? tahunKeluar;

  Siswa({
    this.id,
    required this.nama,
    required this.tingkatan,
    required this.tahunMasuk,
    this.tahunKeluar,
  });

  factory Siswa.fromJson(Map<String, dynamic> json) {
    return Siswa(
      id: json['id'],
      nama: json['nama'] ?? '',
      tingkatan: json['tingkatan'] ?? '',
      tahunMasuk: json['tahun_masuk']?.toString() ?? '',
      tahunKeluar: json['tahun_keluar']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'tingkatan': tingkatan,
        'tahun_masuk': tahunMasuk,
        'tahun_keluar': tahunKeluar,
      };
}