all := libnd-stone

LDLIBS-libnd-stone := -lxylem -laxil-nd


# macOS ld rejects undefined symbols in shared libs, but WARN needs
# stllog: an engine-provided function pointer resolved at dlopen (Linux
# allows this by default). dynamic_lookup is the Darwin equivalent.
LDFLAGS-libnd-stone-Darwin += -undefined dynamic_lookup
LDLIBS-libnd-stone-Windows := -lcorm -lstele
LDFLAGS-libnd-stone-Windows := -Wl,--export-all-symbols
FOLDER := nd

-include ttypt/include.mk
