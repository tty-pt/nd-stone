## [Unreleased]

## [1.1.0] - 2026-12-02

### Added
- **Geomorphic Cover-Driven Mineral Placement (`include/nd/stone.h`, `src/libnd-stone.c`)**:
  - Added `nd_stone_eval_cover()` to drive talus aprons, convex bedrock outcrops, volcanic boulder clusters, and riparian cobble bars from continuous surface cover fields (`rock_u8`, `talus_u8`, `cobble_u8`), replacing uncorrelated flat-meadow boulders (`fdf71bd`).

## [1.0.4] - 2026-12-02

### Fixed
- **Windows MinGW64 `stpcpy` Fallback (`src/libnd-stone.c`)**:
  - Added a `_WIN32` inline `stpcpy` compatibility helper so Windows (`winget`/Scoop) builds cleanly alongside all 8 other platforms.

## [1.0.3] - 2026-12-02

### Added
- **Cross-Platform 9/9 Packaging (`Makefile`, `.github/workflows/ci.yml`)**:
  - Added Windows MinGW64 link flags (`-lcorm -lstele`, `-Wl,--export-all-symbols`), added explicit `nd-core`/`libcorm`/per-OS `xxhash` dependencies, and enabled Arch Linux (`pacman`), Windows (`winget` + Scoop), Android (`android-lib`), and iOS (`ios-lib` + SwiftPM XCFramework) packaging alongside `deb`, `apk`, `rpm`, `brew`, and `openbsd`.
- **Biome-Aware Mineral Art Decorator (`src/libnd-stone.c`)**:
  - Added `stone_art_decorate()` registered via `core_art_decorate()`, mapping mineral `art_id` and skeleton tier (`stone_skel_id`, `rock_skel_id`, `boulder_skel_id`) across 17 biome-grouped slugs per tier to `mineral/<biome>/<Specimen>_albedo.png`.
- **3D-Baked Orthographic Stone & Mineral Sprites (`art/mineral/`)**:
  - Added and regenerated 52 biome-grouped stone, rock, boulder, and mineral specimen sprite pairs (104 albedo + tangent-space normal map PNGs across `alpine_tundra`, `hot_desert`, `mediterranean`, `minerals`, `shrubland`, `temperate_rainforest`, `tropical_rainforest`, `volcanic`, and `wetland`) without chromakey spill.
- **Shared Geological Specification Header & Biome-Tuned Distribution (`include/nd/stone.h`, `src/libnd-stone.c`)**:
  - Added `<nd/stone.h>` (`nd_stone_spec_t`, `nd_stone_noise_eval_ex`) for deterministic server/client mineral and boulder evaluation.
  - Tuned stone and boulder spawn density across biomes (enhancing rocky alpine, scree, volcanic, and desert outcrop distribution while keeping fertile meadows open).

### Changed
- **Portable `libstele/mk` Build Modernization (`Makefile`, `.github/workflows/ci.yml`)**: Migrated to `include ttypt/include.mk` via Make search paths, dropped legacy `../mk` fallback, adopted `CFLAGS-LIB`/`CFLAGS-BIN` in `objects-set.mk`, and added explicit `libstele` packaging dependencies in CI (`fc436fc`, `207b32e`, `4a852d6`, `ffed671`, `c9eb93e`).
- Refactored `stllog` logging comments, removed `add-prefix` paths, and cleaned dependencies.

## [1.0.2]

- **Declarative DSV Table (`data/stones.dsv`)**:
  - Exported geological mineral and gem types into declarative `data/stones.dsv` table.
  - Refactored `src/libnd-stone.c` to load stone definitions dynamically via `nd_table_load()`.
- **Documentation**:
  - Standardized README with man-src, art, and modder guide.

## [1.0.1]

- **macOS: link with `-undefined dynamic_lookup`.** macOS `ld` rejects
  undefined symbols in a shared library, but `WARN` needs `stllog` — an
  engine-provided function pointer resolved at `dlopen` time (Linux allows
  this by default). `-undefined dynamic_lookup` is the Darwin equivalent, set
  as `LDFLAGS-libnd-stone-Darwin` so no other platform is affected.

## [1.0.0]

- **nd-stone is now an installable library rather than a build artifact of
  the engine.** It builds and installs exactly one file, `lib/libnd-stone.so`,
  following the same layout as `axil-tty` and `axil-auth`, and the same layout
  `nd-core` was converted to first. Previously `make` produced a `stone.so` named
  by the engine's `mods.load` and installed nothing. It installs no header
  because it exports no API: every symbol it defines is an `on_*` hook the
  engine declares itself in `nd/hooks.h`, so there is nothing for a consumer to
  include. There is no `lib/nd-stone.so` symlink:
  `mods.load` names this module `libnd-stone`, the installed filename, and
  `module_load_path()` only appends `.so`, so the load name must equal the
  installed name. A symlink would in any case have been dropped from the
  OpenBSD package, whose packing list is built from `find usr -type f`.

- **The link line is libxylem alone.** `LDLIBS := -lxylem`; the engine is not
  linked. A module is `dlopen`'d by an engine that already has XY resident, and
  XY_IMPL/XY_DECL resolve through the injected xy context, not through
  link-time symbols. `NEEDED` is `libxylem.so` and `libc.so.6`.

- **The game's service API is included as `<nd/xy.h>`**, from the engine's
  `$(PREFIX)/include/nd/` — the same include root as `<ttypt/xy.h>`, so this
  library needs no private `-I` for the game headers at all. It previously
  included `"papi/nd-xy.h"`, which no longer exists in any checkout: the engine
  moved the module-facing tree from `papi/` to `nd/` and `papi/` now holds only
  `nd.h`. That include could not compile, so this release also fixes the build.

- **Dropped the `nd-mod.mk` dependency.** This module resolves the game's
  headers itself, the way every other house library does, and `nd-mod.mk` is
  the SIC-era engine module build contract. It has now been deleted: this was
  the last kind of module that still included it.

- **`mods.load` names the installed filename.** A line with no in-tree module
  is passed to `xy_load()` verbatim so the dynamic linker resolves it. As
  before, the name carries no `.so` suffix — `xy_load()` appends it itself.
