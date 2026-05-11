import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/screens/main_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [GoRoute(path: '/', builder: (context, state) => const MainScreen())],
);
