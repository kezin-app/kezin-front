import 'package:client_attendance/src/common/domain/services/id_generator.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

@Singleton(as: IdGenerator)
class UuidIdGenerator implements IdGenerator {
  const UuidIdGenerator();

  static const Uuid _uuid = Uuid();

  @override
  Either<Failure, String> newId() {
    try {
      return Right(_uuid.v4());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.newId'));
    }
  }
}
