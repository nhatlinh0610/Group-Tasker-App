import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/bloc/cubit/theme_cubit.dart';

class ThemeHelper {
  static bool isDarkMode(BuildContext context) {
    final themeCubit = context.read<ThemeCubit>();
    return themeCubit.state.isDarkMode;
  }

  static bool isLightMode(BuildContext context) {
    return !isDarkMode(context);
  }
}
