import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/security_repository.dart';

final securityProvider = AsyncNotifierProvider<SecurityNotifier, SecurityState>(
  () {
    return SecurityNotifier();
  },
);

class SecurityState {
  final bool isConfigured;
  final bool isUnlocked;
  final int failedAttempts;
  final String? message;

  const SecurityState({
    required this.isConfigured,
    required this.isUnlocked,
    this.failedAttempts = 0,
    this.message,
  });

  SecurityState copyWith({
    bool? isConfigured,
    bool? isUnlocked,
    int? failedAttempts,
    String? message,
    bool clearMessage = false,
  }) {
    return SecurityState(
      isConfigured: isConfigured ?? this.isConfigured,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      message: clearMessage ? null : message ?? this.message,
    );
  }
}

class SecurityNotifier extends AsyncNotifier<SecurityState> {
  @override
  Future<SecurityState> build() async {
    final repository = ref.read(securityRepositoryProvider);
    final isConfigured = await repository.hasPin();

    return SecurityState(isConfigured: isConfigured, isUnlocked: false);
  }

  Future<void> createPin(String pin) async {
    final repository = ref.read(securityRepositoryProvider);
    await repository.savePin(pin);

    state = const AsyncData(
      SecurityState(isConfigured: true, isUnlocked: true),
    );
  }

  Future<bool> unlock(String pin) async {
    final repository = ref.read(securityRepositoryProvider);
    final isValid = await repository.verifyPin(pin);
    final currentState = state.value;

    if (isValid) {
      state = AsyncData(
        (currentState ??
                const SecurityState(isConfigured: true, isUnlocked: false))
            .copyWith(
              isConfigured: true,
              isUnlocked: true,
              failedAttempts: 0,
              clearMessage: true,
            ),
      );
      return true;
    }

    state = AsyncData(
      (currentState ??
              const SecurityState(isConfigured: true, isUnlocked: false))
          .copyWith(
            isUnlocked: false,
            failedAttempts: (currentState?.failedAttempts ?? 0) + 1,
            message: 'PIN is incorrect.',
          ),
    );
    return false;
  }

  void lock() {
    final currentState = state.value;
    if (currentState == null || !currentState.isConfigured) return;

    state = AsyncData(
      currentState.copyWith(isUnlocked: false, clearMessage: true),
    );
  }
}
