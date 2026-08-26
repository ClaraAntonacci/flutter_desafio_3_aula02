import 'package:flutter/material.dart';

import '../root/file.dart';
import '../models/abastecimento.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Abastecimento> abastecimentos = [];

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  void carregarDados() async {
    String conteudo = await GerenciarArquivo.abrir();

    if (conteudo.isEmpty) {
      return;
    }

    List<String> linhas = conteudo
        .split('\n')
        .where((linha) => linha.trim().isNotEmpty)
        .toList();

    try {
      List<Abastecimento> registros = linhas
          .map((linha) => Abastecimento.fromCSV(linha))
          .toList();

      setState(() {
        abastecimentos = registros;
      });
    } catch (e) {
      setState(() {
        abastecimentos = [];
      });
    }
  }

  void salvarDados() {
    String conteudo = abastecimentos
        .map((abastecimento) => abastecimento.toCSV())
        .join('\n');

    GerenciarArquivo.salvar(conteudo);
  }

  double calcularPrecoMedio() {
    if (abastecimentos.isEmpty) {
      return 0;
    }

    double totalLitros = 0;
    double totalValor = 0;

    for (Abastecimento abastecimento in abastecimentos) {
      totalLitros += abastecimento.litros;
      totalValor += abastecimento.valorPago;
    }

    if (totalLitros == 0) {
      return 0;
    }

    return totalValor / totalLitros;
  }

  double calcularConsumoMedio() {
    if (abastecimentos.length < 2) {
      return 0;
    }

    List<Abastecimento> registros =
        List.from(abastecimentos);

    registros.sort(
      (a, b) => a.quilometragem.compareTo(
        b.quilometragem,
      ),
    );

    double totalKm = 0;
    double totalLitros = 0;

    for (int i = 1; i < registros.length; i++) {
      double kmPercorridos =
          registros[i].quilometragem -
          registros[i - 1].quilometragem;

      if (kmPercorridos > 0 &&
          registros[i].litros > 0) {
        totalKm += kmPercorridos;
        totalLitros += registros[i].litros;
      }
    }

    if (totalLitros == 0) {
      return 0;
    }

    return totalKm / totalLitros;
  }

  @override
  Widget build(BuildContext context) {
    double precoMedio = calcularPrecoMedio();
    double consumoMedio = calcularConsumoMedio();

    return Scaffold(
      appBar: AppBar(
        title: Text("Abastecimentos"),

        actions: [
          GestureDetector(
            onTap: () {
              cadastrar();
            },

            child: Container(
              margin: EdgeInsets.only(right: 20),

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    Theme.of(context).brightness ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
              ),

              child: Icon(
                Icons.add,
                size: 40,

                color:
                    Theme.of(context).brightness ==
                            Brightness.dark
                        ? Colors.black
                        : Colors.white,
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            margin: EdgeInsets.all(15),
            padding: EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),

              boxShadow: [
                BoxShadow(
                  blurRadius: 5,
                  spreadRadius: 1,
                  color: Colors.black12,
                ),
              ],
            ),

            child: Column(
              children: [
                Text(
                  "Resumo",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'PatrickHand',
                  ),
                ),

                SizedBox(height: 15),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceAround,

                  children: [
                    Column(
                      children: [
                        Icon(
                          Icons.local_gas_station,
                          size: 30,
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Preço médio",
                          style: TextStyle(
                            fontFamily: 'PatrickHand',
                            fontSize: 16,
                          ),
                        ),

                        Text(
                          "R\$ ${precoMedio.toStringAsFixed(2)}/L",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'PatrickHand',
                          ),
                        ),
                      ],
                    ),

                    Column(
                      children: [
                        Icon(
                          Icons.speed,
                          size: 30,
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Consumo médio",
                          style: TextStyle(
                            fontFamily: 'PatrickHand',
                            fontSize: 16,
                          ),
                        ),

                        Text(
                          "${consumoMedio.toStringAsFixed(2)} km/L",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'PatrickHand',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: abastecimentos.isEmpty
                ? Center(
                    child: Text(
                      "Nenhum abastecimento cadastrado.",
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'PatrickHand',
                      ),
                    ),
                  )
                : ListView.separated(
                    padding:
                        EdgeInsets.symmetric(
                      horizontal: 15,
                    ),

                    itemBuilder: (context, i) {
                      return Card(
                        child: ListTile(
                          onTap: () {
                            editar(i);
                          },

                          leading: Icon(
                            Icons.local_gas_station,
                            size: 35,
                          ),

                          title: Text(
                            "${abastecimentos[i].combustivel} - "
                            "${abastecimentos[i].litros.toStringAsFixed(2)} L",
                          ),

                          subtitle: Text(
                            "Data: ${abastecimentos[i].data}\n"
                            "Valor: R\$ ${abastecimentos[i].valorPago.toStringAsFixed(2)}\n"
                            "Quilometragem: ${abastecimentos[i].quilometragem.toStringAsFixed(1)} km",
                          ),

                          trailing: GestureDetector(
                            onTap: () {
                              excluir(i);
                            },

                            child: Icon(
                              Icons.delete,
                            ),
                          ),
                        ),
                      );
                    },

                    separatorBuilder:
                        (context, index) {
                      return SizedBox(height: 5);
                    },

                    itemCount: abastecimentos.length,
                  ),
          ),
        ],
      ),
    );
  }

  void cadastrar() {
    String combustivel = "Gasolina";
    String litros = "";
    String valorPago = "";
    String quilometragem = "";

    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        title: Text("Novo abastecimento"),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              DropdownButtonFormField<String>(
                value: combustivel,

                decoration: InputDecoration(
                  labelText: "Combustível",
                ),

                items: [
                  DropdownMenuItem(
                    value: "Gasolina",
                    child: Text("Gasolina"),
                  ),

                  DropdownMenuItem(
                    value: "Etanol",
                    child: Text("Etanol"),
                  ),

                  DropdownMenuItem(
                    value: "Diesel",
                    child: Text("Diesel"),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    combustivel = value;
                  }
                },
              ),

              SizedBox(height: 15),

              TextField(
                keyboardType: TextInputType.number,

                decoration: InputDecoration(
                  labelText: "Litros",
                  hintText: "Ex: 40",
                ),

                onChanged: (value) {
                  litros = value;
                },
              ),

              SizedBox(height: 15),

              TextField(
                keyboardType:
                    TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: InputDecoration(
                  labelText: "Valor pago",
                  hintText: "Ex: 250,00",
                ),

                onChanged: (value) {
                  valorPago = value;
                },
              ),

              SizedBox(height: 15),

              TextField(
                keyboardType:
                    TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: InputDecoration(
                  labelText: "Quilometragem",
                  hintText: "Ex: 15000",
                ),

                onChanged: (value) {
                  quilometragem = value;
                },
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              double? litrosConvertido =
                  double.tryParse(
                litros.replaceAll(',', '.'),
              );

              double? valorConvertido =
                  double.tryParse(
                valorPago.replaceAll(',', '.'),
              );

              double? quilometragemConvertida =
                  double.tryParse(
                quilometragem.replaceAll(',', '.'),
              );

              if (litrosConvertido == null ||
                  valorConvertido == null ||
                  quilometragemConvertida == null ||
                  litrosConvertido <= 0 ||
                  valorConvertido <= 0 ||
                  quilometragemConvertida < 0) {
                return;
              }

              Navigator.of(context).pop();

              String data = DateTime.now()
                  .toString()
                  .substring(0, 16);

              setState(() {
                abastecimentos.add(
                  Abastecimento(
                    data: data,
                    combustivel: combustivel,
                    litros: litrosConvertido,
                    valorPago: valorConvertido,
                    quilometragem:
                        quilometragemConvertida,
                  ),
                );
              });

              salvarDados();
            },

            child: Text("Cadastrar"),
          ),
        ],
      ),
    );
  }

  void excluir(int indice) {
    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        title: Text("Excluir abastecimento"),

        content: Text(
          "Confirma a exclusão deste abastecimento?",
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();

              setState(() {
                abastecimentos.removeAt(indice);
              });

              salvarDados();
            },

            child: Text("Ok"),
          ),
        ],
      ),
    );
  }

  void editar(int indice) {
    String combustivel =
        abastecimentos[indice].combustivel;

    String litros =
        abastecimentos[indice].litros.toString();

    String valorPago =
        abastecimentos[indice].valorPago.toString();

    String quilometragem =
        abastecimentos[indice].quilometragem.toString();

    TextEditingController litrosController =
        TextEditingController(
      text: litros,
    );

    TextEditingController valorController =
        TextEditingController(
      text: valorPago,
    );

    TextEditingController quilometragemController =
        TextEditingController(
      text: quilometragem,
    );

    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        title: Text("Alterar abastecimento"),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              DropdownButtonFormField<String>(
                value: combustivel,

                decoration: InputDecoration(
                  labelText: "Combustível",
                ),

                items: [
                  DropdownMenuItem(
                    value: "Gasolina",
                    child: Text("Gasolina"),
                  ),

                  DropdownMenuItem(
                    value: "Etanol",
                    child: Text("Etanol"),
                  ),

                  DropdownMenuItem(
                    value: "Diesel",
                    child: Text("Diesel"),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    combustivel = value;
                  }
                },
              ),

              SizedBox(height: 15),

              TextField(
                controller: litrosController,

                keyboardType: TextInputType.number,

                decoration: InputDecoration(
                  labelText: "Litros",
                ),

                onChanged: (value) {
                  litros = value;
                },
              ),

              SizedBox(height: 15),

              TextField(
                controller: valorController,

                keyboardType:
                    TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: InputDecoration(
                  labelText: "Valor pago",
                ),

                onChanged: (value) {
                  valorPago = value;
                },
              ),

              SizedBox(height: 15),

              TextField(
                controller:
                    quilometragemController,

                keyboardType:
                    TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: InputDecoration(
                  labelText: "Quilometragem",
                ),

                onChanged: (value) {
                  quilometragem = value;
                },
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              double? litrosConvertido =
                  double.tryParse(
                litros.replaceAll(',', '.'),
              );

              double? valorConvertido =
                  double.tryParse(
                valorPago.replaceAll(',', '.'),
              );

              double? quilometragemConvertida =
                  double.tryParse(
                quilometragem.replaceAll(',', '.'),
              );

              if (litrosConvertido == null ||
                  valorConvertido == null ||
                  quilometragemConvertida == null ||
                  litrosConvertido <= 0 ||
                  valorConvertido <= 0 ||
                  quilometragemConvertida < 0) {
                return;
              }

              Navigator.of(context).pop();

              setState(() {
                abastecimentos[indice]
                        .combustivel =
                    combustivel;

                abastecimentos[indice].litros =
                    litrosConvertido;

                abastecimentos[indice]
                        .valorPago =
                    valorConvertido;

                abastecimentos[indice]
                        .quilometragem =
                    quilometragemConvertida;
              });

              salvarDados();
            },

            child: Text("Salvar"),
          ),
        ],
      ),
    );
  }
}