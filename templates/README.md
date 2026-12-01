# templates

Project templates that you copy into a project. They are not symlinked by GNU Stow.

## Structure

Templates live in `templates/<language>/<tool>/`.
The directory structure inside a template mirrors the structure it will create in the project.

```bash
templates
├── go
│   └── make
│       └── Makefile
└── node
    ├── vitest
    │   ├── DEPENDENCIES.md
    │   ├── src/setupTests.ts
    │   ├── vitest.config.mts
    │   └── vitest.remote.config.mts
    └── vitest-react
        ├── DEPENDENCIES.md
        ├── src/setupTests.ts
        ├── src/test/emptyModule.ts
        ├── vitest.config.mts
        └── vitest.remote.config.mts
```

## Available templates

| template            | description                                                                                                                             |
| ------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `node/vitest`       | Vitest for Node.js (`environment: "node"`). Tests named `*.remote.test.ts` are excluded from `pnpm test` and run by `pnpm test:remote`. |
| `node/vitest-react` | Vitest for React and Next.js (`jsdom`, `@testing-library/*`). It also stubs `server-only` and `ResizeObserver`.                         |
| `go/make`           | `Makefile` with `build`, `test` and `check`. `build` expects the `cmd/` directory, so edit it if your project does not have one.        |

## Usage

Use `scripts/apply-template.sh`.

```bash
./scripts/apply-template.sh [<language>/<tool>] [destination] [--force]
```

| argument      | description                                                        |
| ------------- | ------------------------------------------------------------------ |
| (no argument) | Lists the available templates.                                     |
| `destination` | The directory to copy into. The default is the current directory.  |
| `--force`     | Overwrites existing files. Without it, existing files are skipped. |

### Examples

```bash
# List the available templates.
./scripts/apply-template.sh

# Copy into the current directory.
cd ~/dev/myapp
~/dev/dotfiles/scripts/apply-template.sh node/vitest

# Copy into another directory.
./scripts/apply-template.sh go/make ~/dev/mygo

# Overwrite existing files.
./scripts/apply-template.sh node/vitest-react ~/dev/myapp --force
```

### What the script does

1. Copies every file in the template into the destination, keeping the relative path. `DEPENDENCIES.md` is not copied.
2. Skips a file that already exists in the destination and prints a warning. The existing file is never changed unless you pass `--force`.
3. Prints the summary and, if the template has `DEPENDENCIES.md`, its content.
   The script does not install packages. Run the printed commands yourself.

> The destination should be under git control. You can then check the difference with `git diff` after `--force`.

## Add a new template

1. Create `templates/<language>/<tool>/`.
2. Put the files at the paths they should have in the project.
3. If the template needs packages or manual steps, write them in `DEPENDENCIES.md` in the same directory.
   The script prints this file after copying and does not copy it.
4. Add the template to the table in this file.
5. Check it by running `./scripts/apply-template.sh <language>/<tool> <empty-directory>`.

> Use only letters, digits, `_` and `-` for `<language>` and `<tool>`. The script rejects other names.
