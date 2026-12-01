import 'package:flutter/foundation.dart';

class AppRoutes {
  AppRoutes._();

  // Root stack
  static const String splash = 'Splash';
  static const String appIntro = 'App Intro';
  static const String login = 'Login';
  static const String register = 'Register';
  static const String forgotPassword = 'Forgot Password';
  static const String tabs = 'Tabs';

  // Tab routes (matching 07_Navigation.txt exact route names)
  static const String home = 'Home';
  static const String ambulance = 'Ambulance';
  static const String notices = 'Notices';
  static const String profile = 'Profile';
  static const String facilities = 'Facilites'; // Exact spelling from APK
  static const String prescriptions = 'Prescriptions';
  static const String addPrescription = 'Add Prescription';
  static const String medicines = 'Medicines';
  static const String productDetails = 'Product Details';
  static const String cart = 'Cart';
  static const String visitingConsultants = 'Visiting Consultants';
  static const String checkout = 'Checkout';
  static const String mriTests = 'MRI Tests';
  static const String mriCheckout = 'MRI Checkout';
  static const String viewEvents = 'View Events';
  static const String doctors = 'Doctors';
  static const String viewOrders = 'View Orders';
  static const String settings = 'Settings';
  static const String helpdesk = 'Helpdesk';
  static const String editProfile = 'Edit Profile';
  static const String about = 'About';
}

/// Controls active tab index and allows cross-tab navigation (e.g. Cart/Checkout -> Orders).
class TabsController extends ChangeNotifier {
  int _currentIndex = 0;
  int _ordersInitialTab = 0; // 0 = Appointments, 1 = Medicine Orders

  int get currentIndex => _currentIndex;
  int get ordersInitialTab => _ordersInitialTab;

  void switchTab(int index, {int? ordersTab}) {
    if (ordersTab != null) {
      _ordersInitialTab = ordersTab;
    }
    _currentIndex = index.clamp(0, 4);
    notifyListeners();
  }
}
