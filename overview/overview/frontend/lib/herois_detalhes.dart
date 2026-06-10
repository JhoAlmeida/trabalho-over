import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'herois_page.dart';
import 'heroi_form_page.dart';

class HeroiDetalhePage extends StatelessWidget {
  final Heroi heroi;

  const HeroiDetalhePage({
    super.key,
    required this.heroi,
  });

  Future<void> excluirHeroi(BuildContext context) async {
    try {
      final response = await http.delete(
        Uri.parse(
          'http://localhost:8080/herois/${heroi.id}',
        ),
      );

      if (response.statusCode == 204) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Herói excluído com sucesso'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erro ao excluir (${response.statusCode})',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),

      appBar: AppBar(
        title: Text(heroi.nome),
        backgroundColor: const Color(0xFFFF6F00),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.orange,
              child: Text(
                heroi.nome[0],
                style: const TextStyle(
                  fontSize: 40,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              heroi.nome,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Classe: ${heroi.classe}",
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text("Editar"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HeroiFormPage(
                        heroi: heroi,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.delete),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                label: const Text("Excluir"),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(
                        "Excluir herói",
                      ),
                      content: Text(
                        "Deseja excluir ${heroi.nome}?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Cancelar",
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(context);

                            await excluirHeroi(context);
                          },
                          child: const Text(
                            "Excluir",
                          ),
                        ),
                      ],
                    ),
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