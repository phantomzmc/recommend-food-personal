import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/create_user.dart';
import '../../../domain/usecases/login_user.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/create_profile.dart';
import '../../../domain/repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final CreateUser createUser;
  final LoginUser loginUser;
  final GetProfile getProfile;
  final CreateProfile createProfile;
  final UserRepository userRepository;

  UserBloc({
    required this.createUser,
    required this.loginUser,
    required this.getProfile,
    required this.createProfile,
    required this.userRepository,
  }) : super(UserInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoadUserProfile>(_onLoadUserProfile);
    on<CreateUserProfile>(_onCreateUserProfile);
    on<UpdateUserProfile>(_onUpdateUserProfile);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final result = await loginUser(
        email: event.email,
        password: event.password,
      );
      emit(UserAuthenticated(
        user: result.user,
        token: result.token,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final result = await createUser(
        email: event.email,
        password: event.password,
      );
      emit(UserAuthenticated(
        user: result.user,
        token: result.token,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<UserState> emit,
  ) async {
    try {
      await userRepository.logout();
      emit(UserUnauthenticated());
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<UserState> emit,
  ) async {
    try {
      final isLoggedIn = await userRepository.isLoggedIn();
      if (isLoggedIn) {
        final userId = await userRepository.getCurrentUserId();
        if (userId != null) {
          final user = await userRepository.getUser(userId);
          emit(UserAuthenticated(
            user: user,
            token: '', // Token is stored securely, we don't need to expose it
          ));
        } else {
          emit(UserUnauthenticated());
        }
      } else {
        emit(UserUnauthenticated());
      }
    } catch (e) {
      emit(UserUnauthenticated());
    }
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final profile = await getProfile(event.userId);
      emit(UserProfileLoaded(profile));
    } catch (e) {
      emit(UserProfileError(e.toString()));
    }
  }

  Future<void> _onCreateUserProfile(
    CreateUserProfile event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final profile = await createProfile(
        userId: event.profile.userId,
        age: event.profile.age,
        gender: event.profile.gender,
        height: event.profile.height,
        weight: event.profile.weight,
        activityLevel: event.profile.activityLevel,
        dietaryPreferences: event.profile.dietaryPreferences,
        allergies: event.profile.allergies,
        culturalPreferences: event.profile.culturalPreferences,
        healthGoals: event.profile.healthGoals,
      );
      emit(UserProfileLoaded(profile));
    } catch (e) {
      emit(UserProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfile event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final profile = await userRepository.updateProfile(event.profile);
      emit(UserProfileLoaded(profile));
    } catch (e) {
      emit(UserProfileError(e.toString()));
    }
  }
}
