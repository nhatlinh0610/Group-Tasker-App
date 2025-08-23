import 'index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final notificationService = FirebaseNotificationService();
  await notificationService.init();
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await dotenv.load(fileName: ".env");
  runApp(AppLifecycleManager(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => NavigationCubit()),
        BlocProvider(create: (context) => ChatCubit(chatRepo: ChatRepository())),
        BlocProvider(
          create:
              (context) => GroupManagerCubit(groupRepository: GroupManagerRepository())..loadGroupList(keepAlive: true),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: context.read<ThemeCubit>().theme,
            home: HomeScreen(),
          );
        },
      ),
    );
  }
}
