class SummaryBarangJadi {
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String saldoAwal;
  final String pemasukan;
  final String pengeluaran;
  final String penyesuaian;
  final String saldoAkhir;
  final String keterangan;

  SummaryBarangJadi({
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.saldoAwal,
    required this.pemasukan,
    required this.pengeluaran,
    required this.penyesuaian,
    required this.saldoAkhir,
    required this.keterangan,
  });

  factory SummaryBarangJadi.fromJson(Map<String, dynamic> json) {
    return SummaryBarangJadi(
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      sat: json['sat']?.toString() ?? '',
      saldoAwal: json['saldo_awal']?.toString() ?? '0',
      pemasukan: json['pemasukan']?.toString() ?? '0',
      pengeluaran: json['pengeluaran']?.toString() ?? '0',
      penyesuaian: json['penyesuaian']?.toString() ?? '0',
      saldoAkhir: json['saldo_akhir']?.toString() ?? '0',
      keterangan: json['keterangan']?.toString() ?? '',
    );
  }
}

class SummaryBarangJadiResponse {
  final bool success;
  final String message;
  final List<SummaryBarangJadi> data;
  final int? totalItems; // ubah dari totalRecords
  final int? currentPage;
  final int? totalPages;

  SummaryBarangJadiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.totalItems,
    this.currentPage,
    this.totalPages,
  });

  factory SummaryBarangJadiResponse.fromJson(Map<String, dynamic> json) {
    return SummaryBarangJadiResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      totalItems: json['total_items'] ?? json['totalRecords'] ?? json['total_records'], // support beberapa kemungkinan key
      currentPage: json['current_page'],
      totalPages: json['total_pages'],
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => SummaryBarangJadi.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SummaryBarangJadiRequest {
  final String tanggalAwal;
  final String tanggalAkhir;
  final String? filter;
  final int page;
  final int perPage;

  SummaryBarangJadiRequest({
    required this.tanggalAwal,
    required this.tanggalAkhir,
    this.filter,
    this.page = 1,
    this.perPage = 50,
  });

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

class ExportBarangJadiSummaryResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  ExportBarangJadiSummaryResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory ExportBarangJadiSummaryResponse.fromJson(Map<String, dynamic> json) {
    return ExportBarangJadiSummaryResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
