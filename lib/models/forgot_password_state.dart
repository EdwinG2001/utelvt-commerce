class ForgotPasswordState {
  final String email;
  final String newPassword;
  final String confirmPassword;
  final bool isEmailVerified;
  final bool isLoading;
  final String? errorMessage;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;

  const ForgotPasswordState({
    this.email = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.isEmailVerified = false,
    this.isLoading = false,
    this.errorMessage,
    this.isPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
  });

  ForgotPasswordState copyWith({
    String? email,
    String? newPassword,
    String? confirmPassword,
    bool? isEmailVerified,
    bool? isLoading,
    String? errorMessage,
    bool? isPasswordVisible,
    bool? isConfirmPasswordVisible,
  }) {
    return ForgotPasswordState(
      email: email ?? this.email,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isConfirmPasswordVisible:
          isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
    );
  }
}
