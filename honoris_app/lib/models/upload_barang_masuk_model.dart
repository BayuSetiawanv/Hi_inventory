class UploadBarangMasuk {
  final String noFile;
  final String jenisDoc;
  final String noBC;
  final String tglBC;
  final String noPO;
  final String tglIn;
  final String noSJ;
  final String vendor;
  final String namaVendor;
  final String kodeBarang;
  final String namaBarang;
  final String satuan;
  final String jumlah;
  final String nilaiBarang;
  final String curr;
  final String remark;
  final String? uploadId;
  final String? userId;
  final String? uploadDate;

  UploadBarangMasuk({
    required this.noFile,
    required this.jenisDoc,
    required this.noBC,
    required this.tglBC,
    required this.noPO,
    required this.tglIn,
    required this.noSJ,
    required this.vendor,
    required this.namaVendor,
    required this.kodeBarang,
    required this.namaBarang,
    required this.satuan,
    required this.jumlah,
    required this.nilaiBarang,
    required this.curr,
    required this.remark,
    this.uploadId,
    this.userId,
    this.uploadDate,
  });

  factory UploadBarangMasuk.fromJson(Map<String, dynamic> json) {
    return UploadBarangMasuk(
      noFile: json['no_file']?.toString() ?? '',
      jenisDoc: json['jenis_doc']?.toString() ?? '',
      noBC: json['no_bc']?.toString() ?? '',
      tglBC: json['tgl_bc']?.toString() ?? '',
      noPO: json['no_po']?.toString() ?? '',
      tglIn: json['tgl_in']?.toString() ?? '',
      noSJ: json['no_sj']?.toString() ?? '',
      vendor: json['vendor']?.toString() ?? '',
      namaVendor: json['nama_vendor']?.toString() ?? '',
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? '',
      jumlah: json['jumlah']?.toString() ?? '',
      nilaiBarang: json['nilai_barang']?.toString() ?? '',
      curr: json['curr']?.toString() ?? 'IDR',
      remark: json['remark']?.toString() ?? '',
      uploadId: json['upload_id']?.toString(),
      userId: json['user_id']?.toString(),
      uploadDate: json['upload_date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no_file': noFile,
      'jenis_doc': jenisDoc,
      'no_bc': noBC,
      'tgl_bc': tglBC,
      'no_po': noPO,
      'tgl_in': tglIn,
      'no_sj': noSJ,
      'vendor': vendor,
      'nama_vendor': namaVendor,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'satuan': satuan,
      'jumlah': jumlah,
      'nilai_barang': nilaiBarang,
      'curr': curr,
      'remark': remark,
      if (uploadId != null) 'upload_id': uploadId,
      if (userId != null) 'user_id': userId,
      if (uploadDate != null) 'upload_date': uploadDate,
    };
  }
}

class UploadBarangMasukResponse {
  final bool success;
  final String message;
  final List<UploadBarangMasuk> data;
  final int? totalRecords;
  final int? currentPage;
  final int? totalPages;

  UploadBarangMasukResponse({
    required this.success,
    required this.message,
    required this.data,
    this.totalRecords,
    this.currentPage,
    this.totalPages,
  });

  factory UploadBarangMasukResponse.fromJson(Map<String, dynamic> json) {
    try {
      return UploadBarangMasukResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        totalRecords: json['total_records'],
        currentPage: json['current_page'],
        totalPages: json['total_pages'],
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return UploadBarangMasuk.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return UploadBarangMasuk(
                  noFile: '',
                  jenisDoc: '',
                  noBC: '',
                  tglBC: '',
                  noPO: '',
                  tglIn: '',
                  noSJ: '',
                  vendor: '',
                  namaVendor: 'Error parsing data',
                  kodeBarang: '',
                  namaBarang: '',
                  satuan: '',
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
      return UploadBarangMasukResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class FileUploadResponse {
  final bool success;
  final String message;
  final int? uploadedRecords;
  final int? errorRecords;
  final List<String>? errors;

  FileUploadResponse({
    required this.success,
    required this.message,
    this.uploadedRecords,
    this.errorRecords,
    this.errors,
  });

  factory FileUploadResponse.fromJson(Map<String, dynamic> json) {
    return FileUploadResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      uploadedRecords: json['uploaded_records'],
      errorRecords: json['error_records'],
      errors: (json['errors'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }
}

class TemplateDownloadResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  TemplateDownloadResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory TemplateDownloadResponse.fromJson(Map<String, dynamic> json) {
    return TemplateDownloadResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
