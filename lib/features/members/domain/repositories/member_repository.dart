import '../../../../core/error/result.dart';
import '../entities/managed_member.dart';

abstract interface class MemberRepository {
  Future<Result<List<ManagedMember>>> getPendingMembers();
  Future<Result<List<ManagedMember>>> getAllMembers();
  Future<Result<void>> updateMemberStatuses(List<Map<String, String>> updates);
  Future<Result<void>> updateMemberDesignations(
    List<Map<String, String>> updates,
  );
  Future<Result<void>> deletePendingMember(String userId);
}
