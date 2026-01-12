import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/core/services/connectivity/network_info.dart';
import 'package:lost_n_found/features/batch/data/datasources/batch_datasource.dart';
import 'package:lost_n_found/features/batch/data/datasources/local/batch_local_datasource.dart';
import 'package:lost_n_found/features/batch/data/datasources/remote/batch_remote_datasource.dart';
import 'package:lost_n_found/features/batch/data/models/batch_api_model.dart';
import 'package:lost_n_found/features/batch/data/models/batch_hive_model.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/repositories/batch_repository.dart';

// Internet on
final batchRepositoryProvider = Provider<IBatchRepository>((ref) {
  final batchLocalDatasource = ref.read(batchLocalDatasourceProvider);
  final batchRemoteDatasource = ref.read(batchRemoteDatasourceProvider);
  final networkInfo = ref.read(networkInfoProvider);

  return BatchRepository(
    batchLocalDatasource: batchLocalDatasource,
    batchRemoteDatasource: batchRemoteDatasource,
    networkInfo: networkInfo,
  );
});

class BatchRepository implements IBatchRepository {
  final IBatchLocalDatasource _batchLocalDatasource;
  final IBatchRemoteDatasource _batchRemoteDatasource;
  final NetworkInfo _networkInfo;

  BatchRepository({
    required IBatchLocalDatasource batchLocalDatasource,
    required IBatchRemoteDatasource batchRemoteDatasource,
    required NetworkInfo networkInfo,
  }) : _batchLocalDatasource = batchLocalDatasource,
       _batchRemoteDatasource = batchRemoteDatasource,
       _networkInfo = networkInfo;

  @override
  Future<Either<Failure, bool>> createBatch(BatchEntity entity) async {
    try {
      // entity lai model ma convert gara
      final model = BatchHiveModel.fromEntity(entity);
      final result = await _batchLocalDatasource.createBatch(model);
      if (result) {
        return Right(true);
      }
      return Left(LocalDatabaseFailure(message: "Failure to Create Batch"));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteBatch(String batchId) async {
    try {
      final result = await _batchLocalDatasource.deleteBatch(batchId);
      if (result) {
        return Right(true);
      }
      return Left(LocalDatabaseFailure(message: "Failure to Delete Batch"));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BatchEntity>>> getAllBatches() async {
    if (await _networkInfo.isConnected) {
      try {
        final apiModels = await _batchRemoteDatasource.getAllBatches();
        final result = BatchApiModel.toEntityList(apiModels);

        return Right(result);
      } on DioException catch (e) {
        return Left(
          ApiFailure(
            statusCode: e.response?.statusCode,
            message: e.response?.data['message'] ?? "Failed to fetch batches",
          ),
        );
      }
    } else {
      try {
        final models = await _batchLocalDatasource.getAllBatches();
        final entities = BatchHiveModel.toEntityList(models);
        return Right(entities);
      } catch (e) {
        return Left(LocalDatabaseFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, BatchEntity>> getBatchById(String batchId) async {
    try {
      final model = await _batchLocalDatasource.getBatchById(batchId);
      final result = model.toEntity();
      return Right(result);
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateBatch(BatchEntity entity) async {
    try {
      final model = BatchHiveModel.fromEntity(entity);
      final result = await _batchLocalDatasource.updateBatch(model);
      if (result) {
        return Right(result);
      }
      return Left(LocalDatabaseFailure(message: "Failed to Update Batch"));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
}
