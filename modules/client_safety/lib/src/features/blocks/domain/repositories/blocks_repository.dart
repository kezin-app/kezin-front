import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// `blocks_list_blocks`, `blocks_create_block`, `blocks_delete_block`.
abstract interface class BlocksRepository {
  /// The people the user blocked, newest first.
  FutureEither<List<BlockedUser>> list();

  /// Blocks [userId]; blocking a blocked user returns the existing block.
  FutureEither<BlockedUser> create(String userId);

  FutureEither<Unit> delete(String userId);
}
