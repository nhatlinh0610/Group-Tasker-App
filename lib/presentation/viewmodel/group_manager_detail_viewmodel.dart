import '/index.dart';

class GroupManagerDetailViewModel {
  final GroupManagerCubit _groupManagerCubit;
  final String groupId;

  GroupManagerDetailViewModel({required GroupManagerCubit groupManagerCubit, required this.groupId})
    : _groupManagerCubit = groupManagerCubit;

  // State variables
  bool _isEditMode = false;
  bool _isDialogShowing = false;
  int _currentTabIndex = 0;

  // Getters
  bool get isEditMode => _isEditMode;
  bool get isDialogShowing => _isDialogShowing;
  int get currentTabIndex => _currentTabIndex;
  bool get hasManagePermission => _groupManagerCubit.manageRole;

  // Initialization
  void initialize() {
    _groupManagerCubit.readProjectManagerDetail(groupId: groupId);
  }

  // State management
  void toggleEditMode() {
    _isEditMode = !_isEditMode;
  }

  void setDialogShowing(bool showing) {
    _isDialogShowing = showing;
  }

  void setCurrentTabIndex(int index) {
    _currentTabIndex = index;
  }

  // BLoC listeners
  bool shouldListen(GroupManagerState previous, GroupManagerState current) {
    if (previous is GroupManagerDetailLoaded && current is GroupManagerLoading) {
      return false;
    }
    if (previous is GroupManagerLoading && current is GroupManagerLoading) {
      return false;
    }
    return true;
  }

  bool shouldRebuild(GroupManagerState previous, GroupManagerState current) {
    return current is GroupManagerDetailLoaded;
  }

  // Loading state handling
  void handleLoadingState(BuildContext context, GroupManagerState state) {
    if (state is! GroupManagerLoading && _isDialogShowing) {
      LoadingDialog.hide(context);
      _isDialogShowing = false;
    }

    if (state is GroupManagerLoading && !_isDialogShowing) {
      _isDialogShowing = true;
      LoadingDialog.show(
        context,
        message: state.message,
        indicatorType: LoadingIndicatorType.dots,
        animationType: LoadingAnimationType.pulse,
        color: Colors.purple,
      );
    }
  }

  // Phase management
  void showAddPhaseDialog(BuildContext context, GroupManager currentGroup) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddPhaseDialog(
          onPhaseAdded: (phase) => _addPhase(phase, currentGroup),
          nextOrderIndex: _getNextOrderIndex(currentGroup),
        );
      },
    );
  }

  void showEditPhaseDialog(BuildContext context, GroupManager currentGroup, String phaseId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return EditPhaseDialog(
          onPhaseUpdated: (phase) => _editPhase(phase, currentGroup),
          phase: currentGroup.phaseList.firstWhere((p) => p.id == phaseId),
        );
      },
    );
  }

  void _editPhase(Phase updatedPhase, GroupManager currentGroup) {
    final updatedPhaseList =
        currentGroup.phaseList.map((phase) {
          if (phase.id == updatedPhase.id) {
            return updatedPhase; // nếu id trùng thì thay thế bằng phase mới
          }
          return phase; // không trùng thì giữ nguyên
        }).toList();

    final updatedGroup = currentGroup.copyWith(phaseList: updatedPhaseList);
    _groupManagerCubit.updateProjectManager(updatedGroup);
  }

  void _addPhase(Phase phase, GroupManager currentGroup) {
    final updatedPhaseList = List<Phase>.from(currentGroup.phaseList)..add(phase);
    final updatedGroup = currentGroup.copyWith(phaseList: updatedPhaseList);
    _groupManagerCubit.updateProjectManager(updatedGroup);
  }

  int _getNextOrderIndex(GroupManager group) {
    return group.phaseList.length ?? 0;
  }

  // UI helpers
  bool shouldShowFloatingActionButton(GroupManager group) {
    return _currentTabIndex == 0 && group.phaseList.isNotEmpty && hasManagePermission;
  }

  void dispose() {
    // Cleanup resources if needed
  }
}
