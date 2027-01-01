import 'dart:async';

import 'package:darb_mobile/core/error/failure.dart';
import 'package:darb_mobile/features/workspace/domain/entities/workspace_profile.dart';
import 'package:darb_mobile/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:darb_mobile/features/workspace/presentation/workspace_cubit.dart';
import 'package:darb_mobile/features/workspace/presentation/workspace_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every getProfile() call hangs until the test completes that call.
class _HangingWorkspaceRepository implements WorkspaceRepository {
  final pending = <Completer<WorkspaceProfile?>>[];

  @override
  Future<WorkspaceProfile?> getProfile() {
    final completer = Completer<WorkspaceProfile?>();
    pending.add(completer);
    return completer.future;
  }
}

const _accountA = WorkspaceProfile(
  profileId: 'profile-a',
  studentId: 'student-a',
  mosqueId: 'mosque-a',
);

const _accountB = WorkspaceProfile(
  profileId: 'profile-b',
  studentId: 'student-b',
  mosqueId: 'mosque-b',
);

void main() {
  late _HangingWorkspaceRepository repository;
  late WorkspaceCubit cubit;

  setUp(() {
    repository = _HangingWorkspaceRepository();
    cubit = WorkspaceCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  test(
    'late answer for account A does not replace account B after sign-in',
    () async {
      final staleLoad = cubit.load(); // account A, sign-out happens next
      cubit.reset();
      final freshLoad = cubit.load(); // account B signs in

      repository.pending[1].complete(_accountB);
      await freshLoad;
      expect(cubit.state, const WorkspaceState.ready(_accountB));

      repository.pending[0].complete(_accountA);
      await staleLoad;
      expect(cubit.state, const WorkspaceState.ready(_accountB));
    },
  );

  test(
    'late answer for account A after reset without sign-in leaves the reset state',
    () async {
      final staleLoad = cubit.load();
      cubit.reset();

      repository.pending[0].complete(_accountA);
      await staleLoad;
      expect(cubit.state, const WorkspaceState.loading());
    },
  );

  test(
    'late failure for account A does not show an error to account B',
    () async {
      final staleLoad = cubit.load();
      cubit.reset();
      final freshLoad = cubit.load();

      repository.pending[1].complete(_accountB);
      await freshLoad;

      repository.pending[0].completeError(const NetworkFailure('stale A'));
      await staleLoad;
      expect(cubit.state, const WorkspaceState.ready(_accountB));
    },
  );

  test('late answer after close does not throw', () async {
    final staleLoad = cubit.load();
    await cubit.close();

    repository.pending[0].complete(_accountA);
    await expectLater(staleLoad, completes);
  });
}
