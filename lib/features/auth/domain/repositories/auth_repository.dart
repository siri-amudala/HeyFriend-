import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserProfile>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserProfile>> signup({
    required String email,
    required String password,
    required String fullName,
  });

  Future<Either<Failure, Unit>> forgotPassword({
    required String email,
  });

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, Unit>> signInWithGoogle();

  Future<Either<Failure, UserProfile>> getCurrentProfile();

  Future<Either<Failure, UserProfile>> updateProfile(UserProfile profile);
}
