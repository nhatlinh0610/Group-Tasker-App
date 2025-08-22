import '/index.dart';

class MembersTab extends StatefulWidget {
  final String groupOwnerId;
  final List<Members> memberList;
  final List<Members> addMemberList;
  const MembersTab({super.key, required this.memberList, required this.addMemberList, required this.groupOwnerId});

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredMember =
        _searchQuery.isEmpty
            ? widget.memberList
            : widget.memberList.where((member) {
              final query = _searchQuery.toLowerCase();
              return member.id.toLowerCase().contains(query) ||
                  member.id.toLowerCase().contains(query) ||
                  member.role.displayName.toLowerCase().contains(query);
            }).toList();

    return Column(
      key: const ValueKey('employee_tab'),
      children: [_buildSearchBar(), _buildSelectAllOption(filteredMember), _buildMemberList(filteredMember)],
    );
  }

  Widget _buildSearchBar() {
    return SearchField(
      hintText: "Tìm kiếm thành viên...",
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
    );
  }

  Widget _buildMemberList(List<Members> memberList) {
    if (memberList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 48),
            SizedBox(height: 16),
            Text("Không tìm thấy thành viên nào", style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: memberList.length,
      itemBuilder: (context, index) {
        final member = memberList[index];
        return MemberCard(
          groupOwnerId: widget.groupOwnerId,
          key: ValueKey('member_card_${member.id}'),
          members: member,
          onTap: () {
            setState(() {
              if (widget.addMemberList.contains(member)) {
                widget.addMemberList.remove(member);
              } else {
                widget.addMemberList.add(member);
              }
            });
          },
          addStaffList: widget.addMemberList,
        );
      },
    );
  }

  Widget _buildSelectAllOption(List<Members> filteredMember) {
    bool isAllSelected =
        filteredMember.isNotEmpty && filteredMember.every((member) => widget.addMemberList.contains(member));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Checkbox(
            value: isAllSelected,
            activeColor: const Color(0xFF6C63FF),
            onChanged: (bool? value) {
              setState(() {
                if (value == true) {
                  for (var member in filteredMember) {
                    if (!widget.addMemberList.contains(member)) {
                      widget.addMemberList.add(member);
                    }
                  }
                } else {
                  widget.addMemberList.removeWhere((member) => filteredMember.contains(member));
                }
              });
            },
          ),
          const SizedBox(width: 8),
          Text("Chọn tất cả", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text("đã chọn : ${widget.addMemberList.length} ", style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
