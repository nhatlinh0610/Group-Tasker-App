import '../../index.dart';

class MembersList extends StatefulWidget {
  final GroupManager projectManager;

  const MembersList({super.key, required this.projectManager});

  @override
  State<MembersList> createState() => _MembersListState();
}

class _MembersListState extends State<MembersList> {
  late final String uid;
  late List<Members> groupMembers;
  late List<String> listMemberIds;

  @override
  void initState() {
    super.initState();
    groupMembers = widget.projectManager.memberList;
    listMemberIds = widget.projectManager.memberIds;
    uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  void updateMemberList(GroupManager newMemberList) async {
    context.read<GroupManagerCubit>().updateProjectManager(newMemberList);
  }

  void deleteMember(Members member) async {
    final memberName = member.displayName ?? member.id;
    final newMemberList = groupMembers.where((s) => s.id != member.id).toList();
    final newMemberIds = listMemberIds.where((id) => id != member.id).toList();

    // Cập nhật copyWith với dữ liệu mới
    final updated = widget.projectManager.copyWith(memberIds: newMemberIds);

    try {
      setState(() {
        groupMembers = newMemberList;
        listMemberIds = newMemberIds;
      });

      // Cập nhật cubit
      updateMemberList(updated);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xóa $memberName khỏi dự án'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi xóa $memberName: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.orange, duration: Duration(seconds: 2)));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isCurrentUserProjectOwner = widget.projectManager.groupOwnerId == uid;
    final memberListActual = groupMembers.where((member) => listMemberIds.contains(member.id)).toList();

    if (memberListActual.isEmpty) {
      return Center(
        child: Text('Chưa có nhân viên nào trong dự án này', style: TextStyle(fontSize: 16, color: Colors.grey)),
      );
    }

    return ListView.builder(
      itemCount: memberListActual.length,
      itemBuilder: (context, index) {
        final member = memberListActual[index];
        return MemberCard(
          members: member,
          isCurrentUserProjectOwner: isCurrentUserProjectOwner,
          deleteMember: deleteMember,
          onShowMessage: showMessage,
          groupOwnerId: widget.projectManager.groupOwnerId,
        );
      },
    );
  }
}
