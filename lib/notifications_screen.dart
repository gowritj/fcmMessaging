import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  // Clear all notifications
  void clearAll() async {
    final collection =
        FirebaseFirestore.instance.collection('notifications');
    final snapshots = await collection.get();

    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: clearAll,
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }
return ListView.builder(
  itemCount: docs.length,
  itemBuilder: (context, index) {
    final data = docs[index].data() as Map<String, dynamic>;

  
    final Timestamp ts = data['timestamp'];
    final DateTime dateTime = ts.toDate();

    return Dismissible(
      key: Key(docs[index].id),
      onDismissed: (_) => docs[index].reference.delete(),
      child: ListTile(
        title: Text(data['title']),
        subtitle: Text(data['body']),
        trailing: Text(
          "${dateTime.day}/${dateTime.month}/${dateTime.year}\n"
          "${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}",
          textAlign: TextAlign.right,
        ),
      ),
    );
  },
);

          
        },
      ),
    );
  }
}

class DateFormat {
  final String pattern;
  DateFormat(this.pattern);

  String format(DateTime dateTime) {
    // Simple implementation for demonstration purposes
    return "${dateTime.day.toString().padLeft(2, '0')}/"
        "${dateTime.month.toString().padLeft(2, '0')}/"
        "${dateTime.year} "
        "${dateTime.hour.toString().padLeft(2, '0')}:"
        "${dateTime.minute.toString().padLeft(2, '0')}";
  }
}
