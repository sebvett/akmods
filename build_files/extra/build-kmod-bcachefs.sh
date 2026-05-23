#!/usr/bin/bash

set ${CI:+-x} -euo pipefail

ARCH="$(rpm -E '%_arch')"
KERNEL="$(rpm -q "${KERNEL_NAME}" --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')"
RELEASE="$(rpm -E '%fedora')"

cp /tmp/ublue-os-akmods-addons/rpmbuild/SOURCES/_copr_ublue-os-akmods.repo /etc/yum.repos.d/

### BUILD bcachefs (succeed or fail-fast with debug output)
dnf install -y \
    akmod-bcachefs-*.fc"${RELEASE}"."${ARCH}"
akmods --force --kernels "${KERNEL}" --kmod bcachefs
modinfo /usr/lib/modules/"${KERNEL}"/extra/bcachefs/bcachefs.ko.xz > /dev/null \
|| (find /var/cache/akmods/bcachefs/ -name \*.log -print -exec cat {} \; && exit 1)

mkdir -p /var/cache/rpms/extra
dnf download --destdir /var/cache/rpms/extra \
    bcachefs-kmod-common

rm -f /var/cache/rpms/extra/*.src.rpm

rm -f /etc/yum.repos.d/_copr_ublue-os-akmods.repo
