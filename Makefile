PORTNAME=       zen-browser
DISTVERSION=    1.17.12b
CATEGORIES=     www wayland

MASTER_SITES=   https://github.com/zen-browser/desktop/releases/download/${DISTVERSION}/
DISTFILES=      zen.source.tar.zst

MAINTAINER=     ports@FreeBSD.org
COMMENT=        Zen Browser - Firefox-based privacy-focused browser
WWW=            https://zen-browser.app

LICENSE=        MPL20

BUILD_DEPENDS=  rust>=1.0:lang/rust \
                nspr>=4.32:devel/nspr \
                nss>=3.118:security/nss \
                icu>=76.1:devel/icu \
                libevent>=2.1.8:devel/libevent \
                harfbuzz>=10.1.0:print/harfbuzz \
                graphite2>=1.3.14:graphics/graphite2 \
                png>=1.6.45:graphics/png \
                dav1d>=1.0.0:multimedia/dav1d \
                libvpx>=1.15.0:multimedia/libvpx \
                ${PYTHON_PKGNAMEPREFIX}sqlite3>0:databases/py-sqlite3@${PY_FLAVOR} \
                v4l_compat>0:multimedia/v4l_compat \
                nasm:devel/nasm \
                yasm:devel/yasm \
                zip:archivers/zip \
                ${LOCALBASE}/share/wasi-sysroot/lib/wasm32-wasi/libc++abi.a:devel/wasi-libcxx20 \
                ${LOCALBASE}/share/wasi-sysroot/lib/wasm32-wasi/libc.a:devel/wasi-libc@20 \
                wasi-compiler-rt20>0:devel/wasi-compiler-rt20

USES=           tar:zst gmake python:3.11,build compiler:c17-lang \
                desktop-file-utils gl gnome localbase:ldflags pkgconfig

USE_GECKO=      gecko
USE_MOZILLA=    -sqlite
USE_GL=         gl
USE_GNOME=      cairo gdkpixbuf2 gtk30

WRKSRC=         ${WRKDIR}
BUILD_WRKSRC=   ${WRKSRC}/obj-x86_64-unknown-freebsd15.0

# The built binary is "firefox", not "zen-browser"
MOZILLA=        firefox
MOZILLA_BIN=    firefox-bin
ELF_FEATURES=   +wxneeded:dist/bin/firefox +wxneeded:dist/bin/firefox-bin

# Persistent Rust build cache - shared across all Zen Browser builds
CARGO_TARGET_DIR?=      ${HOME}/.cache/zen-browser-cargo

# Only use sccache if it's actually installed
.if exists(${LOCALBASE}/bin/sccache)
SCCACHE_DIR?=           ${HOME}/.cache/zen-browser-sccache
RUSTC_WRAPPER?=         ${LOCALBASE}/bin/sccache
.endif

WASI_SYSROOT=   ${LOCALBASE}/share/wasi-sysroot

CONFIGURE_ENV+= RUSTC=${LOCALBASE}/bin/rustc \
                CARGO=${LOCALBASE}/bin/cargo \
                CARGO_TARGET_DIR=${CARGO_TARGET_DIR} \
                WASI_SYSROOT=${WASI_SYSROOT} \
                MOZCONFIG=${WRKSRC}/.mozconfig \
                LDFLAGS="-lpthread ${LDFLAGS}" \
                LIBS="-lpthread"

.if exists(${LOCALBASE}/bin/sccache)
CONFIGURE_ENV+= RUSTC_WRAPPER=${RUSTC_WRAPPER} \
                SCCACHE_DIR=${SCCACHE_DIR}
.endif

MAKE_ENV+=      RUSTC=${LOCALBASE}/bin/rustc \
                CARGO=${LOCALBASE}/bin/cargo \
                CARGO_TARGET_DIR=${CARGO_TARGET_DIR} \
                RUSTUP_HOME=/nonexistent \
                CARGO_HOME=/nonexistent \
                MOZCONFIG=${WRKSRC}/.mozconfig \
                LDFLAGS="-lpthread ${LDFLAGS}" \
                LIBS="-lpthread" \
                PATH=${LOCALBASE}/bin:${LOCALBASE}/sbin:/bin:/sbin:/usr/bin:/usr/sbin

.if exists(${LOCALBASE}/bin/sccache)
MAKE_ENV+=      RUSTC_WRAPPER=${RUSTC_WRAPPER} \
                SCCACHE_DIR=${SCCACHE_DIR}
.endif

post-extract:
	@if [ -f ${WRKSRC}/media/libcubeb/src/cubeb_alsa.c ]; then \
		${SED} -i '' '1s/^/#include <stdlib.h>\n/' ${WRKSRC}/media/libcubeb/src/cubeb_alsa.c; \
	fi
# Add FreeBSD support to all libwebrtc moz.build files (they only have OpenBSD)
	@${ECHO} "Adding FreeBSD to libwebrtc moz.build files..."
	@${FIND} ${WRKSRC}/third_party/libwebrtc -name 'moz.build' \
		-exec ${SED} -i '' \
		-e 's|CONFIG\["OS_TARGET"\] == "OpenBSD"|CONFIG["OS_TARGET"] == "OpenBSD" or CONFIG["OS_TARGET"] == "FreeBSD"|g' \
		{} \;

do-configure:
	@${ECHO} "ac_add_options --enable-application=browser" > ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --enable-sndio" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --enable-webrtc" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --enable-release" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --enable-jemalloc" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --enable-linker=lld" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --disable-lto" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-ccache" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-icu" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-nspr" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-nss" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-av1" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-libdrm" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-system-pipewire" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --with-wasi-sysroot=${WASI_SYSROOT}" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --disable-tests" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --disable-debug" >> ${WRKSRC}/.mozconfig
	@${ECHO} "ac_add_options --disable-updater" >> ${WRKSRC}/.mozconfig
	@${ECHO} "export LDFLAGS=\"-lpthread \$${LDFLAGS}\"" >> ${WRKSRC}/.mozconfig
	@${ECHO} "export LIBS=\"-lpthread\"" >> ${WRKSRC}/.mozconfig
	@echo "mk_add_options MOZ_MAKE_FLAGS=\"-j`sysctl -n hw.ncpu`\"" >> ${WRKSRC}/.mozconfig
	cd ${WRKSRC} && ${SETENV} ${CONFIGURE_ENV} ./mach configure


do-build:
	cd ${WRKSRC} && \
	${SED} -e '/#ifndef/,/#endif/d' \
		-e 's/@REPLACE_NAME@/vendored-sources/g' \
		-e 's|@top_srcdir@|${WRKSRC}|g' \
		-e 's|@VENDORED_DIRECTORY@|third_party/rust|g' \
		.cargo/config.toml.in > .cargo/config.toml && \
	${SETENV} ${MAKE_ENV} ./mach build
OBJDIR=		${WRKSRC}/obj-x86_64-unknown-freebsd15.0
DISTDIR_BUILD=	${OBJDIR}/dist/bin

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}
# Copy dist/bin, resolving symlinks to real files (-L follows symlinks)
	cd ${DISTDIR_BUILD} && \
		${CP} -RLp . ${STAGEDIR}${PREFIX}/lib/${PORTNAME}
# Remove any remaining dangling symlinks
	@${FIND} ${STAGEDIR}${PREFIX}/lib/${PORTNAME} -type l ! -exec test -e {} \; -delete 2>/dev/null || true
# Remove empty directories left over from build tree
	@${FIND} ${STAGEDIR}${PREFIX}/lib/${PORTNAME} -type d -empty -delete 2>/dev/null || true
# Fix permissions on executables and shared libraries
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/firefox
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/firefox-bin
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/plugin-container
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/pingsender
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/glxtest
	${CHMOD} +x ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/vaapitest
	${FIND} ${STAGEDIR}${PREFIX}/lib/${PORTNAME} -name '*.so' -exec ${CHMOD} +x {} \;
# Create wrapper script
	${MKDIR} ${STAGEDIR}${PREFIX}/bin
	@${ECHO} '#!/bin/sh' > ${STAGEDIR}${PREFIX}/bin/${PORTNAME}
	@${ECHO} 'export LD_LIBRARY_PATH=${PREFIX}/lib/${PORTNAME}' >> ${STAGEDIR}${PREFIX}/bin/${PORTNAME}
	@${ECHO} 'exec ${PREFIX}/lib/${PORTNAME}/firefox "$$@"' >> ${STAGEDIR}${PREFIX}/bin/${PORTNAME}
	${CHMOD} +x ${STAGEDIR}${PREFIX}/bin/${PORTNAME}

.include <bsd.port.mk>
