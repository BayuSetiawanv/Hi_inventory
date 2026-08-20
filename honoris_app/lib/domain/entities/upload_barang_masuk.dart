import 'package:equatable/equatable.dart';

class UploadBarangMasuk extends Equatable {
  final String id;
  final String noFile;
  final String jenisDoc;
  final String noBc;
  final DateTime tglBc;
  final String noPo;
  final DateTime tglIn;
  final String noSj;
  final String vendor;
  final String namaVendor;
  final String kodeBarang;
  final String namaBarang;
  final String satuan;
  final int jumlah;
  final double nilaiBarang;
  final String currency;
  final String remark;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UploadBarangMasuk({
    required this.id,
    required this.noFile,
    required this.jenisDoc,
    required this.noBc,
    required this.tglBc,
    required this.noPo,
    required this.tglIn,
    required this.noSj,
    required this.vendor,
    required this.namaVendor,
    required this.kodeBarang,
    required this.namaBarang,
    required this.satuan,
    required this.jumlah,
    required this.nilaiBarang,
    required this.currency,
    required this.remark,
    required this.createdAt,
    required this.updatedAt,
  });

  UploadBarangMasuk copyWith({
    String? id,
    String? noFile,
    String? jenisDoc,
    String? noBc,
    DateTime? tglBc,
    String? noPo,
    DateTime? tglIn,
    String? noSj,
    String? vendor,
    String? namaVendor,
    String? kodeBarang,
    String? namaBarang,
    String? satuan,
    int? jumlah,
    double? nilaiBarang,
    String? currency,
    String? remark,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UploadBarangMasuk(
      id: id ?? this.id,
      noFile: noFile ?? this.noFile,
      jenisDoc: jenisDoc ?? this.jenisDoc,
      noBc: noBc ?? this.noBc,
      tglBc: tglBc ?? this.tglBc,
      noPo: noPo ?? this.noPo,
      tglIn: tglIn ?? this.tglIn,
      noSj: noSj ?? this.noSj,
      vendor: vendor ?? this.vendor,
      namaVendor: namaVendor ?? this.namaVendor,
      kodeBarang: kodeBarang ?? this.kodeBarang,
      namaBarang: namaBarang ?? this.namaBarang,
      satuan: satuan ?? this.satuan,
      jumlah: jumlah ?? this.jumlah,
      nilaiBarang: nilaiBarang ?? this.nilaiBarang,
      currency: currency ?? this.currency,
      remark: remark ?? this.remark,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        noFile,
        jenisDoc,
        noBc,
        tglBc,
        noPo,
        tglIn,
        noSj,
        vendor,
        namaVendor,
        kodeBarang,
        namaBarang,
        satuan,
        jumlah,
        nilaiBarang,
        currency,
        remark,
        createdAt,
        updatedAt,
      ];
}
