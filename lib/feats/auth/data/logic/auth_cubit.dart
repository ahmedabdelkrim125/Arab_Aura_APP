import 'package:flutter_bloc/flutter_bloc.dart';
import '../repo/auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthInitial());

  final AuthRepo _repo;

  Future<void> login({required String email, required String password}) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading(AuthAction.login));

    final result = await _repo.login(email: email, password: password);
    if (isClosed) return;

    emit(
      result.fold<AuthState>(
        (failure) => AuthFailure(AuthAction.login, failure),
        (user) => AuthSuccess(AuthAction.login, user),
      ),
    );
  }

  Future<void> googleLogin({
    required String email,
    required String name,
    String role = 'customer',
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading(AuthAction.login));

    final result = await _repo.googleLogin(
      email: email,
      name: name,
      role: role,
    );
    if (isClosed) return;

    emit(
      result.fold<AuthState>(
        (failure) => AuthFailure(AuthAction.login, failure),
        (user) => AuthSuccess(AuthAction.login, user),
      ),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    String? nationalId,
    String? brandName,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading(AuthAction.register));

    final result = await _repo.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
      nationalId: nationalId,
      brandName: brandName,
    );
    if (isClosed) return;

    emit(
      result.fold<AuthState>(
        (failure) => AuthFailure(AuthAction.register, failure),
        (user) => AuthSuccess(AuthAction.register, user),
      ),
    );
  }
}
