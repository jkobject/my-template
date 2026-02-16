# __PROJECT_NAME__

[![CI](https://github.com/your-org/__PROJECT_SLUG__/actions/workflows/main.yml/badge.svg)](https://github.com/your-org/__PROJECT_SLUG__/actions/workflows/main.yml)
[![PyPI version](https://badge.fury.io/py/__PROJECT_SLUG__.svg)](https://badge.fury.io/py/__PROJECT_SLUG__)

Reusable Python package scaffold with a modern development workflow.

## Table of Contents

- [Install](#install)
- [Usage](#usage)
- [Development](#development)
- [Project Structure](#project-structure)
- [Docker](#docker)
- [Contributing](#contributing)

## Install

```bash
uv venv .venv --python 3.11
source .venv/bin/activate
make install
```

## Usage

```bash
__PROJECT_SLUG__ --help
__PROJECT_SLUG__ run --config config/base.yml
```

## Development

```bash
make fmt
make lint
make lint-fix
make type
make test
make docs
```

## Project Structure

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/
│   └── workflows/
├── config/
├── data/
│   ├── main/
│   └── others/
├── docs/
├── figures/
├── notebooks/
├── src/__PACKAGE_NAME__/
├── tests/
├── tools/
├── Dockerfile
├── HISTORY.md
├── LICENSE
├── Makefile
├── mkdocs.yml
└── pyproject.toml
```

## Docker

```bash
docker build -t __PROJECT_SLUG__:latest .
docker run --rm -it __PROJECT_SLUG__:latest
```

## Contributing

1. Open an issue or feature request.
2. Create a branch.
3. Run `make lint type test` before opening a PR.
