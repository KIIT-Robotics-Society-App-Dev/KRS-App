import '../../../../core/error/result.dart';
import '../entities/mom.dart';

abstract interface class MoMRepository {
  Future<Result<List<MoM>>> fetchMoMs();

  Future<Result<String>> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  });

  Future<Result<String>> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  });

  Future<Result<String>> deleteMoM(String id);
}
