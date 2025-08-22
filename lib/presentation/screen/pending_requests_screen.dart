import 'package:intl/intl.dart';

import '../../index.dart';

class PendingRequestsScreen extends StatefulWidget {
  final String groupId;
  final String groupOwnerId;
  final GroupManager gr;

  const PendingRequestsScreen({required this.groupId, required this.groupOwnerId, required this.gr, super.key});

  @override
  PendingRequestsScreenState createState() => PendingRequestsScreenState();
}

class PendingRequestsScreenState extends State<PendingRequestsScreen> {
  final Color primaryColor = const Color(0xFF845EC2);
  final Color primaryLightColor = const Color(0xFFD5B4FF);
  final staffRepository = StaffRepository();
  bool _isProcessing = false;
  String _processingMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yêu cầu tham gia'), backgroundColor: primaryColor, centerTitle: true),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [primaryColor.withAlpha(5), Colors.white],
              ),
            ),
            child: StreamBuilder<List<JoinRequest>>(
              stream: staffRepository.fetchRequestsWithUserData(
                groupOwnerId: widget.groupOwnerId,
                groupId: widget.groupId,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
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
                  itemBuilder: (c, i) => _buildRequestItem(requests[i]),
                );
              },
            ),
          ),
          // Dialog trạng thái xử lý
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: Center(child: LoadingDialog(message: _processingMessage, color: primaryColor)),
            ),
        ],
      ),
    );
  }

  Widget _buildRequestItem(JoinRequest request) {
    final user = request.userInfo;
    final formattedDate = request.createdAt != null ? DateFormat('dd/MM HH:mm').format(request.createdAt!) : 'Không rõ';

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
                        (user?.avatar != null && user!.avatar.isNotEmpty) ? NetworkImage(user.avatar) : null,
                    backgroundColor: primaryLightColor,
                    child:
                        (user?.avatar == null)
                            ? Text(
                              user != null && user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.white, fontSize: 20),
                            )
                            : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Không rõ',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                            const SizedBox(width: 4),
                            Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (user?.email != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      Icon(Icons.email_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(child: Text(user!.email, style: TextStyle(color: Colors.grey[800]))),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _actionBtn('Từ chối', Icons.close, Colors.red, false, request.id)),
                  const SizedBox(width: 12),
                  Expanded(child: _actionBtn('Chấp nhận', Icons.check, Colors.green, true, request.id)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color, bool approve, String reqId) => ElevatedButton.icon(
    onPressed: () => _respondRequest(reqId, approve),
    icon: Icon(icon, size: 18),
    label: Text(label),
    style: ElevatedButton.styleFrom(
      backgroundColor: approve ? color : Colors.white,
      foregroundColor: approve ? Colors.white : color,
      side: approve ? null : BorderSide(color: color),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  Future<void> _respondRequest(String reqId, bool approve) async {
    // Hiển thị trạng thái xử lý bằng cách cập nhật state
    setState(() {
      _isProcessing = true;
      _processingMessage = approve ? 'Đang chấp nhận...' : 'Đang từ chối...';
    });

    try {
      // Thực hiện cập nhật trạng thái
      await staffRepository.updateRequestStatus(reqId: reqId, approve: approve);

      // Nếu widget vẫn còn mounted thì show Snackbar
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(approve ? 'Đã chấp nhận' : 'Đã từ chối'), backgroundColor: Colors.green));
      }
      if (approve) {
        loadProjectManager();
      }
    } catch (e) {
      // Hiển thị dialog lỗi với nút refresh
      if (mounted) {
        _showErrorDialog(e.toString(), approve);
      }
    } finally {
      // Ẩn trạng thái xử lý nếu widget vẫn còn mounted
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _showErrorDialog(String error, bool wasApprove) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              const SizedBox(width: 12),
              const Text('Có lỗi xảy ra'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Không thể ${wasApprove ? 'chấp nhận' : 'từ chối'} yêu cầu.',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                child: Text(error, style: TextStyle(fontSize: 14, color: Colors.grey[700], fontFamily: 'monospace')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Đóng'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {}); // Refresh lại stream
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );
      },
    );
  }

  void loadProjectManager() {
    context.read<GroupManagerCubit>().refreshCurrentProjectManager();
  }
}
