import 'bloc/group/project_cubit.dart';
import 'bloc/navigation/navigation_cubit.dart';
import 'bloc/recurring/recurring_reminders_cubit.dart';
import 'bloc/theme/theme_cubit.dart';
import 'data/local/DatabaseHelper.dart';
import 'index.dart';
//flutterfire configure --project=flutterfire configure --project=todo-ac30e

void main() async {
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(
          create:
              (context) => TasksCubit(databaseHelper: DatabaseHelper.instance),
        ),
        BlocProvider(
          create:
              (context) => RecurringRemindersCubit(
                databaseHelper: DatabaseHelper.instance,
              ),
        ),
        BlocProvider(create: (context) => NavigationCubit()),
        BlocProvider(
          create:
              (context) => ProjectManagerCubit(
                groupRepository: ProjectManagerRepository(),
              )..readAll(),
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
