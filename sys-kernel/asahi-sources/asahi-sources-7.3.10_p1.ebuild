# Copyright 2023-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"
ETYPE="sources"

CKV="$(ver_cut 1-3)"
K_SECURITY_UNSUPPORTED="1"
K_WANT_GENPATCHES="base extras"
K_GENPATCHES_VER="12"
K_NODRYRUN="1"

RUST_MIN_VER="1.85.0"
RUST_REQ_USE='rust-src,rustfmt'

inherit check-reqs kernel-2 rust
detect_version
detect_arch

if [[ ${PV} != ${PV/_rc} ]] ; then
	# $PV is expected to be of following form: 6.0_rc5_p1
	MY_TAG="$(ver_cut 6)"
	MY_BASE="$(ver_rs 2 - $(ver_cut 1-4))"
else
	# $PV is expected to be of following form: 5.19.0_p1
	MY_TAG="$(ver_cut 5)"
	if [[ "$(ver_cut 3)" == "0" ]] ; then
		MY_BASE="$(ver_cut 1-2)"
	else
		MY_BASE="$(ver_cut 1-3)"
	fi
fi

EXTRAVERSION="-asahi-${MY_TAG}"

ASAHI_TAG="asahi-${MY_BASE}-${MY_TAG}"

# ASAHI_BASE is used for when there are multiple asahi tags for a specific
# kernel release. If this is not the case comment "ASAHI_BASE=..." and all
# which reference "${ASAHI_BASE_TAG}..${ASAHI_TAG}"
ASAHI_BASE=1
# ASAHI_BASE_TAG is the first used TAG of specific release, i.e. usually
# the first tag of a linux 6.x or linux stable 6.x.y release
ASAHI_BASE_TAG="asahi-${MY_BASE}-${ASAHI_BASE:-${MY_TAG}}"

DESCRIPTION="Asahi Linux kernel sources"
HOMEPAGE="https://asahilinux.org"
SRC_URI="${KERNEL_URI} ${GENPATCHES_URI} ${ARCH_URI}
	https://github.com/AsahiLinux/linux/compare/v${MY_BASE}...${ASAHI_BASE_TAG}.diff
		-> linux-${ASAHI_BASE_TAG}.diff
"

if [ ${ASAHI_BASE_TAG} != ${ASAHI_TAG} ]; then
	SRC_URI+="
		https://github.com/AsahiLinux/linux/compare/${ASAHI_BASE_TAG}...${ASAHI_TAG}.diff
			-> linux-${ASAHI_BASE_TAG}..${ASAHI_TAG}.diff
	"
fi

KV_FULL="${PVR/_p/-asahi-}"
S="${WORKDIR}/linux-${KV_FULL}"

KEYWORDS="~amd64 ~arm64"

DEPEND="
	${DEPEND}
	dev-util/bindgen
"

UNIPATCH_STRICTORDER="yes"
UNIPATCH_LIST="
	${FILESDIR}/${PN}-7.0-config-gentoo-Drop-RANDSTRUCT-from-GENTOO_KERNEL_SEL.patch
	${FILESDIR}/${PN}-7.1.8-drop-kspp-mte.patch
	${DISTDIR}/linux-${ASAHI_BASE_TAG}.diff
"
if [ ${ASAHI_BASE_TAG} != ${ASAHI_TAG} ]; then
	UNIPATCH_LIST+="
		${DISTDIR}/linux-${ASAHI_BASE_TAG}..${ASAHI_TAG}.diff
	"
fi

pkg_pretend() {
	CHECKREQS_DISK_BUILD="4G"
	check-reqs_pkg_pretend
}

src_prepare() {
	kernel-2_src_prepare
	rm "${S}/tools/testing/selftests/tc-testing/action-ebpf"
}

pkg_postinst() {
	einfo "For more information about Asahi Linux please visit ${HOMEPAGE},"
	einfo "or consult the Wiki at https://github.com/AsahiLinux/docs/wiki."
	kernel-2_pkg_postinst
}
