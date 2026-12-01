import 'package:faith_hospital_app/models/cart_item.dart';
import 'package:faith_hospital_app/models/user_model.dart';
import 'package:faith_hospital_app/navigation/app_router.dart';
import 'package:faith_hospital_app/screens/account/about_screen.dart';
import 'package:faith_hospital_app/screens/auth/app_intro_screen.dart';
import 'package:faith_hospital_app/screens/auth/login_screen.dart';
import 'package:faith_hospital_app/screens/auth/splash_screen.dart';
import 'package:faith_hospital_app/screens/home/ambulance_screen.dart';
import 'package:faith_hospital_app/screens/home/cart_screen.dart';
import 'package:faith_hospital_app/screens/home/facilities_screen.dart';
import 'package:faith_hospital_app/screens/home/mri_tests_screen.dart';
import 'package:faith_hospital_app/services/auth_provider.dart';
import 'package:faith_hospital_app/services/cart_provider.dart';
import 'package:faith_hospital_app/widgets/user_greeting_banner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithProviders(Widget child) {
  final auth = AuthProvider();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(auth)),
      ChangeNotifierProvider<TabsController>(create: (_) => TabsController()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AppIntroScreen displays Get Started, Register, and Skip Login',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const AppIntroScreen()));
    expect(find.text('Skip Login'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('LoginScreen shows validation messages when submitted empty',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Should not be empty'), findsNWidgets(2));
  });

  testWidgets('MriTestsScreen filters scans by category and search text',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const MriTestsScreen()));
    expect(find.text('MRI Brain'), findsOneWidget);

    await tester.tap(find.text('Spine'));
    await tester.pump();
    expect(find.text('MRI Cervical Spine'), findsOneWidget);
    expect(find.text('MRI Brain'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Prostate');
    await tester.pump();
    expect(find.text('MRI Prostate'), findsOneWidget);
  });

  testWidgets('FacilitiesScreen switches between 3 tabs', (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const FacilitiesScreen()));
    expect(find.text('Advanced Diagnostic Equipment'), findsOneWidget);

    await tester.tap(find.text('Hospital Departments'));
    await tester.pump();
    expect(find.text('Medical Departments'), findsOneWidget);

    await tester.tap(find.text('General Amenities'));
    await tester.pump();
    expect(find.text('Hospital Amenities'), findsOneWidget);
  });

  testWidgets('AmbulanceScreen shows Emergency Helpline and 8731819727',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const AmbulanceScreen()));
    expect(find.text('Emergency Helpline'), findsOneWidget);
    expect(find.text('Reception / Helpdesk'), findsOneWidget);
    expect(find.text('8731819727'), findsNWidgets(2));
  });

  testWidgets('AboutScreen shows Founders story and Open Website button',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const AboutScreen()));
    expect(
      find.text('The Founders of Faith Hospital & Institute of Medical Sciences'),
      findsOneWidget,
    );
    expect(find.text('Open Website '), findsOneWidget);
  });

  testWidgets('UserGreetingBanner displays Hey name and Welcome back',
      (tester) async {
    final user = UserModel.guest().copyWith(fullName: 'Abdul haji');
    await tester.pumpWidget(
      _wrapWithProviders(Scaffold(body: UserGreetingBanner(user: user))),
    );
    expect(find.text('Hey, '), findsOneWidget);
    expect(find.text('Abdul haji'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('CartScreen renders multiple items without duplicate key error',
      (tester) async {
    final auth = AuthProvider();
    final cartItems = [
      const CartItem(
        docID: 'd1',
        id: '',
        medicine: 'Item One',
        brand: 'Brand A',
        category: 'Cat',
        subCategory: 'Sub',
        size: '10s',
        price: 50,
        mrp: 60,
        qty: 1,
        photo: '',
        isPrescription: false,
        availableQty: 10,
      ),
      const CartItem(
        docID: 'd2',
        id: '',
        medicine: 'Item Two',
        brand: 'Brand B',
        category: 'Cat',
        subCategory: 'Sub',
        size: '10s',
        price: 70,
        mrp: 80,
        qty: 1,
        photo: '',
        isPrescription: false,
        availableQty: 10,
      ),
    ];
    await auth.setUser(UserModel.guest().copyWith(cart: cartItems));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(auth)),
          ChangeNotifierProvider<TabsController>(create: (_) => TabsController()),
        ],
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    expect(find.text('Item One'), findsOneWidget);
    expect(find.text('Item Two'), findsOneWidget);
  });

  testWidgets('SplashScreen navigates to AppIntro when no user is stored',
      (tester) async {
    final auth = AuthProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(auth)),
          ChangeNotifierProvider<TabsController>(create: (_) => TabsController()),
        ],
        child: MaterialApp(
          initialRoute: AppRoutes.splash,
          routes: {
            AppRoutes.splash: (_) => const SplashScreen(),
            AppRoutes.appIntro: (_) => const AppIntroScreen(),
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });
}
