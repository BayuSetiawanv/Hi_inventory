class MutasiBarangSisa {
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String periode;
  final String tahun;
  final String saldoAwal;
  final String pemasukan;
  final String pengeluaran;
  final String penyesuaian;
  final String saldoAkhir;
  final String stockOpname;
  final String selisih;
  final String keterangan;
  final String? typeEpt;

  MutasiBarangSisa({
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.periode,
    required this.tahun,
    required this.saldoAwal,
    required this.pemasukan,
    required this.pengeluaran,
    required this.penyesuaian,
    required this.saldoAkhir,
    required this.stockOpname,
    required this.selisih,
    required this.keterangan,
    this.typeEpt,
  });

  factory MutasiBarangSisa.fromJson(Map<String, dynamic> json) {
    return MutasiBarangSisa(
      kodeBarang: json['kode_barang']?.toString() ?? '-',
      namaBarang: json['nama_barang']?.toString() ?? '-',
      sat: json['sat']?.toString() ?? '-',
      periode: json['periode']?.toString() ?? '',
      tahun: json['tahun']?.toString() ?? '',
      saldoAwal: json['saldo_awal']?.toString() ?? '0.00',
      pemasukan: json['pemasukan']?.toString() ?? '0.00',
      pengeluaran: json['pengeluaran']?.toString() ?? '0.00',
      penyesuaian: json['penyesuaian']?.toString() ?? '0.00',
      saldoAkhir: json['saldo_akhir']?.toString() ?? '0.00',
      stockOpname: json['stock_opname']?.toString() ?? '0.00',
      selisih: json['selisih']?.toString() ?? '0.00',
      keterangan: json['keterangan']?.toString() ?? '-',
      typeEpt: json['type_ept']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'sat': sat,
      'periode': periode,
      'tahun': tahun,
      'saldo_awal': saldoAwal,
      'pemasukan': pemasukan,
      'pengeluaran': pengeluaran,
      'penyesuaian': penyesuaian,
      'saldo_akhir': saldoAkhir,
      'stock_opname': stockOpname,
      'selisih': selisih,
      'keterangan': keterangan,
      if (typeEpt != null) 'type_ept': typeEpt,
    };
  }

  // Helper methods untuk styling UI
  bool get hasPenyesuaianPositif => penyesuaian.startsWith('+');
  bool get hasPenyesuaianNegatif => penyesuaian.startsWith('-');
  bool get hasSelisihPositif => selisih.startsWith('+');
  bool get hasSelisihNegatif => selisih.startsWith('-');
}

class MutasiBarangSisaResponse {
  final bool success;
  final String message;
  final List<MutasiBarangSisa> data;

  MutasiBarangSisaResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory MutasiBarangSisaResponse.fromJson(Map<String, dynamic> json) {
    try {
      return MutasiBarangSisaResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return MutasiBarangSisa.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return MutasiBarangSisa(
                  kodeBarang: '-',
                  namaBarang: '-',
                  sat: '-',
                  periode: '',
                  tahun: '',
                  saldoAwal: '0.00',
                  pemasukan: '0.00',
                  pengeluaran: '0.00',
                  penyesuaian: '0.00',
                  saldoAkhir: '0.00',
                  stockOpname: '0.00',
                  selisih: '0.00',
                  keterangan: 'Error parsing data',
                );
              }
            })
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing response: $e');
      return MutasiBarangSisaResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class ExportBarangSisaResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  ExportBarangSisaResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory ExportBarangSisaResponse.fromJson(Map<String, dynamic> json) {
    return ExportBarangSisaResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
