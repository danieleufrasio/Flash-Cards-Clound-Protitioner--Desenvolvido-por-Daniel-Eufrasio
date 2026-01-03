import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart' 
show AndroidFlutterLocalNotificationsPlugin, IOSFlutterLocalNotificationsPlugin;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'flashcards.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initNotifications();
  runApp(const MyApp());
}

Future<void> initNotifications() async {
  tz.initializeTimeZones();
  final notifications = FlutterLocalNotificationsPlugin();
  await notifications.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  ));
  
  final now = tz.TZDateTime.now(tz.local);
  final scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 8, 0);
  await notifications.zonedSchedule(
    0, 'AWS CLF-C02', 'Estude flashcards!',
    now.hour >= 8 ? scheduled.add(const Duration(days: 1)) : scheduled,
    const NotificationDetails(
      android: AndroidNotificationDetails('aws', 'AWS', importance: Importance.high, priority: Priority.high),
      iOS: DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AWS Flashcards',
      theme: ThemeData(primarySwatch: Colors.orange, useMaterial3: true),
      home: const FlashcardHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});
  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  int currentIndex = 0;
  bool isFront = true;

  @override
  void initState() {
    super.initState();
    currentIndex = 0;
    isFront = true;
  }

  @override
  void deactivate() {
    currentIndex = 0;
    isFront = true;
    super.deactivate();
  }

  void flip() => setState(() => isFront = !isFront);
  void next() => setState(() {
    currentIndex = (currentIndex + 1) % flashcards.length;
    isFront = true;
  });
  void prev() => setState(() {
    currentIndex = currentIndex == 0 ? flashcards.length - 1 : currentIndex - 1;
    isFront = true;
  });

  @override
  Widget build(BuildContext context) {
    final card = flashcards[currentIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text('${currentIndex + 1}/${flashcards.length}'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () => setState(() => currentIndex = DateTime.now().millisecondsSinceEpoch % flashcards.length),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: flip,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                color: isFront ? Colors.orange[50] : Colors.orange[800],
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 15,
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isFront ? Icons.help_outline : Icons.check_circle,
                      size: 60,
                      color: isFront ? Colors.orange : Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isFront ? card['front']! : card['back']!,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isFront ? Colors.black87 : Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.orange[50],
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 32, color: Colors.orange),
                onPressed: prev,
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final plugin = FlutterLocalNotificationsPlugin();
                  // Android
                  await plugin
                      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
                      ?.requestNotificationsPermission();
                  // iOS
                  await plugin
                      .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
                      ?.requestPermissions(
                        alert: true,
                        badge: true,
                        sound: true,
                      );
                      
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✅ 8h ativado')),
                    );
                  }
                },
                icon: const Icon(Icons.notifications, size: 18),
                label: const Text('8h'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 32, color: Colors.orange),
                onPressed: next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
