import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'add_task.dart';

class FieldPage extends StatefulWidget {
  final DocumentSnapshot fieldDoc;
  const FieldPage({super.key, required this.fieldDoc});

  @override
  State<FieldPage> createState() => _FieldPageState();
}

class _FieldPageState extends State<FieldPage> {
  LinearGradient get mainGradient => const LinearGradient(
    colors: [
      Color(0xFFB721FF),
      Color(0xFF8A2BE2),
      Color(0xFF5F2C82),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  Widget build(BuildContext context) {
    final tasksRef =
    widget.fieldDoc.reference.collection('tasks').orderBy('date');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.fieldDoc['name'],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: mainGradient),
        ),
        actions: [
          PopupMenuButton<String>(
            iconColor: Colors.white,
            onSelected: (v) {
              if (v == 'rename') _renameField();
              if (v == 'delete') _deleteField();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'rename',
                child: Text("Rename Field"),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  "Delete Field",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),

      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: mainGradient,
          shape: BoxShape.circle,
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AddTaskPage(fieldRef: widget.fieldDoc.reference),
              ),
            );
          },
        ),
      ),

      body: StreamBuilder(
        stream: tasksRef.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snap.data!.docs;

          if (tasks.isEmpty) {
            return const Center(
              child: Text("No tasks yet"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, i) {
              final t = tasks[i];
              final date = DateFormat.yMMMd()
                  .format((t['date'] as Timestamp).toDate());

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _card(
                  child: ListTile(
                    title: Text(
                      t['subject'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text("${t['day']} • $date"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openTaskDetails(t),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openTaskDetails(DocumentSnapshot t) {
    final date =
    DateFormat.yMMMd().format((t['date'] as Timestamp).toDate());

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: _card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                children: [
                  Text(
                    t['subject'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _row("Topic", t['topic']),
                  _row("Day", t['day']),
                  _row("Date", date),

                  if (t['link'] != "")
                    ListTile(
                      leading: const Icon(Icons.copy),
                      title: const Text("Copy Reference Link"),
                      subtitle: Text(
                        t['link'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(text: t['link']),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Link copied"),
                          ),
                        );
                      },
                    ),

                  const Divider(),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Edit"),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddTaskPage(
                                fieldRef: widget.fieldDoc.reference,
                                taskDoc: t,
                              ),
                            ),
                          );
                        },
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        icon: const Icon(Icons.delete),
                        label: const Text("Delete"),
                        onPressed: () async {
                          await t.reference.delete();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(String l, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text("$l: ",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }

  void _renameField() {
    final c = TextEditingController(text: widget.fieldDoc['name']);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Rename Field",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(controller: c),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (c.text.trim().isEmpty) return;
                    await widget.fieldDoc.reference
                        .update({'name': c.text.trim()});
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteField() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Field"),
        content:
        const Text("This field and all its tasks will be deleted."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style:
            ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              final tasks = await widget.fieldDoc.reference
                  .collection('tasks')
                  .get();
              for (final d in tasks.docs) {
                await d.reference.delete();
              }
              await widget.fieldDoc.reference.delete();
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
