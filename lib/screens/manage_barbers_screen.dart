import 'package:flutter/material.dart';
import 'booking_data.dart';

class ManageBarbersScreen extends StatelessWidget {
  const ManageBarbersScreen({super.key});

  // Edit barber
  Future<void> editBarber(
      BuildContext context,
      String id,
      String name,
      String experience,
      ) async {
    String years = experience.split(' ').first;
    final formKey = GlobalKey<FormState>();

    var result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Barber'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                decoration: InputDecoration(labelText: 'Name'),
                onChanged: (value) {
                  name = value;
                },
                validator: (value) {
                  if (name.trim().isEmpty) {
                    return 'Enter name';
                  }
                  return null;
                },
              ),

              TextFormField(
                initialValue: years,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Experience'),
                onChanged: (value) {
                  years = value;
                },
                validator: (value) {
                  var number = int.tryParse(years);

                  if (number == null || number < 0) {
                    return 'Enter valid years';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              var form = formKey.currentState;

              if (form != null && form.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );

    if (result != true || !context.mounted) return;

    try {
      await db.collection('barbers').doc(id).update({
        'name': name.trim(),
        'experience': '$years Years Experience',
      });
    } catch (e) {
      if (context.mounted) {
        showMessage(context, 'Unable to update barber');
      }
    }
  }

  // Remove or restore barber
  Future<void> changeActive(
      BuildContext context,
      String id,
      bool active,
      ) async {
    String action = 'Remove';

    if (!active) {
      action = 'Restore';
    }

    bool result = await confirm(
      context,
      '$action Barber',
      'Do you want to $action this barber?',
    );

    if (!result || !context.mounted) return;

    try {
      await db.collection('barbers').doc(id).update({
        'active': !active,
      });
    } catch (e) {
      if (context.mounted) {
        showMessage(context, 'Unable to update barber');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Barbers')),
      body: StreamBuilder(
        stream: db.collection('barbers').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load barbers'));
          }

          var data = snapshot.data;

          if (data == null) {
            return Center(child: CircularProgressIndicator());
          }

          if (data.docs.isEmpty) {
            return Center(child: Text('No barbers found'));
          }

          return ListView.builder(
            itemCount: data.docs.length,
            itemBuilder: (context, index) {
              var doc = data.docs[index];
              var barber = doc.data();

              bool active = barber['active'] != false;
              String status = 'Active';

              if (!active) {
                status = 'Inactive';
              }

              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(barber['image']),
                  ),
                  title: Text(barber['name']),
                  subtitle: Text(
                    '${barber['experience']}\n$status',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          editBarber(
                            context,
                            doc.id,
                            barber['name'],
                            barber['experience'],
                          );
                        },
                      ),

                      if (active)
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            changeActive(context, doc.id, active);
                          },
                        ),

                      if (!active)
                        IconButton(
                          icon: Icon(Icons.restore),
                          onPressed: () {
                            changeActive(context, doc.id, active);
                          },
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