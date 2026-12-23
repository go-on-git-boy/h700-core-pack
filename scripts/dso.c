/* zig links shared libraries without crtbeginS.o, which runs a library's own exit handlers
   when it is unloaded. Without them they run after the library is gone, and crash. */
extern void *__dso_handle __attribute__((visibility("hidden")));
extern void __cxa_finalize(void *);
__attribute__((destructor)) static void finalize(void) { __cxa_finalize(&__dso_handle); }
