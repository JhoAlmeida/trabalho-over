import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:backend/database/db.dart';

void main() async {
  initDb();

  final app = Router();

  final handler = const Pipeline()
      .addMiddleware(_corsMiddleware())
      .addMiddleware(_jsonHeader())
      .addHandler(app);

  app.get('/herois', (Request request) {
    final result = db.select('SELECT * FROM herois');
    return Response.ok(jsonEncode(result));
  });

  app.get('/herois/<id>', (Request request, String id) {
    final result = db.select('SELECT * FROM herois WHERE id = ?', [id]);

    if (result.isEmpty) {
      return Response(404, body: jsonEncode({'erro': 'Herói não encontrado'}));
    }

    return Response.ok(jsonEncode(result.first));
  });

  app.post('/herois', (Request request) async {
    final body = jsonDecode(await request.readAsString());

    if (body['nome'] == null || body['classe'] == null) {
      return Response(
        400,
        body: jsonEncode({'erro': 'Nome e classe são obrigatórios'}),
      );
    }

    db.execute('INSERT INTO herois (nome, classe) VALUES (?, ?)', [
      body['nome'],
      body['classe'],
    ]);

    return Response(201, body: jsonEncode({'mensagem': 'Herói criado'}));
  });

  app.delete('/herois/<id>', (Request request, String id) {
    db.execute('DELETE FROM herois WHERE id = ?', [id]);
    return Response(204);
  });

  app.get('/habilidades', (Request request) {
    final result = db.select('SELECT * FROM habilidades');
    return Response.ok(jsonEncode(result));
  });

  app.get('/habilidades/<id>', (Request request, String id) {
    final result = db.select('SELECT * FROM habilidades WHERE id = ?', [id]);

    if (result.isEmpty) {
      return Response(
        404,
        body: jsonEncode({'erro': 'Habilidade não encontrada'}),
      );
    }

    return Response.ok(jsonEncode(result.first));
  });

  app.get('/herois/<id>/habilidades', (Request request, String id) {
    final result = db.select('SELECT * FROM habilidades WHERE heroId = ?', [
      id,
    ]);

    return Response.ok(jsonEncode(result));
  });

  app.post('/habilidades', (Request request) async {
    final body = jsonDecode(await request.readAsString());

    if (body['nome'] == null ||
        body['descricao'] == null ||
        body['heroId'] == null) {
      return Response(400, body: jsonEncode({'erro': 'Dados incompletos'}));
    }

    db.execute(
      'INSERT INTO habilidades (nome, descricao, heroId) VALUES (?, ?, ?)',
      [body['nome'], body['descricao'], body['heroId']],
    );

    return Response(201, body: jsonEncode({'mensagem': 'Habilidade criada'}));
  });

  app.put('/habilidades/<id>', (Request request, String id) async {
    final body = jsonDecode(await request.readAsString());

    db.execute(
      'UPDATE habilidades SET nome = ?, descricao = ?, heroId = ? WHERE id = ?',
      [body['nome'], body['descricao'], body['heroId'], id],
    );

    return Response.ok(jsonEncode({'mensagem': 'Habilidade atualizada'}));
  });
  
  app.put('/herois/<id>', (Request request, String id) async {
  final body = jsonDecode(await request.readAsString());

  if (body['nome'] == null || body['classe'] == null) {
    return Response(
      400,
      body: jsonEncode({'erro': 'Nome e classe são obrigatórios'}),
    );
  }

  db.execute(
    'UPDATE herois SET nome = ?, classe = ? WHERE id = ?',
    [
      body['nome'],
      body['classe'],
      id,
    ],
  );

  return Response.ok(
    jsonEncode({'mensagem': 'Herói atualizado'}),
  );
});

  app.delete('/habilidades/<id>', (Request request, String id) {
    db.execute('DELETE FROM habilidades WHERE id = ?', [id]);
    return Response(204);
  });

  final server = await io.serve(handler, '0.0.0.0', 8080);

  print('🚀 Rodando em http://localhost:${server.port}');
}

Middleware _corsMiddleware() {
  return (innerHandler) {
    return (request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }

      final response = await innerHandler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}

Middleware _jsonHeader() {
  return (innerHandler) {
    return (request) async {
      final response = await innerHandler(request);
      return response.change(
        headers: {'Content-Type': 'application/json', ...response.headers},
      );
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};
