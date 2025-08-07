import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:daily_capture/screens/calendar_screen.dart';
import 'package:daily_capture/helpers/notification_helper.dart';
import 'package:daily_capture/helpers/db_helper.dart'; // Import for DB initialization

void main() async {
  // Ensure Flutter widgets are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications
  await NotificationHelper.initNotifications();

  // Initialize the database
  await DbHelper.initDb();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DailyCapture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // Define a custom color scheme for a modern look
       colorScheme: ColorScheme.fromSwatch(
  primarySwatch: Colors.blue,
  brightness: Brightness.light,
).copyWith(
  secondary: Colors.deepPurpleAccent, // This works for older versions
  // For Flutter 3.7+, use 'secondary' or 'secondaryContainer' as needed
),
        // Use Google Fonts for a beautiful and modern typography
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0), // Rounded corners for FAB
          ),
        ),
        cardTheme: const CardThemeData(
  color: Colors.white,
  elevation: 4,
  margin: EdgeInsets.all(8),
),

        // Apply rounded corners to buttons and other interactive elements
        buttonTheme: ButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        // General rounded corners for all elements
        scaffoldBackgroundColor: Colors.grey[50], // Light background
      ),
      home: const CalendarScreen(),
    );
  }
}
