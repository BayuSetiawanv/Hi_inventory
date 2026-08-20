class SummaryBahanBaku {
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String saldoAwal;
  final String pemasukan;
  final String pengeluaran;
  final String penyesuaian;
  final String saldoAkhir;
  final String keterangan;
  final String? tanggalAwal;
  final String? tanggalAkhir;

  SummaryBahanBaku({
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.saldoAwal,
    required this.pemasukan,
    required this.pengeluaran,
    required this.penyesuaian,
    required this.saldoAkhir,
    required this.keterangan,
    this.tanggalAwal,
    this.tanggalAkhir,
  });

  factory SummaryBahanBaku.fromJson(Map<String, dynamic> json) {
    return SummaryBahanBaku(
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      sat: json['sat']?.toString() ?? '',
      saldoAwal: json['saldo_awal']?.toString() ?? '0.00',
      pemasukan: json['pemasukan']?.toString() ?? '0.00',
      pengeluaran: json['pengeluaran']?.toString() ?? '0.00',
      penyesuaian: json['penyesuaian']?.toString() ?? '0.00',
      saldoAkhir: json['saldo_akhir']?.toString() ?? '0.00',
      keterangan: json['keterangan']?.toString() ?? '',
      tanggalAwal: json['tanggal_awal']?.toString(),
      tanggalAkhir: json['tanggal_akhir']?.toString(),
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
      'keterangan': keterangan,
      if (tanggalAwal != null) 'tanggal_awal': tanggalAwal,
      if (tanggalAkhir != null) 'tanggal_akhir': tanggalAkhir,
    };
  }
}

class SummaryBahanBakuResponse {
  final bool success;
  final String message;
  final List<SummaryBahanBaku> data;
  final int? totalRecords;
  final int? currentPage;
  final int? totalPages;

  SummaryBahanBakuResponse({
    required this.success,
    required this.message,
    required this.data,
    this.totalRecords,
    this.currentPage,
    this.totalPages,
  });

  factory SummaryBahanBakuResponse.fromJson(Map<String, dynamic> json) {
    try {
      return SummaryBahanBakuResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        totalRecords: json['total_records'],
        currentPage: json['current_page'],
        totalPages: json['total_pages'],
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return SummaryBahanBaku.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return SummaryBahanBaku(
                  kodeBarang: '',
                  namaBarang: 'Error parsing data',
                  sat: '',
                  saldoAwal: '0.00',
                  pemasukan: '0.00',
                  pengeluaran: '0.00',
                  penyesuaian: '0.00',
                  saldoAkhir: '0.00',
                  keterangan: 'Error',
                );
              }
            })
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing response: $e');
      return SummaryBahanBakuResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class SummaryBahanBakuRequest {
  final String tanggalAwal;
  final String tanggalAkhir;
  final String? filter;
  final int page;
  final int perPage;

  SummaryBahanBakuRequest({
    required this.tanggalAwal,
    required this.tanggalAkhir,
    this.filter,
    this.page = 1,
    this.perPage = 50,
  });

  Map<String, dynamic> toJson() {
    return {
      'tanggal_awal': tanggalAwal,
      'tanggal_akhir': tanggalAkhir,
      if (filter != null && filter!.isNotEmpty) 'filter': filter,
      'page': page,
      'per_page': perPage,
    };
  }

  Map<String, String> toQueryParams() {
    final params = <String, String>{
      'tanggal_awal': tanggalAwal,
      'tanggal_akhir': tanggalAkhir,
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    
    if (filter != null && filter!.isNotEmpty) {
      params['filter'] = filter!;
    }
    
    return params;
  }
}

class ExportSummaryResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  ExportSummaryResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory ExportSummaryResponse.fromJson(Map<String, dynamic> json) {
    return ExportSummaryResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
