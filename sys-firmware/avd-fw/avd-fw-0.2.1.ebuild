# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {19..23} )

inherit meson llvm-r2

DESCRIPTION="Firmware for Apple silicon video decoder"
HOMEPAGE="https://github.com/AsahiLinux/avd-fw"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/asahilinux/avd-fw.git"
	inherit git-r3
else
	SRC_URI="https://github.com/AsahiLinux/${PN}/releases/download/v${PV}/${PN}-v${PV}.tar.xz -> ${P}.tar.xz"
	KEYWORDS="~arm64"
fi

S="${WORKDIR}/${PN}-v${PV}"

LICENSE="MIT"
SLOT="0"
IUSE="+proprietary-codecs"

BDEPEND="
	llvm-core/clang
	llvm-core/llvm
	llvm-core/lld
"

src_unpack() {
	if [[ ${PV} == 9999 ]]; then
		git-r3_src_unpack
	else
		unpack ${P}.tar.xz
	fi
}

src_configure() {
	local emesonargs=()

	emesonargs+=(--cross-file=./llvm.ini)
	emesonargs+=(--libdir=lib)
	emesonargs+=(-Dfirmwaredir=firmware/updates)

	emesonargs+=(-Dvideo-codecs=$(usex proprietary-codecs "all" "all_free"))

	meson_src_configure
}
