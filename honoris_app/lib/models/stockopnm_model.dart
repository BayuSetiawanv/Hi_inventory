class StockOpname {
  final String? noBeritaAcara;
  final String? nfile;
  final String? kodeBarang;
  final String? namaBarang;
  final String? sat;
  final dynamic jumlah;
  final dynamic actual;
  final dynamic deviasi;
  final String? keterangan;

  StockOpname({
    this.noBeritaAcara,
    this.nfile,
    this.kodeBarang,
    this.namaBarang,
    this.sat,
    this.jumlah,
    this.actual,
    this.deviasi,
    this.keterangan,
  });

  factory StockOpname.fromJson(Map<String, dynamic> json) {
    return StockOpname(
      noBeritaAcara: json['no_berita_acara']?.toString(),
      nfile: json['nfile']?.toString(),
      kodeBarang: json['kode_barang']?.toString(),
      namaBarang: json['nama_barang']?.toString(),
      sat: json['sat']?.toString(),
      jumlah: json['jumlah'],
      actual: json['actual'],
      deviasi: json['deviasi'],
      keterangan: json['keterangan']?.toString(),
    );
  }
}