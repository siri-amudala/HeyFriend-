import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/memory.dart';

abstract class MemoryRepository {
  Future<Either<Failure, List<Memory>>> getUserMemories(String userId);
  Future<Either<Failure, Memory>> addMemory(Memory memory);
  Future<Either<Failure, void>> deleteMemory(String memoryId);
}
