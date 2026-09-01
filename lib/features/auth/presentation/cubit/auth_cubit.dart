import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/i_auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IAuthRepository authRepository;

  AuthCubit({required this.authRepository}) : super(AuthInitial());

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final response = await authRepository.login(
        username: username,
        password: password,
      );
      emit(AuthSuccess(response));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceAll('AppException:', '').trim()));
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    emit(AuthInitial());
  }
}
