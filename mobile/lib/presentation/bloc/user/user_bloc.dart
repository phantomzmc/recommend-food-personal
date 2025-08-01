import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/create_user.dart';
import '../../../domain/usecases/login_user.dart';
import '../../../domain/usecases/get_user.dart';
import '../../../domain/usecases/create_profile.dart';
import '../../../domain/usecases/get_profile.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final CreateUser createUser;
  final LoginUser loginUser;
  final GetUser getUser;
  final CreateProfile createProfile;
  final GetProfile getProfile;

  UserBloc({
    required this.createUser,
    required this.loginUser,
    required this.getUser,
    required this.createProfile,
    required this.getProfile,
  }) : super(UserInitial()) {
    on<CreateUserEvent>(_onCreateUser);
    on<LoginUserEvent>(_onLoginUser);
    on<GetUserEvent>(_onGetUser);
    on<CreateProfileEvent>(_onCreateProfile);
    on<GetProfileEvent>(_onGetProfile);
  }

  Future<void> _onCreateUser(
      CreateUserEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final user =
          await createUser(email: event.email, password: event.password);
      emit(UserCreated(user: user));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onLoginUser(
      LoginUserEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final result =
          await loginUser(email: event.email, password: event.password);
      emit(UserLoggedIn(user: result['user'], token: result['token']));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onGetUser(GetUserEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final user = await getUser(event.userId);
      emit(UserLoaded(user: user));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onCreateProfile(
      CreateProfileEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final profile = await createProfile(
        userId: event.userId,
        age: event.age,
        gender: event.gender,
        height: event.height,
        weight: event.weight,
        activityLevel: event.activityLevel,
        dietaryPreferences: event.dietaryPreferences,
        allergies: event.allergies,
        culturalPreferences: event.culturalPreferences,
        healthGoals: event.healthGoals,
      );
      emit(ProfileCreated(profile: profile));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onGetProfile(
      GetProfileEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final profile = await getProfile(event.userId);
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }
}
