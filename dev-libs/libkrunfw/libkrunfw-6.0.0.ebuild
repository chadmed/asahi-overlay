# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )

inherit python-any-r1 toolchain-funcs

DESCRIPTION="A dynamic library bundling the guest payload consumed by libkrun"
HOMEPAGE="https://github.com/libkrun/libkrunfw"

KERNEL_VERSION=linux-7.3.6

SRC_URI="
	https://cdn.kernel.org/pub/linux/kernel/v7.x/${KERNEL_VERSION}.tar.xz
	https://github.com/libkrun/libkrunfw/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
"

LICENSE="GPL-2 LGPL-2.1"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

BDEPEND="
	app-alternatives/bc
	app-alternatives/cpio
	dev-build/make
	dev-lang/perl
	$(python_gen_any_dep '
		dev-python/pyelftools[${PYTHON_USEDEP}]
	')
	sys-devel/bison
	sys-devel/flex
	>=sys-libs/ncurses-5.2
	virtual/libelf
	virtual/pkgconfig
"

python_check_deps() {
	python_has_version "dev-python/pyelftools[${PYTHON_USEDEP}]"
}

src_unpack() {
	unpack "${P}.tar.gz"
}

src_compile() {
	unset ARCH
	emake STRIP=: PREFIX=/usr \
		KERNEL_TARBALL="${DISTDIR}/${KERNEL_VERSION}.tar.xz" \
		KERNEL_SOURCES="${S}/${KERNEL_VERSION}" \
		$(tc-is-clang && echo LLVM=1)
}

src_install() {
	emake DESTDIR="${D}" PREFIX=/usr install
	dosym -r /usr/lib64/libkrunfw.so.6 /usr/lib64/libkrunfw.so.5
}
