import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'herois_page.dart';

class HeroiFormPage extends StatefulWidget {
  final Heroi? heroi;

  const HeroiFormPage({
    super.key,
    this.heroi,
  });

  @override
  State<HeroiFormPage> createState() => _HeroiFormPageState();
}

class _HeroiFormPageState extends State<HeroiFormPage> {
  final nomeController = TextEditingController();
  final classeController = TextEditingController();

  bool carregando = false;

  @override
  void initState() {
    super.initState();

    if (widget.heroi != null) {
      nomeController.text = widget.heroi!.nome;
      classeController.text = widget.heroi!.classe;
    }
  }

  Future<void> salvar() async {
    if (nomeController.text.isEmpty ||
        classeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Preencha todos os campos',
          ),
        ),
      );
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      if (widget.heroi == null) {
        await http.post(
          Uri.parse('http://localhost:8080/herois'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'nome': nomeController.text,
            'classe': classeController.text,
          }),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Herói criado com sucesso!',
            ),
          ),
        );
      } else {
        await http.put(
          Uri.parse(
            'http://localhost:8080/herois/${widget.heroi!.id}',
          ),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'nome': nomeController.text,
            'classe': classeController.text,
          }),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Herói atualizado com sucesso!',
            ),
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erro: $e',
          ),
        ),
      );
    }

    setState(() {
      carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6F00),
        title: Text(
          widget.heroi == null
              ? 'Novo Herói'
              : 'Editar Herói',
        ),
      ),

      body: carregando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                children: [
                  TextField(
                    controller: nomeController,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                      labelStyle:
                          TextStyle(color: Colors.orange),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: classeController,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Classe',
                      labelStyle:
                          TextStyle(color: Colors.orange),
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: salvar,
                      child: const Text(
                        'Salvar',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}