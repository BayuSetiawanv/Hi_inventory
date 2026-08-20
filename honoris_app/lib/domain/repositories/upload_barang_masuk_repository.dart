import 'package:dartz/dartz.dart';
import '../entities/upload_barang_masuk.dart';
import '../entities/pagination_result.dart';
import '../../core/error/failures.dart';

abstract class UploadBarangMasukRepository {
  Future<Either<Failure, PaginationResult<UploadBarangMasuk>>> getUploadData({
    required int page,
    required int pageSize,
    String? search,
  });

  Future<Either<Failure, UploadBarangMasuk>> createUploadData(
    UploadBarangMasuk data,
  );

  Future<Either<Failure, List<UploadBarangMasuk>>> importFromFile(
    String filePath,
  );

  Future<Either<Failure, void>> deleteUploadData(String id);

  Future<Either<Failure, void>> deleteAllUploadData();

  Future<Either<Failure, String>> exportStructureFile();
}
