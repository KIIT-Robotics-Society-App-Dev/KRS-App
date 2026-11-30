import '../../../../core/error/result.dart';
import '../entities/managed_member.dart';
import '../repositories/member_repository.dart';

class GetPendingMembersUseCase {
  const GetPendingMembersUseCase(this._repository);

  final MemberRepository _repository;

  Future<Result<List<ManagedMember>>> call() => _repository.getPendingMembers();
}

class GetAllMembersUseCase {
  const GetAllMembersUseCase(this._repository);

  final MemberRepository _repository;

  Future<Result<List<ManagedMember>>> call() => _repository.getAllMembers();
}

class UpdateMemberStatusesUseCase {
  const UpdateMemberStatusesUseCase(this._repository);

  final MemberRepository _repository;

  Future<Result<void>> call(List<Map<String, String>> updates) =>
      _repository.updateMemberStatuses(updates);
}

class UpdateMemberDesignationsUseCase {
  const UpdateMemberDesignationsUseCase(this._repository);

  final MemberRepository _repository;

  Future<Result<void>> call(List<Map<String, String>> updates) =>
      _repository.updateMemberDesignations(updates);
}

class DeletePendingMemberUseCase {
  const DeletePendingMemberUseCase(this._repository);

  final MemberRepository _repository;

  Future<Result<void>> call(String userId) =>
      _repository.deletePendingMember(userId);
}
