import 'package:equatable/equatable.dart';

class UploadBarangKeluar extends Equatable {
  final String id;
  final String noFile;
  final String jenisDoc;
  final String noBc;
  final DateTime tanggalBc;
  final String noSales;
  final DateTime tanggal;
  final String packingslip;
  final String pembeli;
  final String kodeBarang;
  final String namaBarang;
  final String sat;
  final int jumlah;
  final double nilaiBarang;
  final String curr;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UploadBarangKeluar({
    required this.id,
    required this.noFile,
    required this.jenisDoc,
    required this.noBc,
    required this.tanggalBc,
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
    required this.createdAt,
    required this.updatedAt,
  });

  UploadBarangKeluar copyWith({
    String? id,
    String? noFile,
    String? jenisDoc,
    String? noBc,
    DateTime? tanggalBc,
    String? noSales,
    DateTime? tanggal,
    String? packingslip,
    String? pembeli,
    String? kodeBarang,
    String? namaBarang,
    String? sat,
    int? jumlah,
    double? nilaiBarang,
    String? curr,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UploadBarangKeluar(
      id: id ?? this.id,
      noFile: noFile ?? this.noFile,
      jenisDoc: jenisDoc ?? this.jenisDoc,
      noBc: noBc ?? this.noBc,
      tanggalBc: tanggalBc ?? this.tanggalBc,
      noSales: noSales ?? this.noSales,
      tanggal: tanggal ?? this.tanggal,
      packingslip: packingslip ?? this.packingslip,
      pembeli: pembeli ?? this.pembeli,
      kodeBarang: kodeBarang ?? this.kodeBarang,
      namaBarang: namaBarang ?? this.namaBarang,
      sat: sat ?? this.sat,
      jumlah: jumlah ?? this.jumlah,
      nilaiBarang: nilaiBarang ?? this.nilaiBarang,
      curr: curr ?? this.curr,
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
        tanggalBc,
        noSales,
        tanggal,
        packingslip,
        pembeli,
        kodeBarang,
        namaBarang,
        sat,
        jumlah,
        nilaiBarang,
        curr,
        createdAt,
        updatedAt,
      ];
}
