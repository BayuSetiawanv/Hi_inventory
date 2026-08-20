class PengeluaranBarang {
  final String jenisBC;
  final String noBC;
  final String noDO;
  final String tanggalProses;
  final String pembeli;
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String jumlah;
  final String nilaiBarang;
  final String curr;
  final String remark;

  PengeluaranBarang({
    required this.jenisBC,
    required this.noBC,
    required this.noDO,
    required this.tanggalProses,
    required this.pembeli,
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.jumlah,
    required this.nilaiBarang,
    required this.curr,
    required this.remark,
  });

  factory PengeluaranBarang.fromJson(Map<String, dynamic> json) {
    return PengeluaranBarang(
      jenisBC: json['jenis_bc']?.toString() ?? '-',
      noBC: json['no_bc']?.toString() ?? '-',
      noDO: json['no_do']?.toString() ?? '-',
      tanggalProses: json['tanggal_proses']?.toString() ?? '-',
      pembeli: json['pembeli']?.toString() ?? '-',
      kodeBarang: json['kode_barang']?.toString() ?? '-',
      namaBarang: json['nama_barang']?.toString() ?? '-',
      sat: json['sat']?.toString() ?? '-',
      jumlah: json['jumlah']?.toString() ?? '0',
      nilaiBarang: json['nilai_barang']?.toString() ?? '0',
      curr: json['curr']?.toString() ?? 'IDR',
      remark: json['remark']?.toString() ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jenis_bc': jenisBC,
      'no_bc': noBC,
      'no_do': noDO,
      'tanggal_proses': tanggalProses,
      'pembeli': pembeli,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'sat': sat,
      'jumlah': jumlah,
      'nilai_barang': nilaiBarang,
      'curr': curr,
      'remark': remark,
    };
  }
}

class PengeluaranBarangResponse {
  final bool success;
  final String message;
  final List<PengeluaranBarang> data;
  final int? totalRecords;

  PengeluaranBarangResponse({
    required this.success,
    required this.message,
    required this.data,
    this.totalRecords,
  });

  factory PengeluaranBarangResponse.fromJson(Map<String, dynamic> json) {
    try {
      return PengeluaranBarangResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        totalRecords: json['total_records'],
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return PengeluaranBarang.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return PengeluaranBarang(
                  jenisBC: '-',
                  noBC: '-',
                  noDO: '-',
                  tanggalProses: '-',
                  pembeli: '-',
                  kodeBarang: '-',
                  namaBarang: 'Error parsing data',
                  sat: '-',
                  jumlah: '0',
                  nilaiBarang: '0',
                  curr: 'IDR',
                  remark: 'Error',
                );
              }
            })
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing response: $e');
      return PengeluaranBarangResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class PengeluaranBarangRequest {
  final String? tanggalAwal;
  final String? tanggalAkhir;
  final String? jenisDoc;
  final String? noBC;
  final String? pilihFilter;
  final String? isiFilter;

  PengeluaranBarangRequest({
    this.tanggalAwal,
    this.tanggalAkhir,
    this.jenisDoc,
    this.noBC,
    this.pilihFilter,
    this.isiFilter,
  });

  Map<String, dynamic> toJson() {
    return {
      if (tanggalAwal != null) 'tanggal_awal': tanggalAwal,
      if (tanggalAkhir != null) 'tanggal_akhir': tanggalAkhir,
      if (jenisDoc != null) 'jenis_doc': jenisDoc,
      if (noBC != null) 'no_bc': noBC,
      if (pilihFilter != null) 'pilih_filter': pilihFilter,
      if (isiFilter != null) 'isi_filter': isiFilter,
    };
  }

  Map<String, String> toQueryParams() {
    final Map<String, String> params = {};
    if (tanggalAwal != null) params['tanggal_awal'] = tanggalAwal!;
    if (tanggalAkhir != null) params['tanggal_akhir'] = tanggalAkhir!;
    if (jenisDoc != null) params['jenis_doc'] = jenisDoc!;
    if (noBC != null) params['no_bc'] = noBC!;
    if (pilihFilter != null) params['pilih_filter'] = pilihFilter!;
    if (isiFilter != null) params['isi_filter'] = isiFilter!;
    return params;
  }
}

class ExportPengeluaranResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  ExportPengeluaranResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory ExportPengeluaranResponse.fromJson(Map<String, dynamic> json) {
    return ExportPengeluaranResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
