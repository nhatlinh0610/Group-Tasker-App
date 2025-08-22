import '../../../index.dart';

abstract class GroupManagerState extends Equatable {
  const GroupManagerState();

  @override
  List<Object?> get props => [];
}

class GroupManagerInitial extends GroupManagerState {}

class GroupManagerLoading extends GroupManagerState {
  final String message;

  const GroupManagerLoading({this.message = 'Đang tải...'});

  GroupManagerLoading copyWith({String? message}) {
    return GroupManagerLoading(message: message ?? this.message);
  }

  @override
  List<Object?> get props => [message];
}

class GroupManagerLoaded extends GroupManagerState {
  final List<GroupManager> groupManager;

  const GroupManagerLoaded({required this.groupManager});

  GroupManagerLoaded copyWith({List<GroupManager>? projectManager}) {
    return GroupManagerLoaded(groupManager: groupManager);
  }

  @override
  List<Object?> get props => [groupManager];
}

class GroupManagerDetailLoaded extends GroupManagerState {
  final GroupManager groupManager;
  final bool manageRole;
  final User currentUser;

  const GroupManagerDetailLoaded({
    required this.groupManager,
    required this.manageRole,
    required this.currentUser,
  });

  @override
  List<Object?> get props => [groupManager, manageRole, currentUser];
}

class GroupManagerDeleted extends GroupManagerState {
  final String projectManagerId;
  const GroupManagerDeleted({required this.projectManagerId});
  @override
  List<Object?> get props => [projectManagerId];
}

class GroupManagerError extends GroupManagerState {
  final String message;
  final GroupManagerState? previousState;

  const GroupManagerError({required this.message, this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}

class GroupManagerActionSuccess extends GroupManagerState {
  final String message;
  final GroupManagerActionType actionType;
  final GroupManagerState previousState;

  const GroupManagerActionSuccess({
    required this.message,
    required this.actionType,
    required this.previousState,
  });

  @override
  List<Object?> get props => [message, actionType, previousState];
}

enum GroupManagerActionType { created, updated, deleted }
