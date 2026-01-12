import 'package:lost_n_found/features/batch/data/models/batch_api_model.dart';
import 'package:lost_n_found/features/batch/data/models/batch_hive_model.dart';

abstract interface class IBatchLocalDatasource {
  Future<List<BatchHiveModel>> getAllBatches();
  Future<BatchHiveModel> getBatchById(String batchId);
  Future<bool> createBatch(BatchHiveModel model);
  Future<bool> updateBatch(BatchHiveModel model);
  Future<bool> deleteBatch(String batchId);
}

abstract interface class IBatchRemoteDatasource {
  Future<List<BatchApiModel>> getAllBatches();
  Future<BatchApiModel> getBatchById(String batchId);
  Future<bool> createBatch(BatchApiModel model);
  Future<bool> updateBatch(BatchApiModel model);
  Future<bool> deleteBatch(String batchId);
}
