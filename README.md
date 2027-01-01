# Lopix Apps

Six desktop applications for x86-64 Linux. They work in an X11 session,
including on desktops other than Lopix.

| App | What you can do | Run from this checkout |
| --- | --- | --- |
| [Explorer](docs/guide.md#explorer) | Compare two folders and recover files from Trash | `make run-explorer` |
| [Lopad](docs/guide.md#lopad) | Edit text in tabs and recover unsaved work | `make run-lopad` |
| [Larp](docs/guide.md#larp) | Run commands and search terminal output | `make run-larp` |
| [Crisp](docs/guide.md#crisp) | Browse pictures and play local media | `make run-crisp` |
| [Helix](docs/guide.md#helix) | Create and extract ZIP, TAR and TAR.GZ archives | `make run-helix` |
| [Task Manager](docs/guide.md#task-manager) | Inspect apps, services and resource use | `make run-taskmanager` |

## Build and open an app

Install GNU Make, Git, tar and FicshScript 26.3.4.2 with its matching
standard library. Keep a Git checkout of `lopix-libs` alongside this
repository. Its `manifest.toml` lists the toolkit’s system dependencies.

From `lopix-apps`, set `FICSH_ROOT` to the directory containing `std/` and
`build/ficshc`. Try the editor first.

```sh
export FICSH_ROOT=/path/to/FicshScript
make run-lopad
```

Each `run-` target builds the app and opens it on your current display.
It has access to your files. To compile all six apps without opening
windows, run `make -j4`.

Set `FICSHC` for a different compiler path or `LOPIX_LIBS_REPO` for a
different library checkout. If Git reports an unknown revision, make sure
that checkout includes the commit in [dependencies.lock](dependencies.lock).

## Stage an installation

```sh
make install PREFIX=/usr DESTDIR="$PWD/build/stage"
```

Look in `build/stage/usr/bin/` for the [application commands](docs/guide.md).
Desktop entries, icons and license files are under `build/stage/usr/share/`.
Use a target such as `install-lopad` to stage one app. Explorer’s optional
administrator helper and PolicyKit action have their own
`install-explorer-admin` target.

## Run tests

Quick tests use Bubblewrap and GNU `timeout` with a temporary home.
To run a single test, choose a name from [tests/quick.tsv](tests/quick.tsv).

```sh
make -j4 -f quick.mk quick
make -f quick.mk quick MEMORY=strict ONLY=larp/screen
```

See [desktop.mk](desktop.mk) for tests on a disposable display and
[Contributing](CONTRIBUTING.md) for how to submit changes.

## License

Copyright © 2026 Gavin X. Original code, documentation and reusable artwork
are licensed under [GPL-3.0-only](LICENSE). See [NOTICE](NOTICE) for
logo and wordmark permissions and third-party terms.
