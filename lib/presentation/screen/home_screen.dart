import '/index.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0}) : assert(initialIndex >= 0 && initialIndex <= 2);

  static final globalKey = GlobalKey<_HomeScreenState>();

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;
  late final PageController _pageController;

  bool get isDarkMode => context.read<ThemeCubit>().state.isDarkMode;

  List<Task> tasks = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    if (context.read<NavigationCubit>().state == false) {
      if (index >= 0 && index < _pages.length) {
        setState(() {
          _selectedIndex = index;
          _pageController.jumpToPage(index);
        });
      }
    }
  }

  List<Widget> get _pages => [HomePage(), const ProjectManagerScreen(key: PageStorageKey('projectManager'))];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            if (_selectedIndex != index) {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
          physics: const NeverScrollableScrollPhysics(),
          children: _pages,
        ),
        bottomNavigationBar: BlocBuilder<NavigationCubit, bool>(
          builder: (BuildContext context, fixState) {
            return BottomNavigationBar(items: _buildNormalModeNavItems(), currentIndex: _selectedIndex, onTap: _onTap);
          },
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _buildNormalModeNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
      BottomNavigationBarItem(icon: Icon(Icons.group_work), label: 'Nhóm'),
    ];
  }
}
