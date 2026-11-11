import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/services/auth_service.dart';
import 'data/services/destination_repository.dart';
import 'data/services/expense_repository.dart';
import 'data/services/favorite_repository.dart';
import 'data/services/trip_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registration_screen.dart';
import 'screens/explore/destination_details_screen.dart';
import 'screens/explore/destination_search_screen.dart';
import 'screens/explore/saved_places_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/trips/activity_form_screen.dart';
import 'screens/trips/expense_form_screen.dart';
import 'screens/trips/trip_details_screen.dart';
import 'screens/trips/trip_form_screen.dart';
import 'state/auth_provider.dart';
import 'state/destination_provider.dart';
import 'state/settings_provider.dart';
import 'state/expense_provider.dart';
import 'state/favorites_provider.dart';
import 'state/trip_provider.dart';
import 'widgets/empty_state.dart';

class ComfyGoApp extends StatelessWidget {
  const ComfyGoApp({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(preferences)),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(preferences)),
        ),
        ChangeNotifierProvider(
          create: (_) => DestinationProvider(const DestinationRepository()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, TripProvider>(
          create: (_) => TripProvider(TripRepository(preferences)),
          update: (_, auth, previous) {
            final provider =
                previous ?? TripProvider(TripRepository(preferences));
            final email = auth.user?.email;
            if (provider.userEmail != email) {
              Future.microtask(() => provider.syncUser(email));
            }
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
          create: (_) => FavoritesProvider(FavoriteRepository(preferences)),
          update: (_, auth, previous) {
            final provider =
                previous ?? FavoritesProvider(FavoriteRepository(preferences));
            final email = auth.user?.email;
            if (provider.userEmail != email) {
              Future.microtask(() => provider.syncUser(email));
            }
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, ExpenseProvider>(
          create: (_) => ExpenseProvider(ExpenseRepository(preferences)),
          update: (_, auth, previous) {
            final provider =
                previous ?? ExpenseProvider(ExpenseRepository(preferences));
            final email = auth.user?.email;
            if (provider.userEmail != email) {
              Future.microtask(() => provider.syncUser(email));
            }
            return provider;
          },
        ),
      ],
      child: const _ComfyGoMaterialApp(),
    );
  }
}

class _ComfyGoMaterialApp extends StatelessWidget {
  const _ComfyGoMaterialApp();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      title: 'ComfyGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.25,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;

    final Widget page;
    switch (settings.name) {
      case AppRoutes.splash:
        page = const SplashScreen();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.register:
        page = const RegistrationScreen();
      case AppRoutes.home:
        page = const HomeScreen();
      case AppRoutes.destinationSearch:
        page = const DestinationSearchScreen();
      case AppRoutes.destinationDetails:
        if (arguments is! DestinationDetailsArgs) {
          return _notFoundRoute(settings);
        }
        page = DestinationDetailsScreen(destination: arguments.destination);
      case AppRoutes.tripForm:
        final args = arguments is TripFormArgs ? arguments : null;
        page = TripFormScreen(
          trip: args?.trip,
          prefillDestination: args?.prefillDestination,
        );
      case AppRoutes.tripDetails:
        if (arguments is! TripDetailsArgs) {
          return _notFoundRoute(settings);
        }
        page = TripDetailsScreen(tripId: arguments.tripId);
      case AppRoutes.activityForm:
        if (arguments is! ActivityFormArgs) {
          return _notFoundRoute(settings);
        }
        page = ActivityFormScreen(
          tripId: arguments.tripId,
          activity: arguments.activity,
        );
      case AppRoutes.expenseForm:
        if (arguments is! ExpenseFormArgs) {
          return _notFoundRoute(settings);
        }
        page = ExpenseFormScreen(
          tripId: arguments.tripId,
          expense: arguments.expense,
        );
      case AppRoutes.savedPlaces:
        page = const SavedPlacesScreen();
      case AppRoutes.editProfile:
        page = const EditProfileScreen();
      default:
        return _notFoundRoute(settings);
    }

    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  Route<dynamic> _notFoundRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.explore_off_outlined,
          title: 'This page has wandered off',
          message:
              'Head back and try again — everything else is right where '
              'you left it.',
        ),
      ),
    );
  }
}
