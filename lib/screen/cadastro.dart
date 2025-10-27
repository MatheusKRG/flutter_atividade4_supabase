import 'package:flutter/material.dart';
import 'listarUsuarios.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final supabase = Supabase.instance.client; // usa o cliente do Supabase
  bool loading = false;

  @override
  void dispose() {
    loginController.dispose();
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  void clearFields() {
    loginController.clear();
    emailController.clear();
    senhaController.clear();
  }

  Future<bool> loginExists(String login) async {
    try {
      final result = await supabase
          .from('usuario')
          .select('login')
          .ilike('login', login) // usa ilike para comparação case-insensitive
          .limit(1);

      return result.isNotEmpty;
    } catch (e) {
      print('Erro ao verificar login: $e');
      return false;
    }
  }

  Future<void> cadastrar() async {
    final login = loginController.text.trim();
    final email = emailController.text.trim();
    final senha = senhaController.text;

    if (login.isEmpty || email.isEmpty || senha.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text('Erro'),
          content: Text('Por favor, preencha todos os campos.'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // Verifica se o login já existe
      final exists = await loginExists(login);
      if (exists) {
        clearFields();
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Erro'),
            content: Text('O login "$login" já está em uso. Escolha outro.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      // Se o login não existe, prossegue com o cadastro
      final result = await supabase
          .from('usuario')
          .insert({'login': login, 'email': email, 'senha': senha})
          .select();

      if (result.isEmpty) {
        showDialog(
          context: context,
          builder: (_) => const AlertDialog(
            title: Text('Erro ao cadastrar'),
            content: Text('Nenhum registro retornado. Verifique a tabela ou permissões (RLS).'),
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Cadastro realizado'),
            content: Text('Usuário $login cadastrado com sucesso!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('Erro ao cadastrar: $e');
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Erro'),
          content: Text('Falha ao cadastrar: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void irParaListagem() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProdutosPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tela de Cadastro'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: loginController,
              decoration: const InputDecoration(
                labelText: 'Login',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : cadastrar,
                child: loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Cadastrar'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: irParaListagem,
              child: const Text('Listar Usuários'),
            ),
          ],
        ),
      ),
    );
  }
}