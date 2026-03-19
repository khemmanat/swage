# 🔩 swage

**The Flutter meta-framework for teams who ship.**

Swage is a composable set of packages that eliminates the glue-code between your state manager, API layer, forms, local storage, theming, and environment config. Use the full stack, or pick just what you need.

```bash
dart pub global activate swage_cli
swage new my_app --preset=fintech
swage generate api          # OpenAPI → typed Dart client
swage generate feature auth # Full feature scaffold
swage env switch prod        # Typed env config switching
```

---

## Packages

| Package | Description | Version |
|---|---|---|
| [`swage_core`](packages/swage_core) | Result types, DI, error boundaries, logging | ![pub](https://img.shields.io/pub/v/swage_core) |
| [`swage_network`](packages/swage_network) | Typed HTTP client + OpenAPI codegen | ![pub](https://img.shields.io/pub/v/swage_network) |
| [`swage_form`](packages/swage_form) | Declarative form DSL, zero boilerplate | ![pub](https://img.shields.io/pub/v/swage_form) |
| [`swage_vault`](packages/swage_vault) | Unified local storage (Hive/Isar/Secure) | ![pub](https://img.shields.io/pub/v/swage_vault) |

> **swage** (v.) — to shape metal by applying pressure from a die, forcing raw material into a precise, permanent form.

---

## Philosophy

Flutter's ecosystem has great packages. What it lacks is *cohesion* — each package solves one layer without knowing about the others. Swage provides the integration layer:

- `swage_network` codegen feeds directly into `swage_form` validators
- `swage_vault` cache TTL is aware of `swage_network` response models
- `swage_core` error types flow through every layer consistently

## Getting Started

```yaml
# pubspec.yaml
dependencies:
  swage_core: ^0.1.0
  swage_network: ^0.1.0
  swage_form: ^0.1.0
  swage_vault: ^0.1.0
```

Full docs at [swage.dev](https://swage.dev) *(coming soon)*

## Monorepo Structure

```
swage/
├── packages/
│   ├── swage_core/     # Foundation — use this first
│   ├── swage_network/      # API layer
│   ├── swage_form/     # Form DSL
│   └── swage_vault/    # Local storage
├── examples/
│   └── swage_example/  # Full app dogfood
└── .github/
    └── workflows/     # CI per package
```

## Contributing

Swage is in early development. Issues and PRs welcome.
Built with love in Bangkok 🇹🇭 by [@khemmanat](https://github.com/khemmanat)

## License

BSD-3-Clause
