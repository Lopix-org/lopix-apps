# Contributing to Lopix Apps

Use the shared toolkit through the revision in `dependencies.lock`. Separate file operations from window event handling. Tests should create and remove their own temporary files.

Use the compiler and prerequisites in the [build guide](README.md). Run
the relevant tests in a disposable environment. Keep your own X11 session,
session bus, files and hardware separate from integration tests.

```sh
make -j4 -f quick.mk quick
make -j4
```

Keep each change focused. Explain the behavior that changed, how to
reproduce it, which checks passed and what remains untested. For a UI
change, include a screenshot made with sample data.
