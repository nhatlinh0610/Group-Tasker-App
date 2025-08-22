import '../../index.dart';

class StaffSelectionDialog extends StatefulWidget {
  final List<Members> availableStaff;
  final List<Members> selectedStaff;
  final bool multiSelect;
  final String title;
  final String? searchHint;

  const StaffSelectionDialog({
    super.key,
    required this.availableStaff,
    this.selectedStaff = const [],
    this.multiSelect = true,
    this.title = 'Chọn thành viên',
    this.searchHint = 'Tìm kiếm nhân viên...',
  });

  @override
  State<StaffSelectionDialog> createState() => _StaffSelectionDialogState();
}

class _StaffSelectionDialogState extends State<StaffSelectionDialog> {
  late List<Members> _selectedStaff;
  List<Members> _filteredStaff = [];
  final TextEditingController _searchController = TextEditingController();
  late bool isDarkMode;
  late String groupOwnerId;

  @override
  void initState() {
    super.initState();
    _selectedStaff = List.from(widget.selectedStaff);
    _filteredStaff = List.from(widget.availableStaff);
    _searchController.addListener(_filterStaff);
    isDarkMode = ThemeHelper.isDarkMode(context);
    final group = context.read<GroupManagerCubit>().state;
    if (group is GroupManagerDetailLoaded) {
      groupOwnerId = group.groupManager.groupOwnerId;
    } else {
      groupOwnerId = '';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterStaff() {
    setState(() {
      if (_searchController.text.isEmpty) {
        _filteredStaff = List.from(widget.availableStaff);
      } else {
        _filteredStaff =
            widget.availableStaff
                .where((staff) => staff.id.toLowerCase().contains(_searchController.text.toLowerCase()))
                .toList();
      }
    });
  }

  void _toggleStaffSelection(Members staff) {
    setState(() {
      if (widget.multiSelect) {
        if (_selectedStaff.contains(staff)) {
          _selectedStaff.remove(staff);
        } else {
          _selectedStaff.add(staff);
        }
      } else {
        _selectedStaff.clear();
        _selectedStaff.add(staff);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildSelectedCount(),
            const SizedBox(height: 8),
            Expanded(child: _buildStaffList()),
            const SizedBox(height: 16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close, color: isDarkMode ? Colors.white70 : Colors.grey),
          splashRadius: 20,
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDarkMode ? const Color(0xFF404040) : Colors.grey[300]!),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(fontSize: 14, color: isDarkMode ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: widget.searchHint,
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: isDarkMode ? Colors.white54 : Colors.grey[500]),
          prefixIcon: Icon(Icons.search, color: isDarkMode ? Colors.white54 : Colors.grey[500]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSelectedCount() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF).withAlpha(isDarkMode ? 40 : 20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Đã chọn: ${_selectedStaff.length}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDarkMode ? const Color(0xFF8B83FF) : const Color(0xFF6C63FF),
            ),
          ),
        ),
        const Spacer(),
        if (widget.multiSelect && _selectedStaff.isNotEmpty)
          TextButton(
            onPressed: () {
              setState(() {
                _selectedStaff.clear();
              });
            },
            child: Text(
              'Bỏ chọn tất cả',
              style: GoogleFonts.poppins(fontSize: 12, color: isDarkMode ? Colors.red[300] : Colors.red[400]),
            ),
          ),
      ],
    );
  }

  Widget _buildStaffList() {
    if (_filteredStaff.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: isDarkMode ? Colors.white38 : Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Không tìm thấy nhân viên nào',
              style: GoogleFonts.poppins(fontSize: 14, color: isDarkMode ? Colors.white54 : Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _filteredStaff.length,
      separatorBuilder: (context, index) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final members = _filteredStaff[index];
        return StaffCardLite(
          members: members,
          addStaffList: _selectedStaff,
          showSelection: true,
          onTap: () => _toggleStaffSelection(members),
          groupOwnerId: groupOwnerId,
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              side: BorderSide(color: isDarkMode ? const Color(0xFF404040) : Colors.grey[300]!),
              backgroundColor: isDarkMode ? const Color(0xFF2D2D2D) : Colors.transparent,
            ),
            child: Text(
              'Hủy',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _selectedStaff.isNotEmpty ? () => Navigator.of(context).pop(_selectedStaff) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  _selectedStaff.isNotEmpty
                      ? const Color(0xFF6C63FF)
                      : (isDarkMode ? const Color(0xFF404040) : Colors.grey[300]),
              foregroundColor:
                  _selectedStaff.isNotEmpty ? Colors.white : (isDarkMode ? Colors.white38 : Colors.grey[500]),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: Text(
              'Xác nhận${_selectedStaff.isNotEmpty ? ' (${_selectedStaff.length})' : ''}',
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

// Helper function để hiển thị dialogs
class StaffSelectionHelper {
  static Future<List<Members>?> showStaffSelectionDialog({
    required BuildContext context,
    required List<Members> availableStaff,
    List<Members> selectedStaff = const [],
    bool multiSelect = true,
    String title = 'Chọn thành viên',
    String? searchHint,
  }) async {
    return await showDialog<List<Members>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StaffSelectionDialog(
          availableStaff: availableStaff,
          selectedStaff: selectedStaff,
          multiSelect: multiSelect,
          title: title,
          searchHint: searchHint,
        );
      },
    );
  }
}
