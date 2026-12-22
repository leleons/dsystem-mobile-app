# DSystem Mobile

Interface ERP complementar para o **DSystem ERP**. Aplicativo Flutter (Material Design 3) com identidade visual em azul-marinho, branco e destaques azuis.

Cadastros e movimentos ficam **no dispositivo** (memória + `shared_preferences`). Não há integração com backend.

## Telas

- **Login** — e-mail, senha, identificação da empresa e validação de campos
- **Painel** — indicadores ao vivo (faturamento, vendas, clientes, estoque), gráfico e resumo financeiro
- **Clientes** — busca por nome/CPF/CNPJ, criar, editar, excluir
- **Produtos** — busca, preço de venda, estoque, flag de estoque baixo, criar/editar
- **Vendas** — pedidos com itens, subtotal/total e alteração de status
- **Financeiro** — a receber, a pagar, atrasados, pendentes e baixa de pagamento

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
