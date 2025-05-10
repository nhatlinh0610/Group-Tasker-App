// Core Dart libraries
export 'dart:async';
export 'dart:convert';
export 'dart:io';
export 'dart:math';

// Firebase related
export 'package:cloud_firestore/cloud_firestore.dart';
// External packages (Other)
export 'package:equatable/equatable.dart';
export 'package:firebase_auth/firebase_auth.dart';
export 'package:firebase_core/firebase_core.dart';
// External packages (Flutter)
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:flutter_bloc/flutter_bloc.dart';
export 'package:google_fonts/google_fonts.dart';
export 'package:google_sign_in/google_sign_in.dart';
export 'package:image_picker/image_picker.dart';
export 'package:mobile_scanner/mobile_scanner.dart'
    hide GeoPoint; // Ẩn GeoPoint
export 'package:provider/provider.dart'
    show ProviderNotFoundException, ReadContext, SelectContext, WatchContext;
export 'package:qr_flutter/qr_flutter.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'package:sqflite/sqflite.dart' hide Transaction; // Ẩn Transaction
export 'package:table_calendar/table_calendar.dart';
export 'package:todo/presentation/group_deital/widget/staff_card.dart';

export '/core/utils/colors.dart';
export '/core/utils/gradient_colors.dart';
export '/core/utils/search_field_util.dart';
export '/data/remote/firebase_auth_service.dart';
export '/presentation/QR/qr_scan_screen.dart';
export '/presentation/group_deital/project_detail.dart';
export '/presentation/home/appbar_home.dart';
export '/presentation/home/widgets/theme%20_toggle_icon.dart';
export '/presentation/widget/build_empty_state.dart';
export '/presentation/widget/build_login_required_state.dart';
// Bloc and State
export '../bloc/group/project_cubit.dart';
export '../bloc/group/project_state.dart';
export '../bloc/recurring/recurring_reminders_state.dart';
export '../bloc/tasks/tasks_cubit.dart';
export '../bloc/tasks/tasks_state.dart';
export '../bloc/theme/theme_cubit.dart';
export '../bloc/theme/theme_state.dart';
// Theme and Utils
export '../config/theme/app_theme.dart';
export '../core/utils/dialog_utils.dart';
// Data access
export '../data/local/DatabaseHelper.dart';
// Models
export '../data/models/recurring_reminders.dart';
export '../data/models/remote/join_request.dart';
export '../data/models/remote/message.dart';
export '../data/models/remote/phase.dart';
export '../data/models/remote/project_manager.dart';
export '../data/models/remote/staff.dart';
export '../data/models/remote/task.dart';
export '../data/models/task_item.dart';
export '../data/models/tasks.dart';
// UI Components
export '../presentation/group_deital/chat/chat_screen.dart';
export '../presentation/group_deital/chat/message_bubble.dart';
export '../presentation/group_deital/chat/message_composer.dart';
export '../presentation/group_deital/employee/employee_list.dart';
export '../presentation/group_deital/phase/add_phase_dialog.dart';
export '../presentation/group_deital/phase/phases_list.dart';
export '../presentation/group_deital/widget/project_manager_appbar.dart';
export '../presentation/home/home_screen.dart';
export '../presentation/widget/build_confirmation_dialog.dart';
export '../presentation/widget/state/app_states.dart';
export '../presentation/widget/state/empty_state.dart';
export '../presentation/widget/state/error_state.dart';
export '../presentation/widget/state/loading_state.dart';
// Repositories
export '../repositories/project_manager_repository.dart';
export '../repositories/staff_repository.dart';
