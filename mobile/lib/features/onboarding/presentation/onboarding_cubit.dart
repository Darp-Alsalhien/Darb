import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../domain/repositories/onboarding_repository.dart';

final class OnboardingState {
  const OnboardingState({
    this.busy = false,
    this.success = false,
    this.errorMessage,
    this.searchResults = const [],
    this.previewName,
    this.inviteCodes,
  });

  final bool busy;
  final bool success;
  final String? errorMessage;
  final List<Map<String, dynamic>> searchResults;
  final String? previewName;
  final Map<String, dynamic>? inviteCodes;

  OnboardingState copyWith({
    bool? busy,
    bool? success,
    String? errorMessage,
    List<Map<String, dynamic>>? searchResults,
    String? previewName,
    Map<String, dynamic>? inviteCodes,
  }) {
    return OnboardingState(
      busy: busy ?? this.busy,
      success: success ?? this.success,
      errorMessage: errorMessage,
      searchResults: searchResults ?? this.searchResults,
      previewName: previewName ?? this.previewName,
      inviteCodes: inviteCodes ?? this.inviteCodes,
    );
  }
}

final class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  Future<void> onboardMosque({
    required String name,
    required String city,
    required String addressState,
    String? phone,
    String? email,
    String? addressCountry,
    String? timezone,
  }) async {
    emit(state.copyWith(busy: true, success: false, errorMessage: null));
    try {
      final result = await _repository.onboardMosque({
        'name': name.trim(),
        'city': city.trim(),
        'addressState': addressState.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (addressCountry != null && addressCountry.trim().isNotEmpty)
          'addressCountry': addressCountry.trim().toUpperCase(),
        if (timezone != null && timezone.trim().isNotEmpty)
          'timezone': timezone.trim(),
      });
      emit(
        state.copyWith(
          busy: false,
          success: true,
          inviteCodes: result,
          errorMessage: null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, success: false, errorMessage: e.message));
    }
  }

  Future<void> previewAdminJoin(String code) async {
    emit(state.copyWith(busy: true, errorMessage: null));
    try {
      final preview = await _repository.previewAdminJoin(code.trim());
      emit(
        state.copyWith(
          busy: false,
          previewName: preview['mosqueName']?.toString(),
          errorMessage: null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, errorMessage: e.message));
    }
  }

  Future<void> joinAsAdmin(String code) async {
    emit(state.copyWith(busy: true, success: false, errorMessage: null));
    try {
      await _repository.joinMosqueAsAdmin(code.trim());
      emit(state.copyWith(busy: false, success: true, errorMessage: null));
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, success: false, errorMessage: e.message));
    }
  }

  Future<void> search(
    String query, {
    String? country,
    String? city,
  }) async {
    emit(state.copyWith(busy: true, errorMessage: null));
    try {
      final results = await _repository.searchMosques(
        q: query.trim(),
        country: country?.trim(),
        city: city?.trim(),
      );
      emit(
        state.copyWith(
          busy: false,
          searchResults: results,
          errorMessage: null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, errorMessage: e.message));
    }
  }

  Future<void> requestJoin(String mosqueId) async {
    emit(state.copyWith(busy: true, success: false, errorMessage: null));
    try {
      await _repository.requestJoin(mosqueId);
      emit(state.copyWith(busy: false, success: true, errorMessage: null));
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, success: false, errorMessage: e.message));
    }
  }

  Future<void> cancelRequest() async {
    emit(state.copyWith(busy: true, errorMessage: null));
    try {
      await _repository.cancelJoinRequest();
      emit(state.copyWith(busy: false, success: true, errorMessage: null));
    } on Failure catch (e) {
      emit(state.copyWith(busy: false, errorMessage: e.message));
    }
  }
}
