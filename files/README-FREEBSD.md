# FreeBSD Port & Build Notes ✅

**Configure phase summary:**

- Uses Mozilla's Python-based configure system (`configure.py`) and branding script `browser/branding/unofficial/configure.sh`.
- Git-based version control detected; no cross-compilation in observed run.
- Rust is required at configure-time (not only at build-time).

**Mach command mapping (FreeBSD port equivalents):**

| mach command | Purpose | FreeBSD port target |
|---|---|---|
| `mach configure` | Run configuration | `do-configure` |
| `mach build` | Compile the browser | `do-build` |
| `mach install` | Install binaries | `do-install` |
| `mach package` | Create distribution package | Post-build packaging |

**Key configuration options observed:**

- Audio backends: **ALSA, JACK, PulseAudio, sndio (BSD)**, OSS
- WebRTC support: `--enable-webrtc`
- WASM sandboxing control: `--without-wasm-sandboxed-libraries`
- Telemetry toggle: `--disable-telemetry`
- LTO/PGO optimization flags and Rust/LLVM integration options
- Supports `--with-system-*` for system libraries (zlib, icu, nspr, av1, libvpx, etc.)

**Critical findings:**

- The project uses Mozilla's mach architecture (same as Firefox) — port logic maps cleanly to mach actions.
- Rust must be available during configuration as well as build.
- System library flags (`--with-system-*`) are respected and useful for port packaging.
- A FreeBSD-native audio backend (`sndio`) is already supported.

**System dependency mapping:**

| Requirement | Minimum / Note | FreeBSD Port | Purpose |
|---|---:|---|---|
| Git | Any | `devel/git` | Version control, submodules |
| Python | 3.x | `lang/python311` | Mach build scripts, automation |
| Node.js | 21+ | `www/node21` | npm dependency management |
| Rust | Latest | `lang/rust` | Compilation of Rust components |
| sccache | Optional | `devel/sccache` | Build artifact caching |

**Extended build requirements (from Firefox patterns):**

- `nspr>=4.32` (`devel/nspr`)
- `nss>=3.118` (`security/nss`)
- `icu>=76.1` (`devel/icu`)
- `libevent>=2.1.8` (`devel/libevent`)
- `harfbuzz>=10.1.0` (`print/harfbuzz`)
- `graphite2>=1.3.14` (`graphics/graphite2`)
- `png>=1.6.45` (`graphics/png`)
- `dav1d>=1.0.0` (`multimedia/dav1d`)
- `libvpx>=1.15.0` (`multimedia/libvpx`)
- `sqlite3` (`databases/sqlite3`)
- `nasm`, `yasm` (assemblers)
- `zip` (packaging)

**Audio backend options (port notes):**

- `--enable-sndio`: FreeBSD-native audio (recommended for ports)
- `--enable-alsa`: Linux-only; requires compatibility patches on FreeBSD
- `--disable-pulseaudio`: Useful to avoid optional network audio dependency

---

*This file was added automatically to document observed configuration output and FreeBSD port notes. If you prefer the content merged into `files/README.md`, tell me and I will try again to patch it in place.*