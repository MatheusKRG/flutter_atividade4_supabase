import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProdutosPage extends StatefulWidget {
  const ProdutosPage({super.key});

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> usuarios = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsuarios();
  }

  Future<void> _fetchUsuarios() async {
    try {
      final response = await supabase.from('usuario').select('*');
      setState(() {
        usuarios = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      print('Erro ao buscar usuarios: $e');
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Usuários"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: usuarios.length,
              itemBuilder: (context, index) {
                final u = usuarios[index];
                return ListTile(
                  title: Text(u['login'] ?? ''),
                  subtitle: Text(u['email'] ?? ''),
                );
              },
            ),
    );
  }
}