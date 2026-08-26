# Histórico de Abastecimentos

## Sobre o projeto

Aplicativo mobile desenvolvido em Flutter para registrar e acompanhar o histórico de abastecimentos de um veículo.

O aplicativo permite cadastrar informações sobre cada abastecimento, como tipo de combustível, quantidade de litros, valor pago e quilometragem do veículo. A partir desses dados, o aplicativo calcula o preço médio por litro e o consumo médio do veículo em km/L.

## Funcionalidades

- Tela Splash com ícone do aplicativo.
- Alternância entre tema claro e tema escuro.
- Cadastro de abastecimentos.
- Seleção do tipo de combustível.
- Registro da quantidade de litros.
- Registro do valor pago.
- Registro da quilometragem.
- Listagem dos abastecimentos cadastrados.
- Exclusão de registros.
- Alteração dos dados de um abastecimento.
- Cálculo do preço médio por litro.
- Cálculo do consumo médio do veículo em km/L.
- Armazenamento local dos registros.

## Prints do aplicativo

### Página inicial

![Página inicial](assets/paginaInicial.png)

### Login

![Login](assets/login.png)

### Cadastro

![Cadastro](assets/cadastro.png)

### Abastecimento cadastrado

![Abastecimento cadastrado](assets/cadastrado.png)

## Cálculo do preço médio por litro

O preço médio por litro é calculado utilizando o valor pago e a quantidade de litros abastecidos.

A fórmula utilizada é:

```text
Preço por litro = valor pago ÷ litros
