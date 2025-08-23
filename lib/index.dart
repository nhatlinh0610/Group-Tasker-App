// Core Dart libraries
export 'dart:async';
export 'dart:convert';
export 'dart:io';
export 'dart:math';

// Firebase related
export 'package:cloud_firestore/cloud_firestore.dart';
export 'package:cloud_functions/cloud_functions.dart';
export 'package:cloudinary_public/cloudinary_public.dart';
export 'package:crypto/crypto.dart';
// External packages (Other)
export 'package:equatable/equatable.dart';
export 'package:file_picker/file_picker.dart';
export 'package:firebase_auth/firebase_auth.dart';
export 'package:firebase_core/firebase_core.dart';
export 'package:firebase_messaging/firebase_messaging.dart';
// External packages (Flutter)
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:flutter_bloc/flutter_bloc.dart';
export 'package:flutter_dotenv/flutter_dotenv.dart';
export 'package:flutter_local_notifications/flutter_local_notifications.dart';
export 'package:google_fonts/google_fonts.dart';
export 'package:google_sign_in/google_sign_in.dart';
export 'package:image_picker/image_picker.dart';
export 'package:mime/mime.dart';
export 'package:mobile_scanner/mobile_scanner.dart' hide GeoPoint; // Ẩn GeoPoint
export 'package:open_filex/open_filex.dart';
export 'package:path_provider/path_provider.dart';
export 'package:permission_handler/permission_handler.dart';
export 'package:provider/provider.dart' show ProviderNotFoundException, ReadContext, SelectContext, WatchContext;
export 'package:qr_flutter/qr_flutter.dart';
export 'package:rxdart/rxdart.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'package:sqflite/sqflite.dart' hide Transaction; // Ẩn Transaction
export 'package:table_calendar/table_calendar.dart';
export 'package:todo/bloc/cubit//navigation_cubit.dart';
export 'package:todo/core/service/cloudinary_service.dart';
export 'package:todo/presentation/screen/home_screen.dart';
export 'package:todo/presentation/screen/pending_requests_screen.dart';
export 'package:todo/presentation/screen/project_management_screen.dart';
export 'package:todo/presentation/screen/task_detail_screen.dart';
export 'package:todo/presentation/viewmodel/chat_viewmodel.dart';
export 'package:todo/presentation/viewmodel/group_manager_detail_viewmodel.dart';
export 'package:todo/presentation/widget/custom_date_picker.dart';
export 'package:todo/presentation/widget/custom_time_picker.dart';
export 'package:todo/presentation/widget/editable_phase_card.dart';
export 'package:todo/presentation/widget/home_page.dart';
export 'package:todo/presentation/widget/member_card.dart';
export 'package:todo/presentation/widget/member_card_lite.dart';
export 'package:todo/presentation/widget/phase_card.dart';
export 'package:todo/presentation/widget/project_manager_appbar.dart';
export 'package:todo/presentation/widget/reusable_options_dialog.dart';
export 'package:todo/presentation/widget/staff_selection_dialog.dart';
export 'package:todo/presentation/widgets/appbar_home.dart';
export 'package:todo/presentation/widgets/dialogs/create_project_dialog.dart';
export 'package:todo/presentation/widgets/dialogs/edit_phase_dialog.dart';
export 'package:todo/presentation/widgets/dialogs/error_dialog.dart';
export 'package:todo/presentation/widgets/tab/info_tab.dart';
export 'package:todo/presentation/widgets/tab/members_tab.dart';
export 'package:todo/presentation/widgets/tab/summary_tab.dart';
export 'package:todo/presentation/widgets/task_detail_body.dart';
export 'package:todo/presentation/widgets/task_detail_header.dart';
export 'package:todo/presentation/widgets/task_detail_header_of_body.dart';
export 'package:todo/presentation/widgets/task_detail_helpers.dart';
export 'package:uuid/uuid.dart';

export '/core/utils/colors.dart';
export '/core/utils/gradient_colors.dart';
export '/core/utils/search_field_util.dart';
export '/presentation/screen/group_detail_screen.dart';
export '/presentation/widget/build_login_required_state.dart';
export '../../../../config/constants/app_constants.dart';
export '../../../../core/utils/theme/icons_theme.dart';
export '../../../core/utils/add_task_dialog.dart';
export '../../../core/utils/dialog_snack_bar_helper.dart';
export '../../../core/utils/navigator.dart';
export '../../../core/utils/snackbar_helper.dart';
export '../../../data/models/remote/phase.dart';
export '../../config/theme/theme_helper.dart';
export '../../core/service/sound_service.dart';
export '../../core/service/text_limit_service.dart';
// Theme and Utils
export '../config/theme/app_theme.dart';
export '../core/service/stream_manager.dart';
// Data access
export '../data/local/DatabaseHelper.dart';
export '../data/models/remote/assignment.dart';
// Models
export '../data/models/remote/group_chat.dart';
export '../data/models/remote/group_manager.dart';
export '../data/models/remote/join_request.dart';
export '../data/models/remote/members.dart';
export '../data/models/remote/message.dart';
export '../data/models/remote/task.dart';
export '../data/models/remote/users.dart';
export '../exceptions/app_exceptions.dart';
export '../presentation/widget/build_item_list.dart';
export '../presentation/widgets/state/app_states.dart';
export '../presentation/widgets/state/empty_state.dart';
export '../presentation/widgets/state/error_state.dart';
export '../presentation/widgets/state/loading_state.dart';
export '../repositories/chat_repository.dart';
// Repositories
export '../repositories/group_manager_repository.dart';
export '../repositories/members_repository.dart';
export 'bloc/cubit/chat_cubit.dart';
// Bloc and State
export 'bloc/cubit/group_cubit.dart';
export 'bloc/cubit/theme_cubit.dart';
export 'bloc/state/chat_state.dart';
export 'bloc/state/group_state.dart';
export 'bloc/state/theme_state.dart';
export 'core/lifecycle/app_lifecycle_manager.dart';
export 'core/service/firebase_auth_service.dart';
export 'core/service/firebase_notification_service.dart';
// UI Components
export 'presentation/screen/chat_screen.dart';
export 'presentation/screen/qr_scan_screen.dart';
export 'presentation/screen/qr_view_screen.dart';
export 'presentation/viewmodel/group_management_viewmodel.dart';
export 'presentation/viewmodel/qr_view_viewmodel.dart';
export 'presentation/viewmodel/task_detail_viewmodel.dart';
export 'presentation/widget/buildTaskItem.dart';
export 'presentation/widget/build_status_dropdown.dart';
export 'presentation/widget/members_list.dart';
export 'presentation/widget/phases_list.dart';
export 'presentation/widget/theme _toggle_icon.dart';
export 'presentation/widgets/build_delete_button_widget.dart';
export 'presentation/widgets/build_empty_state.dart';
export 'presentation/widgets/dialogs/add_phase_dialog.dart';
export 'presentation/widgets/dialogs/delete_task_dialog.dart';
export 'presentation/widgets/dialogs/dialog_helper.dart';
export 'presentation/widgets/dialogs/edit_task_dialog.dart';
export 'presentation/widgets/dialogs/show_submission_status.dart';
export 'presentation/widgets/dialogs/submit_document_dialog.dart';
export 'presentation/widgets/message_bubble.dart';
export 'presentation/widgets/qr_glow_animation.dart';
export 'presentation/widgets/task_detail_widgets.dart';
