import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'features/activities/controllers/activity_controller.dart';
import 'features/activities/data/activity_repository.dart';
import 'features/assistant/controllers/assistant_controller.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/leaves/controllers/leave_controller.dart';
import 'features/leaves/data/leave_repository.dart';
import 'features/schedules/controllers/schedule_controller.dart';
import 'features/schedules/data/schedule_repository.dart';

void main() {
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (_) => AuthController(ApiAuthRepository(api))),
        ChangeNotifierProvider(create: (_) => ScheduleController(ApiScheduleRepository(api))),
        ChangeNotifierProvider(create: (_) => LeaveController(ApiLeaveRepository(api))),
        ChangeNotifierProvider(create: (_) => ActivityController(ApiActivityRepository(api))),
        ChangeNotifierProvider(create: (_) => AssistantController()),
      ],
      child: const CanossaFacultySyncApp(),
    ),
  );
}
