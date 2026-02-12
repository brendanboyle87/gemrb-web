# gemrb-web

Wrapper repository for native GemRB development on macOS.

## Phase Scope

- Use a fork-based workflow for GemRB engine changes.
- Build GemRB natively from an out-of-tree build directory.
- Verify native launch (including startup/trivial demo path).
- No WebAssembly or web tooling in this phase.

## Repository Layout

```text
gemrb-web/
├── engine/
│   ├── gemrb/              # git submodule (fork of gemrb/gemrb)
│   ├── build-native/       # generated build output (ignored)
│   └── scripts/
│       └── build_native.sh
├── .gitignore
└── README.md
```

## Fork Workflow

```bash
# in submodule
cd engine/gemrb
git remote -v
# origin   -> your fork
# upstream -> https://github.com/gemrb/gemrb.git

# keep fork up to date
git fetch upstream
git switch master
git rebase upstream/master
git push origin master
```

Use feature branches for all changes and keep `main` (wrapper) and `master` (engine fork) clean.

## Build Native (macOS)

### Prerequisites (Homebrew)

```bash
brew install cmake sdl2 sdl2_mixer openal-soft libpng freetype python@3.12
```

### Build (manual)

```bash
mkdir -p engine/build-native
cd engine/build-native
cmake ../gemrb -DCMAKE_BUILD_TYPE=Debug
cmake --build . -j
```

### Build (script)

```bash
./engine/scripts/build_native.sh
```

The script auto-detects missing `ibtool` on macOS and falls back to
`-DIBTOOL=/usr/bin/true` (and `-j1`) on CLT-only systems.
It also sets `-DDISABLE_WERROR=1` on macOS to avoid OpenAL deprecation
warnings failing the build.

### Run from build directory

```bash
cd engine/build-native
./gemrb/gemrb.app/Contents/MacOS/gemrb
```

If your local build emits a plain executable instead:

```bash
cd engine/build-native
./gemrb
```

## Native Build Verification

- [ ] `cmake` configure completes successfully.
- [ ] `cmake --build . -j` completes successfully.
- [ ] GemRB launches from `engine/build-native`.
- [ ] A window or initial startup output appears.
- [ ] Startup reaches the built-in trivial demo path (or at least initial engine startup without external game assets).

## Troubleshooting (macOS)

- Missing dependencies: install with Homebrew, then rerun CMake configure.
- `Could NOT find SDL2` or SDL mixer errors: `brew install sdl2 sdl2_mixer`, then rerun configure.
- Architecture mismatch (Apple Silicon vs Intel): ensure your Homebrew prefix and shell architecture match, then rebuild from a clean `engine/build-native` directory.
- `ibtool`/Xcode bundle errors: either install full Xcode or configure with `-DIBTOOL=/usr/bin/true`.
- OpenAL deprecation warnings treated as errors: configure with `-DDISABLE_WERROR=1`.
- Executable not found: run `find engine/build-native -maxdepth 4 -type f \( -name gemrb -o -name GemRB \)`.
