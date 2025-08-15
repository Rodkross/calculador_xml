Calculadora de Notas Fiscais
Uma aplicação desktop em Flutter para Windows que permite calcular o valor total de notas fiscais eletrônicas (XML) de diferentes categorias, como emissões próprias e entradas de fornecedores.

Funcionalidades
Processamento de Pastas: Permite selecionar pastas específicas do seu computador para análise, em vez de arquivos individuais.

Cálculo de Totais: Soma o valor total das notas fiscais autorizadas e de entrada de fornecedor.

Identificação de Empresa: Exibe o nome e CNPJ da empresa analisada para cada categoria.

Análise de Período: Extrai e mostra o período de emissão das notas fiscais com base na data do primeiro arquivo.

Gráfico de Fornecedores: Gera um gráfico de barras para visualizar a distribuição dos valores por fornecedor nas notas de entrada.

Tecnologias Utilizadas
Flutter: Framework para a construção da interface e da lógica principal.

file_picker: Pacote para selecionar pastas e arquivos no sistema de arquivos local.

xml: Pacote para a leitura e manipulação de arquivos XML.

intl: Pacote para formatação de datas.

fl_chart: Pacote para a criação de gráficos de barra.

Instalação
Certifique-se de que o Flutter SDK e o Visual Studio 2022 (com a carga de trabalho de desenvolvimento em C++) estão instalados no seu ambiente.

Clone o repositório ou navegue até a pasta do projeto.

Execute o seguinte comando no terminal para instalar as dependências:

flutter pub get

Como Executar o Aplicativo
Habilite o suporte a desktop para Windows, se ainda não o fez:

flutter config --enable-windows-desktop

Execute o aplicativo no modo de desenvolvimento:

flutter run -d windows

Como Gerar o Executável para Produção
Para compilar e gerar um arquivo .exe otimizado para distribuição, use o comando:

flutter build windows --release

O arquivo executável e seus recursos estarão na pasta build\windows\x64\runner\Release.

Uso
Na tela inicial do aplicativo, você verá dois campos de texto para os caminhos das pastas.

Clique nos ícones de pasta para selecionar o diretório das notas fiscais de "Emissões Próprias" e "Entrada de Fornecedor".

Clique no botão "Gerar Resumo" para iniciar a análise.

O aplicativo exibirá os totais, a contagem de arquivos e um gráfico com os valores por fornecedor.