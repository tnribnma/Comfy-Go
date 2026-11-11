import '../../data/models/activity.dart';
import '../../data/models/destination.dart';
import '../../data/models/expense.dart';
import '../../data/models/trip.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static const String destinationSearch = '/destinations/search';
  static const String destinationDetails = '/destinations/details';
  static const String tripForm = '/trips/form';
  static const String tripDetails = '/trips/details';
  static const String activityForm = '/trips/activity';
  static const String expenseForm = '/trips/expense';
  static const String savedPlaces = '/saved';

  static const String editProfile = '/profile/edit';
}

class DestinationDetailsArgs {
  const DestinationDetailsArgs(this.destination);

  final Destination destination;
}

class TripFormArgs {
  const TripFormArgs({this.trip, this.prefillDestination});

  final Trip? trip;
  final Destination? prefillDestination;
}

class TripDetailsArgs {
  const TripDetailsArgs({required this.tripId});

  final String tripId;
}

class ActivityFormArgs {
  const ActivityFormArgs({required this.tripId, this.activity});

  final String tripId;
  final Activity? activity;
}

class ExpenseFormArgs {
  const ExpenseFormArgs({required this.tripId, this.expense});

  final String tripId;
  final Expense? expense;
}
