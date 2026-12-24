import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/auth_session.dart';

part 'auth_session_state.freezed.dart';

@freezed
abstract class AuthSessionState with _$AuthSessionState {
  const factory AuthSessionState.unknown() = AuthSessionUnknown;
  const factory AuthSessionState.authenticated(AuthSession session) =
      AuthSessionAuthenticated;
  const factory AuthSessionState.unauthenticated() = AuthSessionUnauthenticated;
}
