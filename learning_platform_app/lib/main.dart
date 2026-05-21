import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/bloc/units/units_bloc.dart';
import 'domain/repositories/units_repository.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/units_management_page.dart';
import 'presentation/bloc/analytics/analytics_bloc.dart';
import 'domain/repositories/analytics_repository.dart';
import 'presentation/bloc/certificates/certificates_bloc.dart';
import 'domain/repositories/certificates_repository.dart';
import 'presentation/bloc/notifications/notifications_bloc.dart';
import 'domain/repositories/notifications_repository.dart';
import 'screens/student_progress_page.dart';
import 'screens/certificates_page.dart';
import 'screens/notifications_page.dart';
import 'screens/admin_create_notification_page.dart';
import 'screens/register_screen.dart';

String _resolveBaseUrl() {
  if (kIsWeb) return 'http://localhost:5000/api/';

  if (defaultTargetPlatform == TargetPlatform.android) {
    // Use 10.0.2.2 for Android Emulator
    // Use your machine's local IP (e.g., http://192.168.1.100:5000/api/) for real devices
    return 'http://10.0.2.2:5000/api/';
  }

  // iOS Simulator, macOS, Windows
  return 'http://localhost:5000/api/';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init(baseUrl: _resolveBaseUrl());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(sl<AuthRepository>())),
        BlocProvider<UnitsBloc>(
          create: (_) => UnitsBloc(sl<UnitsRepository>()),
        ),
        BlocProvider<AnalyticsBloc>(
          create: (_) => AnalyticsBloc(sl<AnalyticsRepository>()),
        ),
        BlocProvider<CertificatesBloc>(
          create: (_) => CertificatesBloc(sl<CertificatesRepository>()),
        ),
        BlocProvider<NotificationsBloc>(
          create: (_) => NotificationsBloc(sl<NotificationsRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Learning Platform',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF4A90E2),
          appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
          cardTheme: CardThemeData(
            elevation: 0,
            margin: const EdgeInsets.all(8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: const Color(0xFFF8F9FB),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: const Color(0xFFF3F5F9),
          ),
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          listTileTheme: const ListTileThemeData(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/admin': (context) => const AdminDashboardScreen(),
          '/units': (context) => const UnitsManagementPage(),
          '/admin-notification': (context) =>
              const AdminCreateNotificationPage(),
          '/progress': (context) => const StudentProgressPage(),
          '/certificates': (context) => const CertificatesPage(),
          '/notifications': (context) => const NotificationsPage(),
          '/register': (context) => const RegisterScreen(),
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
