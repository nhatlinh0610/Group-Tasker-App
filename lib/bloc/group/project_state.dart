import '../../../index.dart';

// Lớp trừu tượng cho State
abstract class ProjectManagerState extends Equatable {
  const ProjectManagerState();

  @override
  List<Object?> get props => [];
}

// Trạng thái ban đầu
class ProjectManagerInitial extends ProjectManagerState {}

// Trạng thái đang tải
class ProjectManagerLoading extends ProjectManagerState {
  final String message;

  const ProjectManagerLoading({this.message = 'Đang tải...'});

  ProjectManagerLoading copyWith({String? message}) {
    return ProjectManagerLoading(message: message ?? this.message);
  }

  @override
  List<Object?> get props => [message];
}

// Trạng thái danh sách nhóm được tải thành công
class ProjectManagerLoaded extends ProjectManagerState {
  final List<ProjectManager> projectManager;

  const ProjectManagerLoaded({required this.projectManager});

  ProjectManagerLoaded copyWith({List<ProjectManager>? projectManager}) {
    return ProjectManagerLoaded(
      projectManager: projectManager ?? this.projectManager,
    );
  }

  @override
  List<Object?> get props => [projectManager];
}

// Trạng thái chi tiết nhóm được tải thành công
class ProjectManagerDetailLoaded extends ProjectManagerState {
  final ProjectManager projectManager;

  const ProjectManagerDetailLoaded({required this.projectManager});

  ProjectManagerDetailLoaded copyWith({ProjectManager? projectManager}) {
    return ProjectManagerDetailLoaded(
      projectManager: projectManager ?? this.projectManager,
    );
  }

  @override
  List<Object?> get props => [projectManager];
}

// Trạng thái nhóm được xóa thành công
class ProjectManagerDeleted extends ProjectManagerState {
  final String projectManagerId;
  const ProjectManagerDeleted({required this.projectManagerId});
  @override
  List<Object?> get props => [projectManagerId];
}

class ProjectManagerError extends ProjectManagerState {
  final String message;

  const ProjectManagerError({required this.message});

  @override
  List<Object?> get props => [message];
}
