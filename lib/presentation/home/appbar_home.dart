import '/index.dart';

class AppbarHome extends StatefulWidget {
  const AppbarHome({super.key});

  @override
  State<AppbarHome> createState() => _AppbarHomeState();
}

class _AppbarHomeState extends State<AppbarHome> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data;

            return AppBar(
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ThemeToggleIcon(
                  isDarkMode: state.isDarkMode,
                  onPressed: () {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                ),
              ),
              title: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      FirebaseAuthService().login();
                    },
                    child: CircleAvatar(
                      radius: 20,
                      backgroundImage:
                          user?.photoURL != null
                              ? NetworkImage(user!.photoURL!)
                              : null,
                      child:
                          user?.photoURL == null
                              ? const Icon(Icons.person)
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (user != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName ?? 'Người dùng',
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          user.email ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    FirebaseAuthService().logout();
                  },
                  icon: const Icon(Icons.logout),
                  tooltip: 'Đăng xuất',
                ),
              ],
            );
          },
        );
      },
    );
  }
}
