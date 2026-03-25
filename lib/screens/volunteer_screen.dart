import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VolunteerScreen extends StatelessWidget {
  final String volunteerName;

  VolunteerScreen({required this.volunteerName});

  void updateStatus(String id, String status) {
    FirebaseFirestore.instance.collection('donations').doc(id).update({
      'status': status,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Volunteer: $volunteerName"),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .where('volunteer', isEqualTo: volunteerName)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              var d = data[index];

              return Card(
                child: ListTile(
                  title: Text(d['foodName']),
                  subtitle: Text("Status: ${d['status']}"),
                  trailing: Column(
                    children: [
                      if (d['status'] == 'accepted')
                        ElevatedButton(
                          onPressed: () =>
                              updateStatus(d.id, 'picked'),
                          child: Text("Picked"),
                        ),
                      if (d['status'] == 'picked')
                        ElevatedButton(
                          onPressed: () =>
                              updateStatus(d.id, 'delivered'),
                          child: Text("Delivered"),
                        ),
                    ],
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