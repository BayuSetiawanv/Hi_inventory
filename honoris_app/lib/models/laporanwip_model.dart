class LaporanWip {
  final String? kodeBarang;
  final String? namaBarang;
  final String? sat;
  final num? jumlah;
  final String? keterangan;

  LaporanWip({
    this.kodeBarang,
    this.namaBarang,
    this.sat,
    this.jumlah,
    this.keterangan,
  });

  factory LaporanWip.fromJson(Map<String, dynamic> json) {
    return LaporanWip(
      kodeBarang: json['kode_barang']?.toString(),
      namaBarang: json['nama_barang']?.toString(),
      sat: json['sat']?.toString(),
      jumlah: json['jumlah'],
      keterangan: json['keterangan']?.toString(),
    );
  }
}
