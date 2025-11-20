import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class UserList extends StatelessWidget {
  final DatabaseReference usersRef;
  final void Function(String id, Map<String, dynamic> user) onEdit;
  final void Function(String id) onDelete;

  const UserList({
    super.key,
    required this.usersRef,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: usersRef.onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Error loading users');
        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
          return const Text('No users found');
        }

        final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
        final users = data.entries.toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final id = users[index].key as String;
            final user = Map<String, dynamic>.from(users[index].value);

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(user['email'] ?? 'No Email'),
                subtitle: Text('Admin: ${user['isAdmin'] == true ? "Yes" : "No"}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => onEdit(id, user),
                      tooltip: 'Edit User',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => onDelete(id),
                      tooltip: 'Delete User',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
