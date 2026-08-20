class MutasiMesin {
  final String kodeMesin;
  final String namaMesin;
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

  MutasiMesin({
    required this.kodeMesin,
    required this.namaMesin,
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

  factory MutasiMesin.fromJson(Map<String, dynamic> json) {
    return MutasiMesin(
      kodeMesin: json['kode_mesin']?.toString() ?? '-',
      namaMesin: json['nama_mesin']?.toString() ?? '-',
      sat: json['sat']?.toString() ?? '-',
      periode: json['periode']?.toString() ?? '',
      tahun: json['tahun']?.toString() ?? '',
      saldoAwal: json['saldo_awal']?.toString() ?? '0',
      pemasukan: json['pemasukan']?.toString() ?? '0',
      pengeluaran: json['pengeluaran']?.toString() ?? '0',
      penyesuaian: json['penyesuaian']?.toString() ?? '0',
      saldoAkhir: json['saldo_akhir']?.toString() ?? '0',
      stockOpname: json['stock_opname']?.toString() ?? '0',
      selisih: json['selisih']?.toString() ?? '0',
      keterangan: json['keterangan']?.toString() ?? '-',
      typeEpt: json['type_ept']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_mesin': kodeMesin,
      'nama_mesin': namaMesin,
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

class MutasiMesinResponse {
  final bool success;
  final String message;
  final List<MutasiMesin> data;

  MutasiMesinResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory MutasiMesinResponse.fromJson(Map<String, dynamic> json) {
    try {
      return MutasiMesinResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return MutasiMesin.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return MutasiMesin(
                  kodeMesin: '-',
                  namaMesin: '-',
                  sat: '-',
                  periode: '',
                  tahun: '',
                  saldoAwal: '0',
                  pemasukan: '0',
                  pengeluaran: '0',
                  penyesuaian: '0',
                  saldoAkhir: '0',
                  stockOpname: '0',
                  selisih: '0',
                  keterangan: 'Error parsing data',
                );
              }
            })
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing response: $e');
      return MutasiMesinResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class ExportMesinResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  ExportMesinResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory ExportMesinResponse.fromJson(Map<String, dynamic> json) {
    return ExportMesinResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
