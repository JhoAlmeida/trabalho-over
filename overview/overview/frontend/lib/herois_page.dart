import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'herois_detalhes.dart';
import 'heroi_form_page.dart';

class Heroi {
  final int id;
  final String nome;
  final String classe;

  Heroi({
    required this.id,
    required this.nome,
    required this.classe,
  });

  factory Heroi.fromJson(Map<String, dynamic> json) {
    return Heroi(
      id: json['id'],
      nome: json['nome'],
      classe: json['classe'],
    );
  }
}

class HeroisPage extends StatefulWidget {
  const HeroisPage({super.key});

  @override
  State<HeroisPage> createState() => _HeroisPageState();
}

class _HeroisPageState extends State<HeroisPage> {
  late Future<List<Heroi>> _futureHerois;

  @override
  void initState() {
    super.initState();
    _carregarHerois();
  }

  void _carregarHerois() {
    setState(() {
      _futureHerois = carregarHerois();
    });
  }

  Future<List<Heroi>> carregarHerois() async {
    final response = await http.get(
      Uri.parse('http://localhost:8080/herois'),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((json) => Heroi.fromJson(json))
          .toList();
    }

    throw Exception('Erro ao carregar heróis');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),

      appBar: AppBar(
        title: const Text('Heróis'),
        backgroundColor: const Color(0xFFFF6F00),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const HeroiFormPage(),
            ),
          );

          _carregarHerois();
        },
      ),

      body: FutureBuilder<List<Heroi>>(
        future: _futureHerois,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro: ${snapshot.error}',
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum herói encontrado',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            );
          }

          final herois = snapshot.data!;

          return ListView.builder(
            itemCount: herois.length,
            itemBuilder: (context, index) {
              final hero = herois[index];

              return Card(
                color: const Color(0xFF2A2A2A),
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Text(hero.nome[0]),
                  ),

                  title: Text(
                    hero.nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    hero.classe,
                    style: const TextStyle(
                      color: Colors.orange,
                    ),
                  ),

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                  ),

                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HeroiDetalhePage(
                          heroi: hero,
                        ),
                      ),
                    );

                    _carregarHerois();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}