class UploadBarangKeluar {
  final String noFile;
  final String jenisDoc;
  final String noBC;
  final String tanggalBC;
  final String noSales;
  final String tanggal;
  final String packingslip;
  final String pembeli;
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final String jumlah;
  final String nilaiBarang;
  final String curr;
  final String? uploadId;
  final String? userId;
  final String? uploadDate;

  UploadBarangKeluar({
    required this.noFile,
    required this.jenisDoc,
    required this.noBC,
    required this.tanggalBC,
    required this.noSales,
    required this.tanggal,
    required this.packingslip,
    required this.pembeli,
    required this.kodeBarang,
    required this.namaBarang,
    required this.sat,
    required this.jumlah,
    required this.nilaiBarang,
    required this.curr,
    this.uploadId,
    this.userId,
    this.uploadDate,
  });

  factory UploadBarangKeluar.fromJson(Map<String, dynamic> json) {
    return UploadBarangKeluar(
      noFile: json['no_file']?.toString() ?? '',
      jenisDoc: json['jenis_doc']?.toString() ?? '',
      noBC: json['no_bc']?.toString() ?? '',
      tanggalBC: json['tanggal_bc']?.toString() ?? '',
      noSales: json['no_sales']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      packingslip: json['packingslip']?.toString() ?? '',
      pembeli: json['pembeli']?.toString() ?? '',
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      sat: json['sat']?.toString() ?? '',
      jumlah: json['jumlah']?.toString() ?? '',
      nilaiBarang: json['nilai_barang']?.toString() ?? '',
      curr: json['curr']?.toString() ?? 'IDR',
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
      'tanggal_bc': tanggalBC,
      'no_sales': noSales,
      'tanggal': tanggal,
      'packingslip': packingslip,
      'pembeli': pembeli,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'sat': sat,
      'jumlah': jumlah,
      'nilai_barang': nilaiBarang,
      'curr': curr,
      if (uploadId != null) 'upload_id': uploadId,
      if (userId != null) 'user_id': userId,
      if (uploadDate != null) 'upload_date': uploadDate,
    };
  }
}

class UploadBarangKeluarResponse {
  final bool success;
  final String message;
  final List<UploadBarangKeluar> data;
  final int? totalRecords;
  final int? currentPage;
  final int? totalPages;

  UploadBarangKeluarResponse({
    required this.success,
    required this.message,
    required this.data,
    this.totalRecords,
    this.currentPage,
    this.totalPages,
  });

  factory UploadBarangKeluarResponse.fromJson(Map<String, dynamic> json) {
    try {
      return UploadBarangKeluarResponse(
        success: json['success'] ?? false,
        message: json['message']?.toString() ?? '',
        totalRecords: json['total_records'],
        currentPage: json['current_page'],
        totalPages: json['total_pages'],
        data: (json['data'] as List<dynamic>?)
            ?.map((item) {
              try {
                return UploadBarangKeluar.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing item: $e, data: $item');
                return UploadBarangKeluar(
                  noFile: '',
                  jenisDoc: '',
                  noBC: '',
                  tanggalBC: '',
                  noSales: '',
                  tanggal: '',
                  packingslip: '',
                  pembeli: 'Error parsing data',
                  kodeBarang: '',
                  namaBarang: '',
                  sat: '',
                  jumlah: '0',
                  nilaiBarang: '0',
                  curr: 'IDR',
                );
              }
            })
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing response: $e');
      return UploadBarangKeluarResponse(
        success: false,
        message: 'Error parsing response: $e',
        data: [],
      );
    }
  }
}

class FileUploadKeluarResponse {
  final bool success;
  final String message;
  final int? uploadedRecords;
  final int? errorRecords;
  final List<String>? errors;

  FileUploadKeluarResponse({
    required this.success,
    required this.message,
    this.uploadedRecords,
    this.errorRecords,
    this.errors,
  });

  factory FileUploadKeluarResponse.fromJson(Map<String, dynamic> json) {
    return FileUploadKeluarResponse(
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

class TemplateKeluarDownloadResponse {
  final bool success;
  final String message;
  final String? downloadUrl;
  final String? fileName;

  TemplateKeluarDownloadResponse({
    required this.success,
    required this.message,
    this.downloadUrl,
    this.fileName,
  });

  factory TemplateKeluarDownloadResponse.fromJson(Map<String, dynamic> json) {
    return TemplateKeluarDownloadResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      fileName: json['file_name']?.toString(),
    );
  }
}
