import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DatabaseHelper dbHelper = DatabaseHelper();

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  List users = [];

  int? selectedId;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() async {
    final data = await dbHelper.getUsers();
    setState(() {
      users = data;
    });
  }

  // INSERT
  void addUser() async {
    if (nameController.text.isEmpty || emailController.text.isEmpty) return;

    await dbHelper.insertUser(
      nameController.text,
      emailController.text,
    );

    nameController.clear();
    emailController.clear();

    loadUsers();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("User Added")),
    );
  }

  // UPDATE (NO ID INPUT)
  void updateUser() async {
    await dbHelper.updateUser(
      selectedId!,
      nameController.text,
      emailController.text,
    );

    nameController.clear();
    emailController.clear();

    setState(() {
      isEditing = false;
      selectedId = null;
    });

    loadUsers();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("User Updated")),
    );
  }

  // DELETE
  void deleteUser(int id) async {
    await dbHelper.deleteUser(id);
    loadUsers();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("User Deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("SQLite CRUD App"),
        centerTitle: true,
      ),

      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [

            // INPUT BOXES
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            // BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 45),
              ),
              onPressed: () {
                if (isEditing) {
                  updateUser();
                } else {
                  addUser();
                }
              },
              child: Text(isEditing ? "Update User" : "Add User"),
            ),

            SizedBox(height: 20),

            // LIST
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  return Card(
                    elevation: 4,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(users[index]['id'].toString()),
                      ),

                      title: Text(
                        users[index]['name'],
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      subtitle: Text(users[index]['email']),

                      // TAP TO EDIT
                      onTap: () {
                        setState(() {
                          selectedId = users[index]['id'];
                          nameController.text = users[index]['name'];
                          emailController.text = users[index]['email'];
                          isEditing = true;
                        });
                      },

                      // DELETE
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          deleteUser(users[index]['id']);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}