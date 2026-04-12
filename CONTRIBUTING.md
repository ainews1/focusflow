# Contributing to FocusFlow

Thanks for your interest in contributing! Here's how to get started.

## Development Setup

1. **Fork & clone** the repository
2. Run `make setup` to install dependencies and generate code
3. Run `flutter run` to launch the app

## Code Generation

FocusFlow uses extensive code generation. After modifying any file that uses Freezed, Drift, Riverpod, or JSON annotations:

```bash
make codegen      # one-shot
make watch        # watch mode (recommended during development)
```

## Architecture Rules

Each feature follows Clean Architecture layers. When adding or modifying a feature:

- **Domain layer** — Entities, repository contracts, use cases. No framework imports.
- **Data layer** — Datasources, DTOs, repository implementations. Depends on domain.
- **Presentation layer** — Pages, view models, states, widgets. Depends on domain.

Data flows **inward**: presentation → domain ← data.

## Pull Request Process

1. Create a feature branch from `main`
2. Make your changes following the architecture above
3. Run `make analyze` and `make test` — both must pass
4. CI enforces **80% minimum test coverage**
5. Open a PR with a clear description of what and why

## Code Style

- Follow [Very Good Analysis](https://pub.dev/packages/very_good_analysis) lint rules
- Run `dart format .` before committing
- Use Freezed for all state and entity classes
- Use Riverpod generators (`@riverpod`) for providers

## Reporting Issues

Open an issue with:
- Steps to reproduce
- Expected vs actual behavior
- Flutter version (`flutter --version`)
- Device/OS information

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
