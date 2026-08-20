class MutasiBahanBaku {
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String saldoAwal;
  final String pemasukan;
  final String pengeluaran;
  final String penyesuaian;
  final String saldoAkhir;
  final String stockOpname;
  final String selisih;
  final String keterangan;

  MutasiBahanBaku({
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.saldoAwal,
    required this.pemasukan,
    required this.pengeluaran,
    required this.penyesuaian,
    required this.saldoAkhir,
    required this.stockOpname,
    required this.selisih,
    required this.keterangan,
  });

  factory MutasiBahanBaku.fromJson(Map<String, dynamic> json) {
    return MutasiBahanBaku(
      kodeBarang: json['kode_barang'] ?? '',
      namaBarang: json['nama_barang'] ?? '',
      sat: json['sat'] ?? '',
      saldoAwal: json['saldo_awal'] ?? '',
      pemasukan: json['pemasukan'] ?? '',
      pengeluaran: json['pengeluaran'] ?? '',
      penyesuaian: json['penyesuaian'] ?? '',
      saldoAkhir: json['saldo_akhir'] ?? '',
      stockOpname: json['stock_opname'] ?? '',
      selisih: json['selisih'] ?? '',
      keterangan: json['keterangan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'sat': sat,
      'saldo_awal': saldoAwal,
      'pemasukan': pemasukan,
      'pengeluaran': pengeluaran,
      'penyesuaian': penyesuaian,
      'saldo_akhir': saldoAkhir,
      'stock_opname': stockOpname,
      'selisih': selisih,
      'keterangan': keterangan,
    };
  }
}

class MutasiBahanBakuResponse {
  final bool success;
  final String message;
  final List<MutasiBahanBaku> data;

  MutasiBahanBakuResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory MutasiBahanBakuResponse.fromJson(Map<String, dynamic> json) {
    return MutasiBahanBakuResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => MutasiBahanBaku.fromJson(item))
          .toList() ?? [],
    );
  }
}
