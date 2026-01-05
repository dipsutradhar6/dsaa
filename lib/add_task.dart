import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddTaskPage extends StatefulWidget {
  final DocumentReference fieldRef;
  final DocumentSnapshot? taskDoc;

  const AddTaskPage({
    super.key,
    required this.fieldRef,
    this.taskDoc,
  });

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final subject = TextEditingController();
  final topic = TextEditingController();
  final day = TextEditingController();
  final link = TextEditingController();

  DateTime date = DateTime.now();

  static const bgColor = Color(0xFF4A148C);

  @override
  void initState() {
    super.initState();

    if (widget.taskDoc != null) {
      subject.text = widget.taskDoc!['subject'] ?? '';
      topic.text = widget.taskDoc!['topic'] ?? '';
      day.text = widget.taskDoc!['day'] ?? '';
      link.text = widget.taskDoc!['link'] ?? '';
      date = (widget.taskDoc!['date'] as Timestamp).toDate();
    }
  }

  Future<void> saveTask() async {
    if (subject.text.trim().isEmpty ||
        topic.text.trim().isEmpty ||
        day.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final data = {
      'subject': subject.text.trim(),
      'topic': topic.text.trim(),
      'day': day.text.trim(),
      'link': link.text.trim(),
      'date': Timestamp.fromDate(date),

      // 🔥 REQUIRED FOR RULES
      'createdBy': widget.taskDoc == null
          ? uid
          : widget.taskDoc!['createdBy'],

      if (widget.taskDoc == null)
        'createdAt': Timestamp.now(),
    };

    if (widget.taskDoc == null) {
      await widget.fieldRef.collection('tasks').add(data);
    } else {
      await widget.taskDoc!.reference.update(data);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(widget.taskDoc == null ? "Add Task" : "Edit Task"),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _loginStyleCard(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(subject, "Subject", Icons.book),
                  const SizedBox(height: 14),

                  _field(topic, "Topic", Icons.topic),
                  const SizedBox(height: 14),

                  _field(
                    day,
                    "Day (Sunday, Monday...)",
                    Icons.calendar_today,
                  ),
                  const SizedBox(height: 14),

                  _field(
                    link,
                    "Reference Link (Drive / URL)",
                    Icons.link,
                  ),
                  const SizedBox(height: 16),

                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2023),
                        lastDate: DateTime(2035),
                        initialDate: date,
                      );
                      if (picked != null) {
                        setState(() => date = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range),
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
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginStyleCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _field(
      TextEditingController controller,
      String label,
      IconData icon,
      ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
