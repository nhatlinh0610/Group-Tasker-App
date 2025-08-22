import '../../index.dart';

class BuildItemList extends StatefulWidget {
  final String title;
  final int index;
  final bool isExpanded;
  final VoidCallback? onToggle;
  final DateTime? dateTime;
  final DateTime? endDate;
  final String? status;
  final Color? statusColor;
  final BorderRadius? borderRadius;
  final bool? animation; // false = chevron bên trái, true = chevron bên phải
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showStatus; // Hiển thị status hay không

  const BuildItemList({
    super.key,
    required this.title,
    required this.index,
    this.isExpanded = false,
    this.onToggle,
    this.dateTime,
    this.status,
    this.statusColor,
    required this.borderRadius,
    this.animation = false, // Mặc định chevron bên trái
    this.endDate,
    this.onEdit,
    this.onDelete,
    this.showStatus = false, // Mặc định hiển thị status
  });

  @override
  State<BuildItemList> createState() => _BuildItemListState();
}

class _BuildItemListState extends State<BuildItemList> {
  @override
  void initState() {
    super.initState();
  }

  // Getter để format ngày tháng hiển thị
  String get formattedDate {
    if (widget.dateTime == null) return '';

    if (widget.endDate != null) {
      return '${_formatDateTime(widget.dateTime!)} - ${_formatDateTime(widget.endDate!)}';
    } else {
      return _formatDateTime(widget.dateTime!);
    }
  }

  bool get isDarkMode => context.read<ThemeCubit>().state.isDarkMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        // Gradient background tùy theo dark/light mode
        gradient: isDarkMode ? AppGradients.cardItemLightMode : AppGradients.cardItemDarkMode,
        borderRadius: widget.borderRadius,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withAlpha((255 * 0.2).toInt()),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Xử lý sự kiện tap để toggle expanded
          onTap: widget.onToggle,
          splashColor: theme.colorScheme.onPrimary.withAlpha((255 * 0.1).toInt()),
          highlightColor: theme.colorScheme.onPrimary.withAlpha((255 * 0.05).toInt()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: _buildMainContent(theme),
          ),
        ),
      ),
    );
  }

  // Widget để build nội dung chính với chevron ở vị trí tương ứng
  Widget _buildMainContent(ThemeData theme) {
    if (widget.animation == true) {
      // Chevron bên trái
      return Row(
        children: [_buildLeadingIcon(theme), const SizedBox(width: 12), Expanded(child: _buildContent(theme))],
      );
    } else {
      // Chevron bên phải
      return Row(
        children: [Expanded(child: _buildContent(theme)), const SizedBox(width: 12), _buildLeadingIcon(theme)],
      );
    }
  }

  // Widget để build icon chevron
  Widget _buildLeadingIcon(ThemeData theme) {
    return AnimatedRotation(
      turns: widget.isExpanded ? 0.25 : 0.0, // 90 độ (0.25 vòng) khi mở rộng
      duration: const Duration(milliseconds: 200),
      child: Icon(Icons.chevron_right, color: theme.colorScheme.primary),
    );
  }

  // Widget để build nội dung chính của item
  Widget _buildContent(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row chứa title và icon edit nằm ngang nhau
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title của item
            Expanded(child: Text(widget.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),

            // Icon edit nằm ngang với title (chỉ hiển thị khi showEditIcon = true)
          ],
        ),

        const SizedBox(height: 8),

        // Row chứa thông tin ngày tháng và trạng thái
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Phần ngày tháng bên trái
            if (widget.dateTime != null)
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(formattedDate, style: TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            // Phần trạng thái bên phải (chỉ hiển thị khi showStatus = true)
            if (widget.showStatus)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Trạng thái hoàn thành/đang làm
                  _buildCompletionStatus(theme),
                  // Status chip (nếu có)
                  if (widget.status != null) ...[const SizedBox(width: 8), _buildStatusChip(theme)],
                ],
              ),
          ],
        ),
      ],
    );
  }

  // Widget để build status hoàn thành/đang làm
  Widget _buildCompletionStatus(ThemeData theme) {
    bool isCompleted = widget.status?.toLowerCase().contains('hoàn thành') ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCompleted ? Colors.green : Colors.orange, width: 0.5),
      ),
      child: Text(
        isCompleted ? 'Hoàn thành' : 'Đang làm',
        style: TextStyle(fontSize: 10, color: isCompleted ? Colors.green : Colors.orange, fontWeight: FontWeight.w500),
      ),
    );
  }

  // Widget để build status chip
  Widget _buildStatusChip(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: widget.statusColor ?? theme.colorScheme.secondary,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: (widget.statusColor ?? theme.colorScheme.secondary).withAlpha((255 * 0.3).toInt()),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(widget.status!, style: TextStyle(fontSize: 11)),
    );
  }

  // Helper method để format DateTime thành string
  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }
}
