import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserCreated extends UserState {
  final User user;

  const UserCreated({required this.user});

  @override
  List<Object> get props => [user];
}

class UserLoggedIn extends UserState {
  final User user;
  final String token;

  const UserLoggedIn({required this.user, required this.token});

  @override
  List<Object> get props => [user, token];
}

class UserLoaded extends UserState {
  final User user;

  const UserLoaded({required this.user});

  @override
  List<Object> get props => [user];
}

class ProfileCreated extends UserState {
  final UserProfile profile;

  const ProfileCreated({required this.profile});

  @override
  List<Object> get props => [profile];
}

class ProfileLoaded extends UserState {
  final UserProfile profile;

  const ProfileLoaded({required this.profile});

  @override
  List<Object> get props => [profile];
}

class UserError extends UserState {
  final String message;

  const UserError({required this.message});

  @override
  List<Object> get props => [message];
}
