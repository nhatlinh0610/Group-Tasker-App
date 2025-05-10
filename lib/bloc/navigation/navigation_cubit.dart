import '../../../index.dart';

class NavigationCubit extends Cubit<bool> {
  NavigationCubit() : super(false);

  void toggleFix() {
    emit(!state);
  }
}
