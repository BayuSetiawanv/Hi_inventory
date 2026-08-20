import 'package:dartz/dartz.dart';
import '../entities/upload_barang_keluar.dart';
import '../entities/pagination_result.dart';
import '../../core/error/failures.dart';

abstract class UploadBarangKeluarRepository {
  Future<Either<Failure, PaginationResult<UploadBarangKeluar>>> getUploadData({
    required int page,
    required int pageSize,
    String? search,
  });

  Future<Either<Failure, UploadBarangKeluar>> createUploadData(
    UploadBarangKeluar data,
  );

  Future<Either<Failure, List<UploadBarangKeluar>>> importFromFile(
    String filePath,
  );

  Future<Either<Failure, void>> deleteUploadData(String id);

  Future<Either<Failure, void>> deleteAllUploadData();

  Future<Either<Failure, String>> exportStructureFile();
}
