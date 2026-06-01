import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/gasto.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nomeController = TextEditingController();
  final valorController = TextEditingController();
  final categoriaController = TextEditingController();

  List<Gasto> gastos = [];

  @override
  void initState() {
    super.initState();
    carregarGastos();
  }

  @override
  void dispose() {
    nomeController.dispose();
    valorController.dispose();
    categoriaController.dispose();
    super.dispose();
  }

  Future<void> carregarGastos() async {
    gastos = await DBHelper.listarGastos();
    setState(() {});
  }

  double get totalGastos {
    double total = 0;

    for (final gasto in gastos) {
      total += gasto.valor;
    }

    return total;
  }

  String formatarValor(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  Future<void> adicionarGasto() async {
    if (nomeController.text.isEmpty ||
        valorController.text.isEmpty ||
        categoriaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos!')),
      );
      return;
    }

    final valor = double.tryParse(valorController.text.replaceAll(',', '.'));

    if (valor == null || valor <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Digite um valor valido!')));
      return;
    }

    try {
      Gasto gasto = Gasto(
        nome: nomeController.text,
        valor: valor,
        categoria: categoriaController.text,
      );

      await DBHelper.inserirGasto(gasto);

      nomeController.clear();
      valorController.clear();
      categoriaController.clear();

      await carregarGastos();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gasto cadastrado com sucesso!')),
        );
      }
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao salvar: $erro')));
      }
    }
  }

  Future<void> excluirGasto(int? id) async {
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao encontrar o gasto.')),
      );
      return;
    }

    try {
      await DBHelper.deletarGasto(id);
      await carregarGastos();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gasto removido com sucesso!')),
        );
      }
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao remover: $erro')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Gastos'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Total gasto: ${formatarValor(totalGastos)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do gasto',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valorController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Valor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: categoriaController,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await adicionarGasto();
                },
                child: const Text('Cadastrar gasto'),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: gastos.isEmpty
                  ? const Center(child: Text('Nenhum gasto cadastrado'))
                  : ListView.builder(
                      itemCount: gastos.length,
                      itemBuilder: (context, index) {
                        final gasto = gastos[index];

                        return Card(
                          child: ListTile(
                            title: Text(gasto.nome),
                            subtitle: Text(gasto.categoria),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatarValor(gasto.valor),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () {
                                    excluirGasto(gasto.id);
                                  },
                                ),
                              ],
                            ),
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
