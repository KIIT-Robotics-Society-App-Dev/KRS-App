import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/managed_member.dart';
import '../../domain/repositories/member_repository.dart';
import '../datasources/member_remote_datasource.dart';

class MemberRepositoryImpl implements MemberRepository {
  const MemberRepositoryImpl(this._remoteDataSource);

  final MemberRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<ManagedMember>>> getPendingMembers() async {
    try {
      final members = await _remoteDataSource.getPendingMembers();
      return Success(members);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<ManagedMember>>> getAllMembers() async {
    try {
      final members = await _remoteDataSource.getAllMembers();
      return Success(members);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateMemberStatuses(
    List<Map<String, String>> updates,
  ) async {
    try {
      await _remoteDataSource.updateMemberStatuses(updates);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateMemberDesignations(
    List<Map<String, String>> updates,
  ) async {
    try {
      await _remoteDataSource.updateMemberDesignations(updates);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deletePendingMember(String userId) async {
    try {
      await _remoteDataSource.deletePendingMember(userId);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }
}
