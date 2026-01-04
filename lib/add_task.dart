import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddTaskPage extends StatefulWidget {
  final DocumentSnapshot? doc;
  const AddTaskPage({super.key, this.doc});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final subject = TextEditingController();
  final topic = TextEditingController();
  final dayName = TextEditingController();
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.doc != null) {
      subject.text = widget.doc!['subject'];
      topic.text = widget.doc!['topic'];
      dayName.text = widget.doc!['day'];
      date = (widget.doc!['date'] as Timestamp).toDate();
    }
  }

  void saveTask() {
    final data = {
      'subject': subject.text.trim(),
      'topic': topic.text.trim(),
      'day': dayName.text.trim(),
      'date': date,
    };

    final ref = FirebaseFirestore.instance.collection('tasks');
    widget.doc == null
        ? ref.add(data)
        : widget.doc!.reference.update(data);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doc == null ? "Add Task" : "Edit Task"),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 500 : double.infinity,
                ),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🔹 Subject
                        TextField(
                          controller: subject,
                          decoration: const InputDecoration(
                            labelText: "Subject",
                            prefixIcon: Icon(Icons.book),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          controller: topic,
                          decoration: const InputDecoration(
                            labelText: "Topic",
                            prefixIcon: Icon(Icons.topic),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),


                        TextField(
                          controller: dayName,
                          decoration: const InputDecoration(
                            labelText: "Day (Sunday, Monday...)",
                            prefixIcon: Icon(Icons.calendar_view_day),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),


                        InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2023),
                              lastDate: DateTime(2035),
                              initialDate: date,
                            );
                            if (d != null) setState(() => date = d);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today),
                                const SizedBox(width: 12),
                                Text(
                                  DateFormat.yMMMd().format(date),
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),


                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.save),
                            label: const Text("Save Task"),
                            onPressed: saveTask,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
