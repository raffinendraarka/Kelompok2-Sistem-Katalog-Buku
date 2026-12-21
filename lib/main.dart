import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase berhasil diinisialisasi');
  } catch (e) {
    debugPrint('Firebase GAGAL diinisialisasi: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Buku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TesFirestorePage(),
    );
  }
}

class TesFirestorePage extends StatefulWidget {
  const TesFirestorePage({super.key});

  @override
  State<TesFirestorePage> createState() => _TesFirestorePageState();
}

class _TesFirestorePageState extends State<TesFirestorePage> {
  String _status = 'Belum ada tes. Tekan tombol di bawah.';
  bool _loading = false;

  Future<void> _tesKirim() async {
    setState(() {
      _loading = true;
      _status = 'Mengirim data...';
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('peminjaman')
          .add({
        'tes': 'koneksi berhasil',
        'waktu': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));

      debugPrint('BERHASIL, id dokumen: ${doc.id}');
      setState(() => _status = 'BERHASIL. ID dokumen: ${doc.id}');
    } catch (e) {
      debugPrint('GAGAL: $e');
      setState(() => _status = 'GAGAL:\n$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Buku')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: _loading ? null : _tesKirim,
                child: const Text('Tes Firestore'),
              ),
              const SizedBox(height: 24),
              if (_loading) const CircularProgressIndicator(),
              const SizedBox(height: 16),
              SelectableText(_status, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}