import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class SignupUseCase {
  final AuthRepository repository;

  SignupUseCase(this.repository);

  Future<Either<Failure, UserProfile>> call({
    required String email,
    required String password,
    required String fullName,
  }) {
    return repository.signup(email: email, password: password, fullName: fullName);
  }
}
