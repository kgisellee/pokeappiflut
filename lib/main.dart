import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PokéAPI Demo',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const PokemonPage(),
    );
  }
}

class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

class _PokemonPageState extends State<PokemonPage> {
  String pokemonName = "";
  String imageUrl = "";
  bool isLoading = false;

  Future<void> fetchPokemon(String name) async {
    setState(() {
      isLoading = true;
      imageUrl = "";
    });

    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$name');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        pokemonName = data['name'];
        imageUrl = data['sprites']['front_default'];
      });
    } else {
      setState(() {
        pokemonName = "Pokémon no encontrado 😢";
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta Pokémon API'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Escribe el nombre del Pokémon (en inglés)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final name = _controller.text.trim().toLowerCase();
                if (name.isNotEmpty) fetchPokemon(name);
              },
              child: const Text('Buscar Pokémon'),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const CircularProgressIndicator()
            else if (imageUrl.isNotEmpty)
              Column(
                children: [
                  Image.network(imageUrl, height: 150),
                  const SizedBox(height: 10),
                  Text(
                    pokemonName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            else if (pokemonName.isNotEmpty)
              Text(pokemonName),
          ],
        ),
      ),
    );
  }
}
