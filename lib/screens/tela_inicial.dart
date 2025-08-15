import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:file_picker/file_picker.dart';
import 'package:calculadora_xml/models/fornecedor_valor.dart';
import 'package:calculadora_xml/services/processador_xml.dart';

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  final TextEditingController _emissaoPropriaController =
      TextEditingController();
  final TextEditingController _entradaFornecedorController =
      TextEditingController();
  final ProcessadorXml _processadorXml = ProcessadorXml();

  final Map<String, double> _totaisPorCategoria = {
    'autorizadas': 0.0,
    'entradaFornecedor': 0.0,
  };

  final Map<String, int> _contagemArquivos = {
    'autorizadas': 0,
    'entradaFornecedor': 0,
  };

  final Map<String, bool> _estaCarregando = {
    'autorizadas': false,
    'entradaFornecedor': false,
  };

  String? _nomeEmpresa;
  String? _cnpjEmpresa;
  String? _periodoAnalise;
  List<FornecedorValor> _dadosFornecedores = [];

  double get _totalEmissaoPropria => _totaisPorCategoria['autorizadas']!;
  double get _totalTerceiros => _totaisPorCategoria['entradaFornecedor']!;

  Future<void> _processarPastas() async {
    setState(() {
      _estaCarregando['autorizadas'] = true;
      _estaCarregando['entradaFornecedor'] = true;
      _totaisPorCategoria['autorizadas'] = 0.0;
      _totaisPorCategoria['entradaFornecedor'] = 0.0;
      _contagemArquivos['autorizadas'] = 0;
      _contagemArquivos['entradaFornecedor'] = 0;
      _nomeEmpresa = null;
      _cnpjEmpresa = null;
      _periodoAnalise = null;
      _dadosFornecedores = [];
    });

    try {
      if (_emissaoPropriaController.text.isNotEmpty) {
        final resultado = await _processadorXml.processarXmls(
          _emissaoPropriaController.text,
          'autorizadas',
        );
        setState(() {
          _totaisPorCategoria['autorizadas'] = resultado['total'];
          _contagemArquivos['autorizadas'] = resultado['count'];
          _nomeEmpresa = resultado['companyName'];
          _cnpjEmpresa = resultado['companyCnpj'];
          _periodoAnalise = resultado['analysisPeriod'];
        });
      }

      if (_entradaFornecedorController.text.isNotEmpty) {
        final resultado = await _processadorXml.processarXmls(
          _entradaFornecedorController.text,
          'entradaFornecedor',
        );
        setState(() {
          _totaisPorCategoria['entradaFornecedor'] = resultado['total'];
          _contagemArquivos['entradaFornecedor'] = resultado['count'];
          _dadosFornecedores = resultado['fornecedorData'];
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro geral ao processar as pastas: ${e.toString()}'),
        ),
      );
    } finally {
      setState(() {
        _estaCarregando['autorizadas'] = false;
        _estaCarregando['entradaFornecedor'] = false;
      });
    }
  }

  Future<void> _selecionarPasta(TextEditingController controller) async {
    String? diretorioSelecionado = await FilePicker.platform.getDirectoryPath();
    if (diretorioSelecionado != null) {
      controller.text = diretorioSelecionado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Calculadora de Notas Fiscais'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (_nomeEmpresa != null) ...[
                const SizedBox(height: 20),
                const Text(
                  'Empresa Analisada:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  '$_nomeEmpresa',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'CNPJ: $_cnpjEmpresa',
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(thickness: 1, color: Colors.blueGrey),
              ],

              const Text(
                'Caminhos das Pastas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emissaoPropriaController,
                decoration: InputDecoration(
                  labelText: 'Caminho da Pasta - Emissões Próprias',
                  border: const OutlineInputBorder(),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.folder_open),
                    onPressed: () =>
                        _selecionarPasta(_emissaoPropriaController),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _entradaFornecedorController,
                decoration: InputDecoration(
                  labelText: 'Caminho da Pasta - Entrada de Fornecedor',
                  border: const OutlineInputBorder(),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.folder_open),
                    onPressed: () =>
                        _selecionarPasta(_entradaFornecedorController),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed:
                    _estaCarregando['autorizadas']! ||
                        _estaCarregando['entradaFornecedor']!
                    ? null
                    : _processarPastas,
                child:
                    (_estaCarregando['autorizadas']! ||
                        _estaCarregando['entradaFornecedor']!)
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Gerar Resumo',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
              const SizedBox(height: 50),
              const Text(
                'Resumo de Totais',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              if (_periodoAnalise != null) ...[
                const SizedBox(height: 5),
                Text(
                  'Período Analisado: $_periodoAnalise',
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const Divider(height: 20, thickness: 1, color: Colors.blueGrey),
              _buildTotalRow(
                'Autorizadas',
                _totaisPorCategoria['autorizadas']!,
                _contagemArquivos['autorizadas']!,
              ),
              const Divider(height: 20, thickness: 1),
              _buildTotalRow(
                'TOTAL Emissões Próprias',
                _totalEmissaoPropria,
                _contagemArquivos['autorizadas']!,
              ),
              const Divider(height: 20, thickness: 1, color: Colors.blueGrey),
              _buildTotalRow(
                'Entrada de Fornecedor',
                _totaisPorCategoria['entradaFornecedor']!,
                _contagemArquivos['entradaFornecedor']!,
              ),
              const Divider(height: 20, thickness: 1),
              _buildTotalRow(
                'TOTAL Terceiros',
                _totalTerceiros,
                _contagemArquivos['entradaFornecedor']!,
              ),
              const SizedBox(height: 50),
              if (_dadosFornecedores.isNotEmpty) ...[
                const Text(
                  'Valores por Fornecedor',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 300,
                  child: BarChart(
                    BarChartData(
                      barGroups: _dadosFornecedores
                          .take(5)
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value.valor,
                                  color: Colors.blue.shade700,
                                  width: 15,
                                ),
                              ],
                            );
                          })
                          .toList(),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return RotatedBox(
                                quarterTurns: 1,
                                child: Text(
                                  _dadosFornecedores[value.toInt()].nome,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            },
                            reservedSize: 80,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                'R\$${value.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          bottom: BorderSide(color: Colors.black, width: 1),
                          left: BorderSide(color: Colors.black, width: 1),
                        ),
                      ),
                      gridData: const FlGridData(
                        show: true,
                        drawVerticalLine: true,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double value, int fileCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label ($fileCount arquivos):',
            style: const TextStyle(fontSize: 18),
          ),
          Text(
            'R\$ ${value.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
