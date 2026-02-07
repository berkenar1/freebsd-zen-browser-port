--- memory/build/mozjemalloc.cpp.orig	2025-01-01 00:00:00.000000000 +0000
+++ memory/build/mozjemalloc.cpp	2025-01-01 00:00:00.000000000 +0000
@@ -5103,8 +5103,14 @@
                          ##__VA_ARGS__)
 #endif
 
+#if defined(__FreeBSD__)
+#define NOTHROW_MALLOC_DECL(...) \
+  MOZ_MEMORY_API MACRO_CALL(GENERIC_MALLOC_DECL, (, __VA_ARGS__))
+#else
 #define NOTHROW_MALLOC_DECL(...) \
   MOZ_MEMORY_API MACRO_CALL(GENERIC_MALLOC_DECL, (noexcept(true), __VA_ARGS__))
+#endif
+
 #define MALLOC_DECL(...) \
   MOZ_MEMORY_API MACRO_CALL(GENERIC_MALLOC_DECL, (, __VA_ARGS__))
 #define MALLOC_FUNCS MALLOC_FUNCS_MALLOC
@@ -5139,7 +5145,7 @@
 MOZ_EXPORT void* (*__realloc_hook)(void*, size_t) = realloc_impl;
 MOZ_EXPORT void* (*__memalign_hook)(size_t, size_t) = memalign_impl;
 }
 
-#elif defined(RTLD_DEEPBIND)
+#elif defined(RTLD_DEEPBIND) && !defined(__FreeBSD__)
 // XXX On systems that support RTLD_GROUP or DF_1_GROUP, do their
 // implementations permit similar inconsistencies?  Should STV_SINGLETON
 // visibility be used for interposition where available?
