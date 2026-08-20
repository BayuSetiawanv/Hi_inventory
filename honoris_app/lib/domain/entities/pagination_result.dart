import 'package:equatable/equatable.dart';

class PaginationResult<T> extends Equatable {
  final List<T> data;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const PaginationResult({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  PaginationResult<T> copyWith({
    List<T>? data,
    int? total,
    int? page,
    int? pageSize,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
  }) {
    return PaginationResult<T>(
      data: data ?? this.data,
      total: total ?? this.total,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      totalPages: totalPages ?? this.totalPages,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
    );
  }

  @override
  List<Object?> get props => [
        data,
        total,
        page,
        pageSize,
        totalPages,
        hasNextPage,
        hasPreviousPage,
      ];
}
