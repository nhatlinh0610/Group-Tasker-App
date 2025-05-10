import 'package:intl/intl.dart';

import '/index.dart';

class ProjectManagerScreen extends StatefulWidget {
  const ProjectManagerScreen({Key? key}) : super(key: key);

  @override
  _ProjectManagerScreen createState() => _ProjectManagerScreen();
}

class _ProjectManagerScreen extends State<ProjectManagerScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController textController = TextEditingController();

  void createProjectManager(String name) async {
    final user = _auth.currentUser;
    if (user != null && name.isNotEmpty) {
      final groups = ProjectManager(
        name: name,
        createdAt: DateTime.now(),
        projectOwnerId: user.uid,
      );
      context.read<ProjectManagerCubit>().createProjectManager(groups);
    } else {
      // Xử lý trường hợp chưa đăng nhập hoặc tên nhóm trống
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bạn cần đăng nhập để tạo nhóm'),
            backgroundColor: accentPurple,
          ),
        );
        // Có thể chuyển người dùng đến màn hình đăng nhập
        // Navigator.pushNamed(context, '/login');
      } else if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vui lòng nhập tên nhóm'),
            backgroundColor: accentPurple,
          ),
        );
      }
    }
  }

  void showProjectManagerCreationDialog() {
    // Reset controller trước khi hiển thị hộp thoại
    textController.clear();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: veryLightPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Tạo nhóm',
            style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: textController,
            decoration: InputDecoration(
              hintText: 'Nhập tên nhóm',
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: lightPurple),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryPurple, width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                createProjectManager(textController.text);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Tạo'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
    loadProject();
  }

  void loadProject() {
    context.read<ProjectManagerCubit>().readAll();
  }

  void _checkAuthentication() {
    final user = _auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vui lòng đăng nhập để quản lý nhóm'),
            backgroundColor: accentPurple,
            duration: Duration(seconds: 3),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Kiểm tra người dùng đã đăng nhập chưa
    final user = _auth.currentUser;

    return Theme(
      data: Theme.of(context).copyWith(
        primaryColor: primaryPurple,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: primaryPurple,
          secondary: accentPurple,
        ),
      ),
      child: Scaffold(
        backgroundColor: veryLightPurple.withOpacity(0.5),
        appBar: AppBar(
          title: Text(
            'Quản lý nhóm',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: primaryPurple,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.qr_code_scanner, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => QrScanScreen()),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.info_outline, color: Colors.white),
              onPressed: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        backgroundColor: veryLightPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        title: Text(
                          'Thông tin',
                          style: TextStyle(
                            color: primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text('Quản lý các nhóm của bạn'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Đóng',
                              style: TextStyle(color: accentPurple),
                            ),
                          ),
                        ],
                      ),
                );
              },
            ),
          ],
        ),
        body:
            user == null
                ? BuildLoginRequiredState()
                : BlocConsumer<ProjectManagerCubit, ProjectManagerState>(
                  builder: (context, state) {
                    if (state is ProjectManagerLoading) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: primaryPurple),
                            SizedBox(height: 16),
                            Text(
                              'Đang tải dữ liệu...',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: accentPurple,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (state is ProjectManagerLoaded &&
                        state.projectManager.isNotEmpty) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              GradientColors.gradientColors[2],
                              Colors.white,
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Đã bỏ container "Danh sách nhóm" theo yêu cầu
                              Expanded(
                                child: ListView.builder(
                                  itemCount: state.projectManager.length,
                                  itemBuilder: (context, index) {
                                    final group = state.projectManager[index];
                                    String formattedDate =
                                        group.createdAt != null
                                            ? DateFormat(
                                              'dd/MM/yyyy',
                                            ).format(group.createdAt!)
                                            : 'Không có ngày';

                                    // Tạo màu gradient dựa trên index để có sự đa dạng
                                    Color cardColor =
                                        index % 2 == 0
                                            ? ultraLightPurple
                                            : veryLightPurple.withOpacity(0.5);

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    ProjectManagerDetail(
                                                      groupId: group.id ?? '',
                                                    ),
                                          ),
                                        ).then((_) => loadProject());
                                      },
                                      child: Container(
                                        margin: EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cardColor,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: lightPurple.withOpacity(
                                                0.3,
                                              ),
                                              blurRadius: 10,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ListTile(
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 12,
                                          ),
                                          leading: Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors:
                                                    GradientColors
                                                        .gradientColors,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                group.name
                                                    .substring(0, 1)
                                                    .toUpperCase(),
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 22,
                                                ),
                                              ),
                                            ),
                                          ),
                                          title: Text(
                                            group.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: accentPurple,
                                            ),
                                          ),
                                          subtitle: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  formattedDate,
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          trailing: Icon(
                                            Icons.arrow_forward_ios,
                                            color: primaryPurple,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    // Trạng thái trống (không có nhóm)
                    return BuildEmptyState(
                      theme: Theme.of(context),
                      showDialog: showProjectManagerCreationDialog,
                      icon: Icons.group,
                      title: 'nhóm',
                    );
                  },
                  listener: (BuildContext context, ProjectManagerState state) {
                    if (state is ProjectManagerError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: accentPurple,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  },
                ),
        floatingActionButton:
            user != null
                ? FloatingActionButton.extended(
                  onPressed: showProjectManagerCreationDialog,
                  icon: Icon(Icons.add),
                  label: Text('Thêm nhóm'),
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 4,
                )
                : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }
}
