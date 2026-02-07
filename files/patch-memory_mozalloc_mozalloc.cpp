--- memory/mozalloc/mozalloc.cpp.orig	2025-01-01 00:00:00.000000000 +0000
+++ memory/mozalloc/mozalloc.cpp	2025-01-01 00:00:00.000000000 +0000
@@ -17,6 +17,17 @@
 #    include <unistd.h>
 #  endif  // if defined(XP_UNIX)
 
+#  if defined(__FreeBSD__)
+#    include <malloc_np.h>
+extern "C" void* memalign(size_t boundary, size_t size) {
+  void* ptr = nullptr;
+  if (posix_memalign(&ptr, boundary, size) != 0) {
+    return nullptr;
+  }
+  return ptr;
+}
+#  endif
+
 #  define malloc_impl malloc
 #  define calloc_impl calloc
 #  define realloc_impl realloc
