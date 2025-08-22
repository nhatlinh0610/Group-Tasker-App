import '/index.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Map<String, dynamic>> tasksWithGroupAndPhase = [];

  bool get isDarkMode => context.read<ThemeCubit>().state.isDarkMode;

  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    final repo = GroupManagerRepository();
    final loadedAssignments = await repo.getUserAssignmentsTasks();

    if (!mounted) return;

    setState(() {
      tasksWithGroupAndPhase = loadedAssignments;
    });

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  void loadProjectList() async {
    await context.read<GroupManagerCubit>().loadGroupList(keepAlive: true);
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
    }
  }

  void navigateToGroup(String groupId) async {
    await context.read<GroupManagerCubit>().readProjectManagerDetail(groupId: groupId);
    navigateTo(function: () => loadProjectList(), context, GroupManagerDetail(groupId: groupId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PreferredSize(preferredSize: Size.fromHeight(kToolbarHeight), child: AppbarHome()),
      body: BlocBuilder<GroupManagerCubit, GroupManagerState>(
        builder: (context, state) {
          if (state is GroupManagerLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is GroupManagerLoaded) {
            return _buildMainContent();
          } else if (state is GroupManagerError) {
            return Center(child: Text('Đã xảy ra lỗi: ${state.message}'));
          } else {
            return const Center(child: Text('Không có dữ liệu'));
          }
        },
      ),
    );
  }

  Widget _buildMainContent() {
    return Stack(
      children: [
        Column(
          children: [
            TableCalendar(
              focusedDay: _focusedDay,
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  final hasTask = tasksWithGroupAndPhase.any((item) {
                    final task = item['task'] as Task;
                    return task.deadline.year == date.year &&
                        task.deadline.month == date.month &&
                        task.deadline.day == date.day;
                  });
                  if (hasTask) {
                    return Positioned(bottom: 1, child: Icon(Icons.task, size: 20, color: Colors.blue));
                  }
                  return null;
                },
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(color: Colors.blue.withOpacity(0.5), shape: BoxShape.circle),
                selectedDecoration: BoxDecoration(color: Colors.orange.withOpacity(0.7), shape: BoxShape.circle),
                defaultTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                weekendTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                weekendStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child:
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : tasksWithGroupAndPhase.isNotEmpty
                        ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Việc làm được giao trong nhóm',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: ListView.builder(
                                itemCount: tasksWithGroupAndPhase.length,
                                itemBuilder: (context, index) {
                                  final item = tasksWithGroupAndPhase[index];
                                  final task = item['task'] as Task;
                                  final groupId = item['groupId'];

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: BuildItemList(
                                      title: "Nội dung: ${task.description}",
                                      index: index,
                                      onToggle: () => navigateToGroup(groupId),
                                      dateTime: task.deadline,
                                      statusColor: _getStatusColor(task.status),
                                      borderRadius: BorderRadius.circular(16),
                                      showStatus: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                        : const Center(child: Text('Chưa thêm việc cần làm', style: TextStyle(fontSize: 16))),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
