import '../../../index.dart';

class EmployeeList extends StatefulWidget {
  final ProjectManager projectManager;

  const EmployeeList({Key? key, required this.projectManager})
    : super(key: key);

  @override
  State<EmployeeList> createState() => _EmployeeListState();
}

class _EmployeeListState extends State<EmployeeList> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print(widget.projectManager.staffList);
    });
  }

  @override
  Widget build(BuildContext context) {
    print(
      'Rendering EmployeeList , length: ${widget.projectManager.staffList?.length}',
    );
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.projectManager.staffList?.length ?? 0,
      itemBuilder: (context, index) {
        final staff = widget.projectManager.staffList![index];
        return StaffCard(staff: staff);
      },
    );
  }

  void _sendEmail(dynamic employee) {
    // Chức năng gửi email cho nhân viên
    // Ví dụ: sử dụng url_launcher để mở ứng dụng email
    // if (employee.email != null && employee.email.isNotEmpty) {
    //   launch('mailto:${employee.email}');
    // }
  }

  void _callEmployee(dynamic employee) {
    // Chức năng gọi điện thoại cho nhân viên
    // Ví dụ: sử dụng url_launcher để mở ứng dụng gọi điện
    // if (employee.phone != null && employee.phone.isNotEmpty) {
    //   launch('tel:${employee.phone}');
    // }
  }
}
