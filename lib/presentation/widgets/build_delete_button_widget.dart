import '../../index.dart';

class BuildDeleteButtonWidget extends StatelessWidget {
  final bool isEditMode;
  final Set<String> selectedPhaseIds;
  final VoidCallback deleteSelectedPhases;

  const BuildDeleteButtonWidget({
    super.key,
    required this.isEditMode,
    required this.selectedPhaseIds,
    required this.deleteSelectedPhases,
  });

  @override
  Widget build(BuildContext context) {
    return isEditMode
        ? Positioned(
          top: 16,
          left: 12,
          right: 12,
          child: AnimatedOpacity(
            opacity: selectedPhaseIds.isNotEmpty ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                gradient: AppGradients.actionBar,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryOrange.withAlpha(30),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 2,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: selectedPhaseIds.isEmpty ? null : deleteSelectedPhases,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.white.withAlpha(20), shape: BoxShape.circle),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Xóa ${selectedPhaseIds.length} giai đoạn đã chọn',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                          child: Text(
                            '${selectedPhaseIds.length}',
                            style: const TextStyle(color: Color(0xFFFF416C), fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
        : const SizedBox.shrink(); // Trả về kích thước rỗng nếu không ở chế độ chỉnh sửa
  }
}
