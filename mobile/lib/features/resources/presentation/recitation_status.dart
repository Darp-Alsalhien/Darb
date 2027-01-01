import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../domain/entities/catalog_item.dart';

/// Pseudo status of a self-logged recitation nobody has graded yet; null for
/// every other record.
String? waitingRecitationStatus(BuildContext context, CatalogItem item) {
  if (item.fields['selfReported'] != 'true' ||
      item.fields['verified'] == 'true') {
    return null;
  }
  final role = context.read<AuthSessionCubit?>()?.state.mapOrNull(
    authenticated: (s) => s.session.role,
  );
  return role != null && roleCanMutateStaff(role)
      ? 'AWAITING_GRADE'
      : 'AWAITING_TEACHER';
}
