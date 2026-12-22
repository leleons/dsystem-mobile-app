# DSystem Mobile

Cliente Flutter complementar ao **DSystem ERP**. A interface segue Material Design 3, com paleta em azul-marinho, e os textos estão em português (pt-BR).

Esta versão **não se conecta** ao DSystem. O tráfego HTTP é simulado em memória para o app já nascer com a mesma forma de uma integração futura: login com token, repositórios REST e um ponto único de sincronização. Os caminhos em `ApiEndpoints` são do mock — não são URLs oficiais do ERP.

## Como executar

Requisitos: Flutter 3.14+ / Dart 3.14+ (veja o SDK em `pubspec.yaml`).

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Em Android ou iOS: `flutter run`.

Se um plugin nativo for adicionado, encerre o `flutter run` e suba de novo. Hot restart às vezes não registra o plugin.

### Login de demonstração

Na tela inicial, use **Preencher dados de demonstração**:

| Campo | Valor |
| --- | --- |
| E-mail | `gerente@alfacomercial.com.br` |
| Senha | `demo123` |
| Empresa | `12.345.678/0001-90` |

A senha precisa ter pelo menos 6 caracteres e a empresa, 3. Qualquer combinação válida entra — o mock não consulta um diretório real.

## Camadas

```
Telas
  → SessionController / ErpController  (estado da sessão e do cadastro)
    → Services                         (regras: estoque, unicidade, títulos)
      → Repositories                   (GET/POST/PUT/DELETE em JSON)
        → AppHttpClient                (MockHttpClient hoje, LiveHttpClient depois)
          → cache local                (shared_preferences)
```

A composição fica em `lib/app_container.dart`. `main.dart` monta o container de produção, restaura o último e-mail/empresa digitados e abre `DSystemApp`.

## Models

Entidades imutáveis em `lib/data/models/`:

| Classe | Papel |
| --- | --- |
| `Customer` | Cliente (documento, cidade, limite, saldo em aberto) |
| `Product` | Produto (SKU, estoque, custo, preço) |
| `Sale` / `SaleItem` | Pedido de venda e itens |
| `FinancialEntry` | Título a receber ou a pagar |
| `ErpSnapshot` | Pacote completo dos quatro cadastros (cache e sync) |
| `DashboardSnapshot` | Indicadores do painel, calculados na hora |
| `Session` | E-mail e empresa autenticados — sem senha |
| `AccessToken` | Bearer em memória; `toString` não imprime o valor |

## Repositories

Em `lib/data/repositories/`. Cada um fala HTTP e converte JSON:

- `AuthRepository` — `POST /mock/v1/auth/login` e `logout`
- `CustomerRepository`, `ProductRepository`, `SaleRepository`, `FinanceRepository` — listagem e item
- `SnapshotRepository` — GET/PUT do snapshot inteiro, usado pelo sync

## Services

Em `lib/data/services/`. Validam e aplicam regras antes de gravar:

- `CustomerService` — busca (nome, cidade, CNPJ/CPF), documento único
- `ProductService` — SKU único, exclusão bloqueada se o produto estiver em pedido ativo
- `SaleService` — baixa de estoque, cancelamento devolve estoque, gera título a receber no faturamento
- `FinanceService` — baixa de título e atraso em função da data
- `SyncService` — `pull` / `push` do snapshot; no mock só ecoa o que já está em memória

`ErpController` agrega os services, o cache e o recálculo de saldos e KPIs.

## Providers

Dois `ChangeNotifier`, expostos com `provider`:

- **`SessionController`** — login, logout, `isLoggedIn`. Sem token válido a UI permanece no login.
- **`ErpController`** — cadastros, loading e erro de operação.

As telas autenticadas só entram quando `session != null` e o token ainda não expirou.

## Telas

`lib/features/`, com navegação inferior em `MainShell`:

| Tela | O que faz |
| --- | --- |
| Login | E-mail, senha (oculta) e identificação da empresa |
| Painel | Faturamento do mês, gráfico, resumo financeiro, ruptura de estoque |
| Clientes | Lista, busca, detalhe e formulário de cadastro |
| Produtos | Catálogo, estoque mínimo, detalhe e formulário |
| Vendas | Pedidos, status, inclusão de itens |
| Financeiro | Títulos a receber/pagar, filtro e registro de pagamento |

O botão **Sair** pede confirmação, descarta o token e volta ao login.

## API simulada

Padrão: `ApiConfig.useMock = true`.

- `MockHttpClient` encaminha o pedido para `MockErpBackend` (mesmo processo, atraso artificial de ~160 ms).
- `LiveHttpClient` (`package:http`) fica pronto para um host HTTPS. O `baseUrl` atual é `https://erp.invalid/api`, de propósito inválido.

Contrato do mock (não é o DSystem ERP):

| Método | Caminho |
| --- | --- |
| POST | `/mock/v1/auth/login` · `/mock/v1/auth/logout` |
| GET, PUT | `/mock/v1/snapshot` |
| GET, POST | `/mock/v1/customers` · `products` · `sales` · `finance` |
| GET, PUT, DELETE | `.../:id` |

Recursos autenticados exigem `Authorization: Bearer …`. Sem token a resposta é 401 e a sessão cai.

Quando a API do DSystem existir, o ajuste é `useMock`, `baseUrl` e os paths em `ApiEndpoints`. Telas e services não precisam ser reescritos. Não use os paths `/mock/v1/...` contra o ERP real.

## Persistência e sessão

- **Senha** — só viaja no POST de login. O mock valida o tamanho e descarta. Nada é gravado em disco.
- **Token** — `TokenStore`, só em memória. Não entra no cache, no hint de login, em `toString` nem na UI.
- **Hint** — último e-mail e empresa em `shared_preferences` (`dsystem.session.hint.v1`), para preencher o formulário. Não restaura a sessão.
- **Cadastros** — snapshot em `dsystem.erp.v1`. Na primeira abertura, carrega os dados de demonstração (`lib/data/mock/`).

O backup automático do Android está desligado. Tráfego em HTTP claro é recusado no cliente real.

## Testes

```bash
flutter analyze
flutter test
```

Há testes de validação de login, CRUD dos services, camada HTTP (token, 401, mapper de erro) e widgets das telas principais.
