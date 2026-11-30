import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/config/app_config.dart';
import 'package:krs_app/core/constants/api_endpoints.dart';
import 'package:krs_app/core/network/dio_client.dart';
import 'package:krs_app/core/network/session_manager.dart';
import 'package:krs_app/features/members/data/datasources/member_remote_datasource.dart';
import 'package:krs_app/features/members/data/repositories/member_repository_impl.dart';
import 'package:krs_app/features/members/domain/usecases/member_usecases.dart';
import 'package:krs_app/features/members/presentation/providers/member_management_provider.dart';

import '../../core/network/dio_client_interceptors_test.dart';

void main() {
  group('MemberManagement clean architecture stack', () {
    late InMemoryTokenStorage tokenStorage;
    late SessionManager sessionManager;

    setUp(() {
      tokenStorage = InMemoryTokenStorage()..accessToken = 'jwt';
      sessionManager = SessionManager();
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    MemberManagementProvider buildProvider(AdapterHandler handler) {
      final client = DioClient(
        config: AppConfig(baseUrl: 'https://example.test', googleClientId: ''),
        tokenStorage: tokenStorage,
        sessionManager: sessionManager,
        adapter: FakeHttpClientAdapter(handler),
      );
      final repo = MemberRepositoryImpl(MemberRemoteDataSourceImpl(client.dio));
      return MemberManagementProvider(
        getPendingMembersUseCase: GetPendingMembersUseCase(repo),
        getAllMembersUseCase: GetAllMembersUseCase(repo),
        updateStatusesUseCase: UpdateMemberStatusesUseCase(repo),
        updateDesignationsUseCase: UpdateMemberDesignationsUseCase(repo),
        deletePendingMemberUseCase: DeletePendingMemberUseCase(repo),
      );
    }

    test(
      'loads pending members, approves (207 Multi-Status), and deletes member',
      () async {
        dynamic sentUpdates;
        final provider = buildProvider((options, _, __) async {
          if (options.path == ApiEndpoints.pendingMembers) {
            return jsonResponse({
              'data': [
                {
                  '_id': 'm1',
                  'name': 'Ananya',
                  'email': 'ananya@kiit.ac.in',
                  'domain': 'App Development',
                  'image': '',
                  'designation': 'Member',
                  'status': 'pending',
                },
                {
                  '_id': 'm2',
                  'name': 'Rohan',
                  'email': 'rohan@kiit.ac.in',
                  'domain': 'Embedded',
                  'image': '',
                  'designation': 'Member',
                  'status': 'pending',
                },
              ],
            }, 200);
          }
          if (options.path == ApiEndpoints.updateMemberStatus) {
            sentUpdates = options.data;
            return jsonResponse({'message': 'Partial ok'}, 207);
          }
          if (options.path == ApiEndpoints.deleteMember('m2')) {
            return jsonResponse({'message': 'Deleted'}, 200);
          }
          return jsonResponse({}, 404);
        });

        await provider.loadPendingMembers();
        expect(provider.members.length, 2);

        provider.toggleMemberSelection('m1');
        expect(provider.hasChanges, isTrue);

        final approved = await provider.submitApprovals();
        expect(approved, isTrue);
        expect(sentUpdates, [
          {'user_id': 'm1', 'status': 'active'},
        ]);
        expect(provider.members.map((m) => m.id), ['m2']);

        final deleted = await provider.deletePendingMember('m2');
        expect(deleted, isTrue);
        expect(provider.members, isEmpty);
      },
    );

    test(
      'updates member designations & statuses and filters search/chips',
      () async {
        final provider = buildProvider((options, _, __) async {
          if (options.path == ApiEndpoints.allMembers) {
            return jsonResponse({
              'data': [
                {
                  '_id': 'm1',
                  'name': 'Neha',
                  'email': 'neha@kiit.ac.in',
                  'domain': 'Web Development',
                  'image': '',
                  'designation': 'Member',
                  'status': 'active',
                },
              ],
            }, 200);
          }
          if (options.path == ApiEndpoints.updateMemberDesignation ||
              options.path == ApiEndpoints.updateMemberStatus) {
            return jsonResponse({'ok': true}, 200);
          }
          return jsonResponse({}, 404);
        });

        await provider.loadAllMembers();
        provider.updateSearchQuery('neha');
        expect(provider.filteredMembers.length, 1);

        provider.updateMemberField('m1', 'Lead');
        expect(await provider.submitDesignationUpdates(), isTrue);
        expect(provider.members.first.designation, 'Lead');

        provider.updateMemberField('m1', 'inactive');
        expect(await provider.submitStatusUpdates(), isTrue);
        expect(provider.members.first.status, 'inactive');
      },
    );

    test('surfaces user-safe error on server failure', () async {
      final provider = buildProvider(
        (_, __, ___) async => jsonResponse({'message': 'Server down'}, 500),
      );

      await provider.loadAllMembers();
      expect(provider.error, 'Server down');
      expect(provider.isLoading, isFalse);
    });
  });
}
