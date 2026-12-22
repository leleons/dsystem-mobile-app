# DSystem Mobile

Interface ERP complementar para o **DSystem ERP**. Aplicativo Flutter (Material Design 3) com identidade visual em azul-marinho, branco e destaques azuis.

Os dados são **fictícios** (somente demonstração). Não há integração com backend.

## Telas

- **Login** — e-mail, senha, identificação da empresa e validação de campos
- **Painel** — faturamento do mês, total de vendas, clientes ativos, estoque baixo, gráfico de vendas e resumo financeiro
- **Clientes** — lista com busca/filtros e detalhe (crédito, pedidos)
- **Produtos** — catálogo com estoque/preço e detalhe
- **Vendas** — pedidos com status e itens
- **Financeiro** — contas a receber/pagar e títulos

## Como executar

Requisitos: [Flutter 3.50+](https://docs.flutter.dev/get-started/install) (Dart 3.14+).

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

No Android/iOS:

```bash
flutter run
```

Dados de demonstração na tela de login: use **Preencher dados de demonstração** (qualquer e-mail válido, senha com 6+ caracteres e identificação da empresa também entram).

## Plataformas geradas

Android, iOS, Web e Linux.
