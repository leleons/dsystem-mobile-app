# DSystem Mobile

Cliente Flutter complementar para o **DSystem ERP**. Material Design 3, identidade em azul-marinho, dados em português (pt-BR).

Não há integração com um ERP real nesta versão. A camada HTTP é **simulada** (mock in-process) para o app poder trocar a URL e os recursos quando a API do DSystem existir.

## Arquitetura

```
UI (telas) → Providers (ErpController, SessionController)
           → Services (regras de negócio)
           → Repositories (GET/POST/PUT/DELETE JSON)
           → AppHttpClient (Mock hoje / Live amanhã)
           → cache local (shared_preferences)
```

- **Models** — entidades imutáveis (`Customer`, `Product`, `Sale`, `FinancialEntry`)
- **Repositories** — transporte HTTP + JSON
- **Services** — validação e regras (estoque, títulos, unicidade)
- **Providers** — estado, loading, erros
- **SyncService.pull / push** — gancho único para sincronização futura

Senhas **não** são gravadas. O token fica só em memória e nunca aparece na UI nem em `toString`.

## Mock HTTP vs API real

| Hoje (padrão) | Depois |
| --- | --- |
| `ApiConfig.useMock = true` | `useMock = false` |
| `MockHttpClient` + `MockErpBackend` | `LiveHttpClient` (`package:http`) |
| Paths `/mock/v1/...` | Paths oficiais do DSystem ERP |
| `baseUrl = https://erp.invalid/api` (não resolve na internet) | Host real do ERP |

Contrato simulado (não é DSystem ERP):

- `POST /mock/v1/auth/login` · `POST /mock/v1/auth/logout`
- `GET\|PUT /mock/v1/snapshot`
- `GET\|POST /mock/v1/customers` · `GET\|PUT\|DELETE /mock/v1/customers/:id`
- Idem para `products`, `sales`, `finance`

Para ligar o ERP de verdade: ajuste `lib/core/api/api_config.dart` (`useMock`, `baseUrl`) e os paths em `ApiEndpoints`. Telas e services não precisam ser reescritos.

## Como executar

Requisitos: Flutter 3.50+ / Dart 3.14+.

```bash
cd /agent/repos/dsystem-mobile
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Android/iOS: `flutter run`.

Login de demonstração: **Preencher dados de demonstração** (e-mail válido, senha com 6+ caracteres e identificação da empresa). Após incluir plugins, reinicie o `flutter run` por completo.

## Módulos

Painel, Clientes, Produtos, Vendas e Financeiro — CRUD local com a mesma base, indicadores ao vivo, busca, validação e baixa de títulos.
