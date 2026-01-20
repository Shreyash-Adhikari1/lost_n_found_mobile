import 'dart:io';

import 'package:lost_n_found/core/api/api_client.dart';
import 'package:lost_n_found/features/item/data/datasources/item_datasource.dart';

class ItemRemoteDatasource implements IItemRemoteDatasource {
  final ApiClient _apiClient;

  ItemRemoteDatasource({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<String> uploadImage(File image) async {
    // TODO: implement uploadImage
    throw UnimplementedError();
  }

  @override
  Future<String> uploadVideo(File video) async {
    // TODO: implement uploadVideo
    throw UnimplementedError();
  }
}
