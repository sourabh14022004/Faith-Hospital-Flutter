import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../models/doctor_model.dart';
import '../models/medicine_model.dart';
import '../models/mri_test_model.dart';
import '../screens/account/about_screen.dart';
import '../screens/account/edit_profile_screen.dart';
import '../screens/account/helpdesk_screen.dart';
import '../screens/account/settings_screen.dart';
import '../screens/appointments/doctors_screen.dart';
import '../screens/events/events_screen.dart';
import '../screens/home/add_prescription_screen.dart';
import '../screens/home/ambulance_screen.dart';
import '../screens/home/cart_screen.dart';
import '../screens/home/checkout_screen.dart';
import '../screens/home/facilities_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/medicines_screen.dart';
import '../screens/home/mri_checkout_screen.dart';
import '../screens/home/mri_tests_screen.dart';
import '../screens/home/notices_screen.dart';
import '../screens/home/prescriptions_screen.dart';
import '../screens/home/product_details_screen.dart';
import '../screens/home/profile_screen.dart';
import '../screens/home/visiting_consultants_screen.dart';
import '../screens/orders/orders_screen.dart';
import 'app_router.dart';

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({super.key});

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen> {
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );
  final Set<int> _initializedTabs = {0};

  Route<dynamic> _buildTabRoute(RouteSettings settings, Widget rootScreen) {
    final name = settings.name;
    final args = settings.arguments;
    Widget page;
    switch (name) {
      case AppRoutes.home:
        page = const HomeScreen();
        break;
      case AppRoutes.ambulance:
        page = const AmbulanceScreen();
        break;
      case AppRoutes.notices:
        page = const NoticesScreen();
        break;
      case AppRoutes.profile:
        page = const ProfileScreen();
        break;
      case AppRoutes.facilities:
        page = const FacilitiesScreen();
        break;
      case AppRoutes.prescriptions:
        page = const PrescriptionsScreen();
        break;
      case AppRoutes.addPrescription:
        page = const AddPrescriptionScreen();
        break;
      case AppRoutes.medicines:
        page = const MedicinesScreen();
        break;
      case AppRoutes.productDetails:
        page = ProductDetailsScreen(medicine: args as MedicineModel);
        break;
      case AppRoutes.cart:
        page = const CartScreen();
        break;
      case AppRoutes.visitingConsultants:
        page = const VisitingConsultantsScreen();
        break;
      case AppRoutes.checkout:
        final map = args as Map<String, dynamic>;
        page = CheckoutScreen(
          doctor: map['doctor'] as DoctorModel,
          amountInPaise: map['amount'] as int,
        );
        break;
      case AppRoutes.mriTests:
        page = const MriTestsScreen();
        break;
      case AppRoutes.mriCheckout:
        final map = args as Map<String, dynamic>;
        page = MriCheckoutScreen(
          test: map['item'] as MriTestModel,
          amountInPaise: map['amount'] as int,
        );
        break;
      case AppRoutes.viewOrders:
        page = const OrdersScreen();
        break;
      case AppRoutes.doctors:
        page = const DoctorsScreen();
        break;
      case AppRoutes.viewEvents:
        page = const EventsScreen();
        break;
      case AppRoutes.settings:
        page = const SettingsScreen();
        break;
      case AppRoutes.helpdesk:
        page = const HelpdeskScreen();
        break;
      case AppRoutes.editProfile:
        page = const EditProfileScreen();
        break;
      case AppRoutes.about:
        page = const AboutScreen();
        break;
      default:
        page = rootScreen;
        break;
    }
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = context.watch<TabsController>();
    final currentIndex = tabs.currentIndex;
    _initializedTabs.add(currentIndex);

    const tabRoots = <Widget>[
      HomeScreen(),
      OrdersScreen(),
      DoctorsScreen(),
      EventsScreen(),
      SettingsScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _navKeys[currentIndex].currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else if (currentIndex != 0) {
          tabs.switchTab(0);
        } else {
          // On Dashboard root: allow normal Android back exit
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: List.generate(5, (i) {
            if (!_initializedTabs.contains(i)) {
              return const SizedBox.shrink();
            }
            return Navigator(
              key: _navKeys[i],
              onGenerateRoute: (settings) =>
                  _buildTabRoute(settings, tabRoots[i]),
            );
          }),
        ),
        bottomNavigationBar: Container(
          height: 65 + MediaQuery.of(context).padding.bottom,
          padding: EdgeInsets.only(
            top: 7,
            bottom: MediaQuery.of(context).padding.bottom + 6,
            left: 10,
            right: 10,
          ),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: Color(0x38000000),
                blurRadius: 3,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TabItem(
                active: currentIndex == 0,
                activeAsset: 'assets/images/home.png',
                inactiveAsset: 'assets/images/home_white.png',
                onTap: () => _handleTabTap(tabs, 0),
              ),
              _TabItem(
                active: currentIndex == 1,
                activeAsset: 'assets/images/document.png',
                inactiveAsset: 'assets/images/document_white.png',
                onTap: () => _handleTabTap(tabs, 1),
              ),
              _TabItem(
                active: currentIndex == 2,
                activeAsset: 'assets/images/create.png',
                inactiveAsset: 'assets/images/create_white.png',
                onTap: () => _handleTabTap(tabs, 2),
              ),
              _TabItem(
                active: currentIndex == 3,
                activeAsset: 'assets/images/event_blue.png',
                inactiveAsset: 'assets/images/event.png',
                onTap: () => _handleTabTap(tabs, 3),
              ),
              _TabItem(
                active: currentIndex == 4,
                activeAsset: 'assets/images/user_blue.png',
                inactiveAsset: 'assets/images/user_white.png',
                onTap: () => _handleTabTap(tabs, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTabTap(TabsController tabs, int idx) {
    if (tabs.currentIndex == idx) {
      _navKeys[idx].currentState?.popUntil((route) => route.isFirst);
    } else {
      tabs.switchTab(idx);
    }
  }
}

class _TabItem extends StatelessWidget {
  final bool active;
  final String activeAsset;
  final String inactiveAsset;
  final VoidCallback onTap;

  const _TabItem({
    required this.active,
    required this.activeAsset,
    required this.inactiveAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(
              active ? activeAsset : inactiveAsset,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
