import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/habilidade.dart';

class HabilidadesPage extends StatefulWidget {
  final int heroId;
  final String heroNome;

  const HabilidadesPage({
    super.key,
    required this.heroId,
    required this.heroNome,
  });

  @override
  State<HabilidadesPage> createState() => _HabilidadesPageState();
}

class _HabilidadesPageState extends State<HabilidadesPage> {
  late Future<List<Habilidade>> _futureHabilidades;

  @override
  void initState() {
    super.initState();
    _futureHabilidades = _carregarDados();
  }

  Future<List<Habilidade>> _carregarDados() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8080/herois/${widget.heroId}/habilidades'),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Habilidade.fromJson(e)).toList();
      } else {
        throw Exception('Erro ao carregar habilidades');
      }
    } catch (e) {
      throw Exception('Falha na conexão: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      appBar: AppBar(
        title: Text(widget.heroNome),
        backgroundColor: const Color(0xFFFF6F00),
      ),
      body: FutureBuilder<List<Habilidade>>(
        future: _futureHabilidades,
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final habilidades = snapshot.data!;

          if (habilidades.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma habilidade encontrada',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: habilidades.length,
            itemBuilder: (context, index) {
              final habilidade = habilidades[index];

              return Card(
                color: const Color(0xFF2A2A2A),
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(
                    habilidade.nome,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    habilidade.descricao,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
