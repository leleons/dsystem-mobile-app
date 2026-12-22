# DSystem Mobile

App Flutter complementar ao DSystem ERP. Interface em português (pt-BR).

Ainda não há integração com o ERP de verdade. O HTTP atual é um mock em memória; quando a API existir, o ponto de troca é `lib/core/api/api_config.dart` (`useMock`, `baseUrl` e os paths em `ApiEndpoints`).

Documentação da arquitetura, telas e API simulada: [docs/arquitetura.md](docs/arquitetura.md).

## Como rodar

Flutter 3.14+ (veja o SDK no `pubspec.yaml`).

```bash
flutter pub get
flutter run -d chrome
```

No Android/iOS: `flutter run`.

```bash
flutter analyze
flutter test
```

Se você incluir um plugin novo, feche o `flutter run` e suba de novo — hot restart às vezes não chega.

## Login de demonstração

Na tela de login, toque em **Preencher dados de demonstração**:

| Campo | Valor |
| --- | --- |
| E-mail | `gerente@alfacomercial.com.br` |
| Senha | `demo123` |
| Empresa | `12.345.678/0001-90` |

A senha não é gravada. O token fica só em memória.

## Telas

Painel, Clientes, Produtos, Vendas e Financeiro — cadastro, busca, validação e baixa de títulos.
