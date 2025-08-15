import 'dart:io';
import 'package:xml/xml.dart';
import 'package:intl/intl.dart';
import 'package:calculadora_xml/models/fornecedor_valor.dart';

class ProcessadorXml {
  Future<Map<String, dynamic>> processarXmls(String diretorio, String categoria) async {
    double total = 0.0;
    int contagem = 0;
    String? nomeEmpresa;
    String? cnpjEmpresa;
    String? periodoAnalise;
    final Map<String, double> fornecedores = {};

    final pasta = Directory(diretorio);
    if (!pasta.existsSync()) {
      throw Exception('Caminho da pasta "$diretorio" não encontrado.');
    }

    await for (final entidade in pasta.list(recursive: true, followLinks: false)) {
      if (entidade is File && entidade.path.endsWith('.xml')) {
        contagem++;
        try {
          final conteudoXml = await entidade.readAsString();
          final documento = XmlDocument.parse(conteudoXml);

          if (nomeEmpresa == null) {
            XmlElement? elementoEmpresa;
            if (categoria == 'autorizadas') {
              elementoEmpresa = documento.findAllElements('emit').firstOrNull;
            } else if (categoria == 'entradaFornecedor') {
              elementoEmpresa = documento.findAllElements('dest').firstOrNull;
            }

            if (elementoEmpresa != null) {
              nomeEmpresa = elementoEmpresa.findAllElements('xNome').firstOrNull?.innerText.trim();
              cnpjEmpresa = elementoEmpresa.findAllElements('CNPJ').firstOrNull?.innerText.trim();
            }
          }

          if (periodoAnalise == null) {
            final elementoDhEmi = documento.findAllElements('dhEmi').firstOrNull;
            if (elementoDhEmi != null) {
              final stringData = elementoDhEmi.innerText.trim();
              try {
                final data = DateTime.parse(stringData);
                final primeiroDiaDoMes = DateTime(data.year, data.month, 1);
                final ultimoDiaDoMes = DateTime(data.year, data.month + 1, 0);
                periodoAnalise = '${DateFormat('dd/MM/yyyy').format(primeiroDiaDoMes)} a ${DateFormat('dd/MM/yyyy').format(ultimoDiaDoMes)}';
              } catch (e) {
                // Se o formato de data estiver incorreto, ignora
              }
            }
          }

          final elementoVnf = documento.findAllElements('vNF').firstOrNull;
          if (elementoVnf != null) {
            final stringValor = elementoVnf.innerText.trim();
            final valor = double.tryParse(stringValor);
            if (valor != null) {
              total += valor;
              if (categoria == 'entradaFornecedor') {
                final elementoEmitente = documento.findAllElements('emit').firstOrNull;
                final nomeEmitente = elementoEmitente?.findAllElements('xNome').firstOrNull?.innerText.trim() ?? 'Fornecedor Desconhecido';
                fornecedores.update(nomeEmitente, (val) => val + valor, ifAbsent: () => valor);
              }
            }
          }
        } catch (e) {
          continue;
        }
      }
    }

    final dadosFornecedores = fornecedores.entries.map((entrada) => FornecedorValor(entrada.key, entrada.value)).toList();
    dadosFornecedores.sort((a, b) => b.valor.compareTo(a.valor));

    return {
      'total': total,
      'count': contagem,
      'companyName': nomeEmpresa,
      'companyCnpj': cnpjEmpresa,
      'analysisPeriod': periodoAnalise,
      'fornecedorData': dadosFornecedores,
    };
  }
}
