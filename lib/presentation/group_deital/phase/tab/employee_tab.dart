import '/index.dart';

class EmployeeTab extends StatefulWidget {
  final List<Staff> staffList;
  final List<Staff> addStaffList;
  final Map<String, dynamic> formData;
  const EmployeeTab({
    super.key,
    required this.staffList,
    required this.formData,
    required this.addStaffList,
  });

  @override
  State<EmployeeTab> createState() => _EmployeeTabState();
}

class _EmployeeTabState extends State<EmployeeTab> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // Tối ưu việc lọc: chỉ lọc khi cần thiết
    final filteredStaff =
        _searchQuery.isEmpty
            ? widget.staffList
            : widget.staffList.where((staff) {
              final query = _searchQuery.toLowerCase();
              return staff.name.toLowerCase().contains(query) ||
                  staff.email.toLowerCase().contains(query) ||
                  staff.role.displayName.toLowerCase().contains(query);
            }).toList();

    return Container(
      color: const Color(0xFFF8F9FD),
      child: Column(
        key: const ValueKey('employee_tab'),
        children: [
          _buildSearchBar(),
          _buildSelectAllOption(filteredStaff),
          _buildStaffList(filteredStaff),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SearchField(
              hintText: "Tìm kiếm thành viên...",
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffList(List<Staff> staffList) {
    if (staffList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 48, color: Color(0xFFBBBBBB)),
            SizedBox(height: 16),
            Text(
              "Không tìm thấy thành viên nào",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      shrinkWrap: true, // Quan trọng
      physics:
          const NeverScrollableScrollPhysics(), // Quan trọng khi dùng trong SingleChildScrollView
      itemCount: staffList.length,
      itemBuilder: (context, index) {
        final staff = staffList[index];
        // Thêm key cho mỗi card để tránh vấn đề rendering
        return StaffCard(
          key: ValueKey('staff_card_${staff.id}'),
          staff: staff,
          onTap: () {
            setState(() {
              if (widget.addStaffList.contains(staff)) {
                widget.addStaffList.remove(staff);
              } else {
                widget.addStaffList.add(staff);
              }
            });
          },
          addStaffList: widget.addStaffList,
        );
      },
    );
  }

  Widget _buildSelectAllOption(List<Staff> filteredStaff) {
    // Tính toán trạng thái của checkbox "Chọn tất cả"
    bool isAllSelected =
        filteredStaff.isNotEmpty &&
        filteredStaff.every((staff) => widget.addStaffList.contains(staff));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Checkbox(
            value: isAllSelected,
            activeColor: const Color(0xFF6C63FF),
            onChanged: (bool? value) {
              setState(() {
                if (value == true) {
                  // Thêm tất cả nhân viên đã lọc vào danh sách mà chưa có
                  for (var staff in filteredStaff) {
                    if (!widget.addStaffList.contains(staff)) {
                      widget.addStaffList.add(staff);
                    }
                  }
                } else {
                  // Xóa tất cả nhân viên đã lọc khỏi danh sách
                  widget.addStaffList.removeWhere(
                    (staff) => filteredStaff.contains(staff),
                  );
                }
              });
            },
          ),
          const SizedBox(width: 8),
          Text(
            "Chọn tất cả",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            "đã chọn ${widget.addStaffList.length} ",
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
