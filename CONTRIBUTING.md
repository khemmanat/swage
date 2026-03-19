# Contributing to Swage

Thanks for your interest in contributing! Swage is in active early development.

## Setup

```bash
# Install melos globally
dart pub global activate melos

# Clone and bootstrap
git clone https://github.com/khemmanat/swage
cd swage
melos bootstrap
```

## Running tests

```bash
melos test          # All packages
melos analyze       # Static analysis
melos format        # Check formatting
melos pub-check     # Verify publishability
```

## Package conventions

- Every public API must have a dartdoc comment
- Every feature needs a test
- Use `SwageResult<T>` instead of throwing exceptions
- Use `SwageLogger` instead of `print` or `debugPrint`
- All errors extend `SwageError`

## Branching

- `main` — stable, tagged releases
- `develop` — active development
- Feature branches: `feat/swage-router`, `fix/vault-ttl`, etc.

## Pull Requests

1. Fork the repo
2. Create your feature branch from `develop`
3. Make your changes with tests
4. Run `melos analyze && melos test`
5. Open a PR against `develop`

## Publishing

Maintainers publish via `melos version` + `melos publish`.
Individual packages should not be manually published.
