import 'package:intl/intl.dart';

import '../../../index.dart';

class PendingRequestsScreen extends StatefulWidget {
  final String projectId;
  final String projectOwnerId;
  final ProjectManager gr;

  PendingRequestsScreen({
    required this.projectId,
    required this.projectOwnerId,
    required this.gr,
    Key? key,
  }) : super(key: key);

  @override
  _PendingRequestsScreenState createState() => _PendingRequestsScreenState();
}

class _PendingRequestsScreenState extends State<PendingRequestsScreen> {
  final Color primaryColor = const Color(0xFF845EC2);
  final Color primaryLightColor = const Color(0xFFD5B4FF);
  final staffRepository = StaffRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yêu cầu tham gia'),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor.withOpacity(0.05), Colors.white],
          ),
        ),
        child: StreamBuilder<List<JoinRequest>>(
          stream: staffRepository.fetchRequestsWithUserData(
            projectOwnerId: widget.projectOwnerId,
            projectId: widget.projectId,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              LoadingDialog.show(
                context,
                message: 'Đang xử lý',
                showAnimatedDots: true,
              );
            }
            if (snapshot.hasError) {
              return ErrorState(
                error: snapshot.error.toString(),
                title: 'Không thể tải yêu cầu',
                iconColor: Colors.redAccent,
                onRetry: () => setState(() {}),
              );
            }
            final requests = snapshot.data;
            if (requests == null || requests.isEmpty) {
              return NoRequestsState(iconColor: primaryLightColor);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: requests.length,
              itemBuilder: (c, i) => _buildRequestItem(c, requests[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, JoinRequest request) {
    final formattedDate = DateFormat('dd/MM HH:mm').format(request.createdAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage:
                        request.requestedAvatar != null
                            ? NetworkImage(request.requestedAvatar!)
                            : null,
                    child:
                        request.requestedAvatar == null
                            ? Text(
                              request.requestedName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            )
                            : null,
                    backgroundColor: primaryLightColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.requestedName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: primaryLightColor.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                request.role,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.access_time,
                              size: 12,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.requestedEmail,
                        style: TextStyle(color: Colors.grey[800]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _actionBtn(
                      context,
                      'Từ chối',
                      Icons.close,
                      Colors.red,
                      false,
                      request.id,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _actionBtn(
                      context,
                      'Chấp nhận',
                      Icons.check,
                      Colors.green,
                      true,
                      request.id,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(
    BuildContext c,
    String label,
    IconData icon,
    Color color,
    bool approve,
    String reqId,
  ) => ElevatedButton.icon(
    onPressed: () => _respondRequest(c, reqId, approve),
    icon: Icon(icon, size: 18),
    label: Text(label),
    style: ElevatedButton.styleFrom(
      backgroundColor: approve ? color : Colors.white,
      foregroundColor: approve ? Colors.white : color,
      side: approve ? null : BorderSide(color: color),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
  Future<void> _respondRequest(
    BuildContext context,
    String reqId,
    bool approve,
  ) async {
    // Giữ context gốc để show Snackbar sau này
    final BuildContext contextRef = context;

    // Biến sẽ chứa context của dialog để pop sau
    late BuildContext dialogContext;

    // Hiển thị loading dialog, không await
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        dialogContext = ctx;
        return LoadingDialog(
          message: approve ? 'Đang chấp nhận...' : 'Đang từ chối...',
          color: primaryColor,
        );
      },
    );

    try {
      // Thực hiện cập nhật trạng thái
      await staffRepository.updateRequestStatus(reqId: reqId, approve: approve);

      // Nếu widget vẫn còn mounted thì show Snackbar
      if (mounted) {
        ScaffoldMessenger.of(contextRef).showSnackBar(
          SnackBar(
            content: Text(approve ? 'Đã chấp nhận' : 'Đã từ chối'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(contextRef).showSnackBar(
          SnackBar(
            content: Text('Đã xảy ra lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Luôn pop dialog trên chính context của nó
      Navigator.of(dialogContext, rootNavigator: true).pop();
    }
  }
}
