// --- Auth and Profile Screens ---
// --- Auth and Profile Screens ---
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive, overlays: []);
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase initialization failed: $e");
  }
  runApp(MyApp());
}

class ToDoItem {
  String text;
  bool isDone;
  bool isFavorite;
  DateTime? reminderDateTime;
  String? id;
  String? uid;

  ToDoItem(
    this.text, {
    this.isDone = false,
    this.isFavorite = false,
    this.reminderDateTime,
    this.id,
    this.uid,
  });
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<String?> fetchName(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data()?['name'];
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Profile')),
        body: Center(child: Text('No user is logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<String?>(
          future: fetchName(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            final name = snapshot.data ?? 'Unknown';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('👤 Logged in as:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('Name: $name', style: TextStyle(fontSize: 16)),
                Text('Email: ${user.email}', style: TextStyle(fontSize: 16)),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => LoginScreen()),
                      (_) => false,
                    );
                  },
                  child: Text('Sign Out'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


class LoginScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              child: Text('Log In'),
              onPressed: () async {
                try {
                  final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );
                  if (credential.user != null) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => MyHomePage()),
                    );
                  }
                } catch (e) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Login Failed'),
                      content: Text(e.toString()),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
                    ),
                  );
                }
              },
            ),
            TextButton(
              child: Text('Don\'t have an account? Sign Up'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SignupScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SignupScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              child: Text('Sign Up'),
              onPressed: () async {
                try {
                  final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );
                  // Store user data in Firestore
                  await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
                    'name': nameController.text.trim(),
                    'email': emailController.text.trim(),
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => MyHomePage()),
                  );
                } catch (e) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Sign Up Failed'),
                      content: Text(e.toString()),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
                    ),
                  );
                }
              },
            ),
            TextButton(
              child: Text('Already have an account? Log In'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'To-Do List App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Color.fromARGB(255, 243, 225, 240)),
        ),
        home: AuthGate(), // Use this widget to decide which screen to show
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (snapshot.hasData) {
          return MyHomePage(); // User is logged in
        } else {
          return LoginScreen(); // Not logged in
        }
      },
    );
  }
}


class MyAppState extends ChangeNotifier {
  var todolist = <ToDoItem>[];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void fetchTodos() async {
    try {
      String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      // Clear the old list before fetching new data
      todolist.clear();

      var snapshot = await _firestore
          .collection('todos')
          .where('uid', isEqualTo: uid)
          .get();

      todolist = snapshot.docs
          .map((doc) => ToDoItem(
                doc['text'],
                isDone: doc['isDone'],
                isFavorite: doc['isFavorite'],
                id: doc.id,
                uid: doc['uid'],
              ))
          .toList();

      notifyListeners();
    } catch (e) {
      print("Error fetching todos: $e");
    }
  }


  void prioritize(ToDoItem item) async {
    item.isFavorite = !item.isFavorite;
    try {
      var docSnapshot = await _firestore.collection('todos').doc(item.id).get();
      if (docSnapshot.exists) {
        await _firestore.collection('todos').doc(item.id).update({
          'isFavorite': item.isFavorite,
        });

        todolist.remove(item);
        todolist.insert(0, item);
        notifyListeners();
      } else {
        print("Document with ID ${item.id} not found.");
      }
    } catch (e) {
      print("Error prioritizing todo: $e");
    }
  }

  void addToDo(String task, {DateTime? reminder}) async {
    try {
      var docRef = await _firestore.collection('todos').add({
        'text': task,
        'isDone': false,
        'isFavorite': false,
        'uid': FirebaseAuth.instance.currentUser?.uid,
        'reminder': reminder?.toIso8601String(),
      });

      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      todolist.add(ToDoItem(
        task,
        isDone: false,
        isFavorite: false,
        id: docRef.id,
        uid: currentUid,
        reminderDateTime: reminder,
      ));

      notifyListeners();
    } catch (e) {
      print("Error adding todo: $e");
    }
  }
  void _showAddTodoBottomSheet(BuildContext context) {
  final TextEditingController _controller = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 24,
          left: 16,
          right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Task',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(Icons.date_range),
                    label: Text(selectedDate == null
                        ? 'Pick date'
                        : '${selectedDate!.toLocal()}'.split(' ')[0]),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2101),
                      );
                      if (date != null) {
                        selectedDate = date;
                      }
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(Icons.access_time),
                    label: Text(selectedTime == null
                        ? 'Pick time'
                        : selectedTime!.format(context)),
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        selectedTime = time;
                      }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.check),
              label: Text('Save'),
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isNotEmpty) {
                  DateTime? reminder;
                  if (selectedDate != null && selectedTime != null) {
                    reminder = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                      selectedTime!.hour,
                      selectedTime!.minute,
                    );
                  }
                  context.read<MyAppState>().addToDo(text, reminder: reminder);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('To-do created')),
                  );
                }
              },
            ),
            SizedBox(height: 16),
          ],
        ),
      );
    },
  );
}



  void removeToDo(ToDoItem item) async {
    try {
      await _firestore.collection('todos').doc(item.id).delete();
      todolist.remove(item);
      notifyListeners();
    } catch (e) {
      print("Error removing todo: $e");
    }
  }

  void toggleDone(ToDoItem item) async {
    item.isDone = !item.isDone;
    if (item.isDone) {
      item.isFavorite = false;
    }
    try {
      var docSnapshot = await _firestore.collection('todos').doc(item.id).get();
      if (docSnapshot.exists) {
        await _firestore.collection('todos').doc(item.id).update({
          'isDone': item.isDone,
          'isFavorite': item.isFavorite,
        });

        if (item.isDone) {
          todolist.remove(item);
          todolist.add(item);
        }
      } else {
        print("Document not found");
      }
      notifyListeners();
    } catch (e) {
      print("Error updating todo: $e");
    }
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;
  bool isDrawerOpen = false; // Track if the drawer is open

  @override
  void initState() {
    super.initState();
    if (context.read<MyAppState>().todolist.isEmpty) {
      context.read<MyAppState>().fetchTodos();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = GeneratorPage();
      case 1:
        page = ToDoListPage();
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 254, 236, 251),
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Text('To-Do List App'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.person),
            onSelected: (value) async {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              } else if (value == 'logout') {
                await FirebaseAuth.instance.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (_) => false,
                );
              }

            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Text('Profile'),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Log Out'),
              ),
            ],
          ),
        ],
      ),
      drawer: SizedBox(
        width: 200, // Reduced width
        child: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 100, // Reduced height
                child: DrawerHeader(
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, 254, 236, 251),
                  ),
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('My To-Do List', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.home),
                title: Text('Home'),
                selected: selectedIndex == 0,
                onTap: () {
                  setState(() {
                    selectedIndex = 0;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.list),
                title: Text('ToDo List'),
                selected: selectedIndex == 1,
                onTap: () {
                  setState(() {
                    selectedIndex = 1;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
      body: Container(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: page,
      ),
    );
  }
}

class GeneratorPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Coming soon...'),
    );
  }
}

class ToDoListPage extends StatefulWidget {
  @override
  _ToDoListPageState createState() => _ToDoListPageState();
}

class _ToDoListPageState extends State<ToDoListPage> {
  final TextEditingController _todoController = TextEditingController();

  void _showAddTodoDialog() {
    _todoController.clear();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add To-Do'),
          content: TextField(
            controller: _todoController,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Enter your to-do item'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: Text('Save'),
              onPressed: () async {
                final text = _todoController.text.trim();
                if (text.isNotEmpty) {
                  context.read<MyAppState>().addToDo(text);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ To-Do added successfully!'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditTodoDialog(ToDoItem item) {
    _todoController.text = item.text;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit To-Do'),
          content: TextField(
            controller: _todoController,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Update your to-do item'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                _todoController.clear();
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: Text('Update'),
              onPressed: () async {
                final newText = _todoController.text.trim();
                if (newText.isNotEmpty && newText != item.text) {
                  await FirebaseFirestore.instance
                      .collection('todos')
                      .doc(item.id)
                      .update({'text': newText});

                  _todoController.clear();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ To-Do updated!'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.blue,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Center(child: Text('User not logged in.'));

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('todos')
            .where('uid', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return Center(child: Text('No todos yet!'));

          final docs = snapshot.data!.docs;

          List<ToDoItem> todos = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ToDoItem(
              data['text'],
              isDone: data['isDone'],
              isFavorite: data['isFavorite'],
              id: doc.id,
              uid: data['uid'],
            );
          }).toList();

          // ✅ Sort: Favorites on top, then normal, then done
          todos.sort((a, b) {
            if (a.isDone != b.isDone) {
              return a.isDone ? 1 : -1; // done to bottom
            } else if (a.isFavorite != b.isFavorite) {
              return b.isFavorite ? 1 : -1; // favorite to top
            } else {
              return 0;
            }
          });

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
                child: Text(
                  'My todos',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final item = todos[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(item.isDone
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked),
                              color: item.isDone ? Colors.green : null,
                              onPressed: () {
                                context.read<MyAppState>().toggleDone(item);
                              },
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.text,
                                    style: TextStyle(
                                      fontSize: 16,
                                      decoration: item.isDone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  if (item.reminderDateTime != null)
                                    Text(
                                      '⏰ ${item.reminderDateTime}',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey.shade600),
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(item.isFavorite
                                      ? Icons.star
                                      : Icons.star_border),
                                  iconSize: 18,
                                  onPressed: () {
                                    context.read<MyAppState>().prioritize(item);
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.edit_note),
                                  iconSize: 18,
                                  onPressed: () {
                                    _showEditTodoDialog(item);
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.red),
                                  iconSize: 18,
                                  onPressed: () {
                                    context.read<MyAppState>().removeToDo(item);
                                  },
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add),
      ),
    );
  }
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}

Future<void> scheduleNotification(
    int id, String title, DateTime scheduledTime) async {
  final androidPlatformChannelSpecifics = AndroidNotificationDetails(
    'todo_reminders',
    'ToDo Reminders',
    channelDescription: 'Channel for To-Do task reminders',
    importance: Importance.max,
    priority: Priority.high,
  );

  final platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
  );

  await flutterLocalNotificationsPlugin.zonedSchedule(
    id,
    '⏰ Reminder: $title',
    'Don’t forget this task!',
    scheduledTime.toLocal().toUtc().add(Duration(hours: 3)).toLocal().toUtc(),
    platformChannelSpecifics,
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.dateAndTime,
  );
}

class _ToDoListPageState extends State<ToDoListPage> {
  final TextEditingController _todoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initializeNotifications();
  }

  void _showAddTodoDialog() {
    _todoController.clear();
    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 16,
            right: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _todoController,
                decoration: InputDecoration(
                  labelText: 'Task',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.date_range),
                      label: Text(selectedDate == null
                          ? 'Pick date'
                          : '${selectedDate!.toLocal()}'.split(' ')[0]),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (date != null) {
                          setState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.access_time),
                      label: Text(selectedTime == null
                          ? 'Pick time'
                          : selectedTime!.format(context)),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setState(() {
                            selectedTime = time;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                icon: Icon(Icons.check),
                label: Text('Save'),
                onPressed: () {
                  final text = _todoController.text.trim();
                  if (text.isNotEmpty) {
                    DateTime? reminder;
                    if (selectedDate != null && selectedTime != null) {
                      reminder = DateTime(
                        selectedDate!.year,
                        selectedDate!.month,
                        selectedDate!.day,
                        selectedTime!.hour,
                        selectedTime!.minute,
                      );
                    }
                    context.read<MyAppState>().addToDo(text, reminder: reminder);
                    if (reminder != null) {
                      scheduleNotification(
                          DateTime.now().millisecondsSinceEpoch ~/ 1000,
                          text,
                          reminder);
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('To-do created')),
                    );
                  }
                },
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }