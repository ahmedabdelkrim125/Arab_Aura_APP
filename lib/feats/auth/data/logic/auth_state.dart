import '../../../../core/errors/failure.dart';
import '../models/user_model.dart';

enum AuthAction { login, register }

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading(this.action);

  final AuthAction action;
}

final class AuthSuccess extends AuthState {
  const AuthSuccess(this.action, this.user);

  final AuthAction action;
  final UserModel user;
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.action, this.failure);

  final AuthAction action;
  final Failure failure;
}
