import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة المنتجات',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const ProductListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> _setStatus(String id, String status) {
    return _db.collection('products').doc(id).update({'status': status});
  }

  Future<void> _addProduct(BuildContext ctx) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('إضافة منتج جديد'),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(hintText: 'اسم المنتج'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('إضافة')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await _db.collection('products').add({'name': result, 'status': 'موجود'});
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsStream = _db.collection('products').orderBy('name').snapshots();
    final outOfStockStream = _db.collection('products').where('status', isEqualTo: 'نفذ').snapshots();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إدارة المنتجات')),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _addProduct(context),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: productsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: Text('لا توجد بيانات'));
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('أضف أول منتج من الزر +'));
                  }
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final d = docs[i];
                      final id = d.id;
                      final name = (d['name'] ?? '') as String;
                      final status = (d['status'] ?? 'موجود') as String;
                      return ListTile(
                        title: Text(name),
                        subtitle: Text(status),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (status != 'قارب على النفاذ')
                              TextButton(
                                onPressed: () => _setStatus(id, 'قارب على النفاذ'),
                                child: const Text('قارب على النفاذ'),
                              ),
                            if (status != 'نفذ')
                              ElevatedButton(
                                onPressed: () => _setStatus(id, 'نفذ'),
                                child: const Text('نفذ'),
                              ),
                            if (status != 'موجود')
                              OutlinedButton(
                                onPressed: () => _setStatus(id, 'موجود'),
                                child: const Text('تم جلبها'),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(thickness: 2),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('المنتجات الناقصة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: outOfStockStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('لا توجد منتجات ناقصة'));
                  }
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final d = docs[i];
                      final id = d.id;
                      final name = (d['name'] ?? '') as String;
                      return ListTile(
                        title: Text(name),
                        trailing: ElevatedButton(
                          onPressed: () => _setStatus(id, 'موجود'),
                          child: const Text('تم جلبها'),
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

