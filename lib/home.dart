import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'field_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final search = TextEditingController();

  LinearGradient get mainGradient => const LinearGradient(
    colors: [
      Color(0xFFB721FF),
      Color(0xFF8A2BE2),
      Color(0xFF5F2C82),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final r = Random();
    return List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<void> _searchByCode() async {
    final code = search.text.trim().toUpperCase();
    if (code.isEmpty) return;

    try {
      final q = await FirebaseFirestore.instance
          .collection('fields')
          .where('fieldCode', isEqualTo: code)
          .limit(1)
          .get();

      if (q.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No field found")),
        );
        return;
      }

      final fieldId = q.docs.first.id;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('my_fields')
          .doc(fieldId)
          .set({'added': true});

      search.clear();

      if (mounted) setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Field added to your home")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> _createField() async {
    final c = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Create Field",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: c,
                  decoration: const InputDecoration(
                    labelText: "Field Name",
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: mainGradient,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        if (c.text.trim().isEmpty) return;

                        final ref = await FirebaseFirestore.instance
                            .collection('fields')
                            .add({
                          'name': c.text.trim(),
                          'ownerId': uid,
                          'fieldCode': _generateCode(),
                          'createdAt': Timestamp.now(),
                        });

                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            .collection('my_fields')
                            .doc(ref.id)
                            .set({'added': true});

                        Navigator.pop(dialogContext);
                      },
                      child: const Text("Create"),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final myFieldsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('my_fields');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: search,
                decoration: InputDecoration(
                  hintText: "Enter field code",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: _searchByCode,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onSubmitted: (_) => _searchByCode(),
              ),
            ),

            Expanded(
              child: StreamBuilder(
                stream: myFieldsRef.snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final ids =
                  snap.data!.docs.map((d) => d.id).toList();

                  if (ids.isEmpty) {
                    return const Center(child: Text("No fields yet"));
                  }

                  return StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection('fields')
                        .where(FieldPath.documentId, whereIn: ids)
                        .snapshots(),
                    builder: (context, fsnap) {
                      if (!fsnap.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: fsnap.data!.docs.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemBuilder: (context, i) {
                          final d = fsnap.data!.docs[i];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FieldPage(fieldDoc: d),
                                ),
                              );
                            },
                            child: _fieldCard(
                              d['name'],
                              d['fieldCode'],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _bottomButton(
                      icon: Icons.add,
                      label: "Create",
                      onTap: _createField,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _bottomButton(
                      icon: Icons.person,
                      label: "Profile",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfilePage(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldCard(String name, String code) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              code,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: mainGradient,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
