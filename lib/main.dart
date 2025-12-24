import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final TextEditingController namaController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController hpController = TextEditingController();

  // CREATE
  Future<void> simpanData() async {
    await firestore.collection('pengguna').add({
      'nama': namaController.text,
      'alamat': alamatController.text,
      'hp': hpController.text,
    });

    namaController.clear();
    alamatController.clear();
    hpController.clear();
  }

  // UPDATE
  Future<void> updateData(String id) async {
    await firestore.collection('pengguna').doc(id).update({
      'nama': 'Nama Updated',
    });
  }

  // DELETE
  Future<void> hapusData(String id) async {
    await firestore.collection('pengguna').doc(id).delete();
  }

  @override
  void initState() {
    super.initState();

    FirebaseApp app = Firebase.app();
    debugPrint('Berhasil konek Firebase: ${app.options.projectId}');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('CRUD Firebase Firestore')),
        body: Column(
          children: [

            // FORM INPUT (CREATE)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(labelText: 'Nama'),
                  ),
                  TextField(
                    controller: alamatController,
                    decoration: const InputDecoration(labelText: 'Alamat'),
                  ),
                  TextField(
                    controller: hpController,
                    decoration: const InputDecoration(labelText: 'No HP'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: simpanData,
                    child: const Text('Simpan Data'),
                  ),
                ],
              ),
            ),

            const Divider(),

            // READ
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore.collection('pengguna').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          title: Text(docs[index]['nama']),
                          subtitle: Row(
                            children: [
                              Text(docs[index]['alamat']),
                              const SizedBox(width: 10),
                              Text(docs[index]['hp']),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              // UPDATE
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => updateData(docs[index].id),
                              ),

                              // DELETE
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => hapusData(docs[index].id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
