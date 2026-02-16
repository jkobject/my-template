# scPRINT Template Package

Standalone reusable python template package.

## What This Repository Contains

- `template/`: the full project scaffold with placeholders.
- `scripts/init.sh`: generator script that copies the template and replaces placeholders.
- `Makefile`: convenience wrapper (`make init ...`) around the generator script.

## Generate a New Project

From inside this folder:

```bash
make init "my_project"
```

or:

```bash
make init NAME=my_project
```

Optional output root:

```bash
make init "my_project" DEST=/tmp
```

This creates:

- project folder named from a slug of your project name
- Python package folder under `src/`
- initialized docs, `.github` workflows/templates, `Dockerfile`, `HISTORY.md`, `LICENSE`
- folders: `figures`, `notebooks`, `tools`, `data/main`, `data/others`, and more

## Placeholders Replaced

- `__PROJECT_NAME__`
- `__PROJECT_SLUG__`
- `__PACKAGE_NAME__`
- `__AUTHOR_NAME__`
- `__AUTHOR_EMAIL__`
- `__CURRENT_YEAR__`
