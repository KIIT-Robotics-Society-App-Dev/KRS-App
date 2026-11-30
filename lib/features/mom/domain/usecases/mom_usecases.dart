import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/mom.dart';
import '../repositories/mom_repository.dart';

class FetchMoMsUseCase {
  const FetchMoMsUseCase(this._repository);

  final MoMRepository _repository;

  Future<Result<List<MoM>>> call() => _repository.fetchMoMs();
}

class UploadMoMUseCase {
  const UploadMoMUseCase(this._repository);

  final MoMRepository _repository;

  Future<Result<String>> call({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    if (title.trim().isEmpty || docLink.trim().isEmpty) {
      return const ErrorResult(
        ValidationFailure('Title and document link are required.'),
      );
    }
    if (domains.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Please select at least one domain.'),
      );
    }
    return _repository.uploadMoM(
      title: title.trim(),
      docLink: docLink.trim(),
      domains: domains,
      meetType: meetType,
    );
  }
}

class EditMoMUseCase {
  const EditMoMUseCase(this._repository);

  final MoMRepository _repository;

  Future<Result<String>> call({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    if (title.trim().isEmpty || docLink.trim().isEmpty) {
      return const ErrorResult(
        ValidationFailure('Title and document link are required.'),
      );
    }
    if (domains.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Please select at least one domain.'),
      );
    }
    return _repository.editMoM(
      id: id,
      title: title.trim(),
      docLink: docLink.trim(),
      domains: domains,
      meetType: meetType,
    );
  }
}

class DeleteMoMUseCase {
  const DeleteMoMUseCase(this._repository);

  final MoMRepository _repository;

  Future<Result<String>> call(String id) => _repository.deleteMoM(id);
}
