# Zen Browser — FreeBSD Port

A fully working FreeBSD port for [Zen Browser](https://zen-browser.app) 1.17.12b, a privacy-focused web browser built on Mozilla's Gecko engine (Firefox 146.0.1).

**Status:** ✅ Builds, installs, runs, and packages successfully on FreeBSD 15.0 amd64.

## Quick Start

```sh
# Build (~20 min with -j12, requires ~16GB RAM)
cd /usr/ports/www/zen-browser   # or wherever you placed this port
make

# Install to staging directory
sudo make install

# Create distributable package
sudo make package

# Or install the pre-built .pkg directly
sudo pkg install /path/to/zen-browser-1.17.12.b.pkg

# Run
zen-browser
```

## Port Structure

```
www/zen-browser/
├── Makefile              # Port Makefile (configure, build, install targets)
├── Makefile.options      # Port build options
├── distinfo              # Distfile checksums
├── pkg-descr             # Package description
├── pkg-plist             # Package file list (7112 files)
├── files/
│   ├── mozconfig                       # Firefox build configuration
│   ├── byteswap.h, endian.h, malloc.h  # FreeBSD compatibility headers
│   ├── patch-memory_build_*            # Memory allocation patches (6 files)
│   ├── patch-dom_media_webrtc_*        # WebRTC x_error_trap FreeBSD fix
│   ├── patch-third_party_libwebrtc_*   # libwebrtc FreeBSD/BSD patches
│   ├── patch-browser_extensions_*      # Newtab build fix
│   ├── patch-python_sites_mach.txt     # Mach build system fix
│   ├── PATCHES.md                      # Detailed patch documentation
│   ├── README.md                       # Wrapper headers documentation
│   └── README-FREEBSD.md              # FreeBSD-specific notes
└── work/                               # Build directory (git-ignored)
```

## Build Requirements

| Dependency | Minimum Version | Port |
|------------|----------------|------|
| Rust       | 1.0+           | `lang/rust` |
| LLVM/Clang | 19             | system or `devel/llvm19` |
| Python     | 3.11           | `lang/python311` |
| NSS        | 3.118          | `security/nss` |
| NSPR       | 4.32           | `devel/nspr` |
| ICU        | 76.1           | `devel/icu` |
| WASI SDK   | —              | `devel/wasi-libc`, `devel/wasi-libcxx20`, `devel/wasi-compiler-rt20` |
| GTK3       | —              | `x11-toolkits/gtk30` |
| nasm/yasm  | —              | `devel/nasm`, `devel/yasm` |

System: FreeBSD 15.0 amd64, ~16GB RAM recommended, ~20GB disk for build.

## Patches

### Memory Allocation (6 patches)

FreeBSD's C++ ABI handles `noexcept(true)` differently from Linux. These patches remove `noexcept(true)` from Mozilla's memory allocator declarations on FreeBSD to prevent ABI mismatches and linker errors. They also disable `RTLD_DEEPBIND` (unavailable on FreeBSD) and provide a `memalign()` wrapper via `posix_memalign()`.

See [files/PATCHES.md](files/PATCHES.md) for a complete patch-by-patch reference.

### libwebrtc Patches

- **`patch-third_party_libwebrtc_build_config_BUILDCONFIG.gn`** — Adds `is_bsd` flag for FreeBSD in the GN build system.
- **`patch-third_party_libwebrtc_BUILD.gn`** — Adjusts libwebrtc build targets for BSD.
- **`patch-third__party_libwebrtc_modules_desktop__capture_linux_wayland__egl__dmabuf.cc`** — Fixes Wayland EGL DMA-BUF desktop capture for FreeBSD.
- **`patch-third__party_libwebrtc_third__party_pffft_src_pffft.c`** — Fixes PFFFT SIMD detection on FreeBSD.
- **`patch-dom_media_webrtc_libwebrtc__overrides_moz.build`** — Adds FreeBSD to `x_error_trap.cc` compilation condition (previously OpenBSD/Linux only). Without this, `libxul.so` fails with undefined symbol `webrtc::XErrorTrap`.

### Other Patches

- **`patch-browser_extensions_newtab_mach__commands.py`** — Fixes newtab extension build commands.
- **`patch-python_sites_mach.txt`** — Fixes Python site-packages path for the mach build system.

### Post-Extract Fixups (in Makefile)

- Adds `#include <stdlib.h>` to `cubeb_alsa.c` for missing declarations.
- Applies `OpenBSD → OpenBSD or FreeBSD` to all 516 libwebrtc `moz.build` files via `sed`.

## Key Technical Decisions

### Symlink Resolution (`cp -RLp`)

The Firefox build tree produces symlinks in `dist/bin/` pointing back into the source tree (e.g., `application.ini → ../../../../build/application.ini`). These break when copied to the staging directory. The port uses `cp -RLp` (follow symlinks) instead of `COPYTREE_SHARE` to resolve them into real files during installation.

### LD_LIBRARY_PATH in Wrapper

The `zen-browser` wrapper script sets `LD_LIBRARY_PATH` so the dynamic linker can find `libxul.so` and other Firefox shared libraries at runtime:

```sh
#!/bin/sh
export LD_LIBRARY_PATH=/usr/local/lib/zen-browser
exec /usr/local/lib/zen-browser/firefox "$@"
```

### Cargo Cache Persistence

Rust compilation is cached in `~/.cache/zen-browser-cargo` across builds to avoid re-downloading and recompiling ~800 crates on each rebuild (~2.5GB cache).

## Known Issues

### `rust-findutils` Conflicts with `check-plist`

If `rust-findutils` is installed, its `/usr/local/bin/find` shadows `/usr/bin/find` and doesn't support FreeBSD's `-s` flag. Workaround:

```sh
sudo env PATH="/usr/bin:$PATH" make check-plist
```

### TMPPLIST Duplication

If `check-plist` reports thousands of false "Missing" errors, the intermediate plist file may contain duplicates from a previous run. Fix:

```sh
sudo rm work/.PLIST.mktmp
sudo make generate-plist
sudo env PATH="/usr/bin:$PATH" make check-plist
```

## Package Info

```
Name           : zen-browser-1.17.12.b
Architecture   : FreeBSD:15:amd64
Installed Size : 3.57 GiB
Package Size   : ~785 MB
Files          : 7,112
License        : MPL20
```

## License

Port files: BSD-2-Clause  
Zen Browser / Firefox source: MPL-2.0
