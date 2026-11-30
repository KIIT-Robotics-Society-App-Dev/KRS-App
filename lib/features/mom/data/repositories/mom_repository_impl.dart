import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/mom.dart';
import '../../domain/repositories/mom_repository.dart';
import '../datasources/mom_remote_datasource.dart';

class MoMRepositoryImpl implements MoMRepository {
  const MoMRepositoryImpl(this._remoteDataSource);

  final MoMRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<MoM>>> fetchMoMs() async {
    try {
      final list = await _remoteDataSource.fetchMoMs();
      return Success(list);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<String>> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    try {
      final message = await _remoteDataSource.uploadMoM(
        title: title,
        docLink: docLink,
        domains: domains,
        meetType: meetType,
      );
      return Success(message);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<String>> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    try {
      final message = await _remoteDataSource.editMoM(
        id: id,
        title: title,
        docLink: docLink,
        domains: domains,
        meetType: meetType,
      );
      return Success(message);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<String>> deleteMoM(String id) async {
    try {
      final message = await _remoteDataSource.deleteMoM(id);
      return Success(message);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }
}
