#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

if [ "${#}" -ne 1 ] ; then
    echo "Usage: ${0} version"
    exit 1
fi

if ! [[ "${1}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version_new="${1}"
version_new_major="$(echo "${version_new}" | cut -d. -f1)"
version_new_minor="$(echo "${version_new}" | cut -d. -f2)"
version_new_build="$(echo "${version_new}" | cut -d. -f3)"
version_new_patch="$(echo "${version_new}" | cut -d. -f4)"
version_old="$(<"${release_directory}/../Project/version.txt")"
version_old_major="$(echo "${version_old}" | cut -d. -f1)"
version_old_minor="$(echo "${version_old}" | cut -d. -f2)"
version_old_build="$(echo "${version_old}" | cut -d. -f3)"
version_old_patch="$(echo "${version_old}" | cut -d. -f4)"

#-----------------------------------------------------------------------
# Processing versions with dots
files_dot=(
    "${release_directory}/../Project/version.txt"
    "${release_directory}/../Project/Mac/Info.plist"
    "${release_directory}/../Source/Common/config.h"
    "${release_directory}/../Source/Install/MOV_MetaEdit_GUI_Windows_i386.nsi"
    "${release_directory}/../Source/Install/MOV_MetaEdit_GUI_Windows_x64.nsi"
)

for file in "${files_dot[@]}" ; do
   sed -i "s/${version_old//./\\.}/${version_new}/g" "${file}"
done

#-----------------------------------------------------------------------
# OBS packaging files (.spec, .dsc, PKGBUILD)
movmetaedit_spec="${release_directory}/../Project/OBS/movmetaedit.spec"
sed -i "s/%global movmetaedit_version\(\s\+\)[0-9.-]\+/%global movmetaedit_version\1${version_new}/" "${movmetaedit_spec}"

movmetaedit_dsc="${release_directory}/../Project/OBS/movmetaedit.dsc"
sed -i "s/^Version: [0-9.-]\+/Version: ${version_new}-1/" "${movmetaedit_dsc}"
sed -i "s/^DEBTRANSFORM-TAR: movmetaedit_[0-9.-]\+\.tar\.xz/DEBTRANSFORM-TAR: movmetaedit_${version_new}.tar.xz/" "${movmetaedit_dsc}"

movmetaedit_pkgbuild="${release_directory}/../Project/OBS/PKGBUILD"
sed -i "s/^pkgver=[0-9.-]\+/pkgver=${version_new}/" "${movmetaedit_pkgbuild}"

#-----------------------------------------------------------------------
# Processing rc version4
files_rc=(
    "${release_directory}/../Project/Qt/movmetaedit-gui.rc"
)

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major}\.${version_old_minor}\.${version_old_build:-0}\.${version_old_patch:-0}/${version_new_major}.${version_new_minor}.${version_new_build:-0}.${version_new_patch:-0}/g" "${file}"
done

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major},${version_old_minor},${version_old_build:-0},${version_old_patch:-0}/${version_new_major},${version_new_minor},${version_new_build:-0},${version_new_patch:-0}/g" "${file}"
done

#-----------------------------------------------------------------------
# Processing nsi VERSION4
files_nsi=(
    "${release_directory}/../Source/Install/MOV_MetaEdit_GUI_Windows_i386.nsi"
    "${release_directory}/../Source/Install/MOV_MetaEdit_GUI_Windows_x64.nsi"
)

if [ -n "${version_new_patch}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}"/g' \
    "${files_nsi[@]}"
elif [ -n "${version_new_build}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0"/g' \
    "${files_nsi[@]}"
else
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0.0"/g' \
    "${files_nsi[@]}"
fi

#-----------------------------------------------------------------------
# Processing metainfo.xml version and date
date_YYYY_MM_DD="$(LC_ALL=C date -u +%Y-%m-%d)"
sed -i "s/<release version=\"[0-9.]*\" date=\"[0-9-]*\" \/>/<release version=\"${version_new}\" date=\"${date_YYYY_MM_DD}\" \/>/" "${release_directory}/../Project/Qt/movmetaedit-gui.metainfo.xml"

#-----------------------------------------------------------------------
# Update changelogs
date_rfc2822="$(LC_ALL=C date -u -R)"
debian_changelog="${release_directory}/../debian/changelog"
cat - <<EOF > "${debian_changelog}.new"
movmetaedit (${version_new}-1) stable; urgency=medium

  * Update to version ${version_new}
  * See History.txt for more info

 -- MediaArea CI <info@mediaarea.net>  ${date_rfc2822}

EOF

sed -i "1e cat ${debian_changelog}.new" "${debian_changelog}"
rm -f "${debian_changelog}.new"

date_rpm="$(LC_ALL=C date -u '+%a %b %e %Y' | sed 's/  / /g')"
rpm_changelog="${release_directory}/../Project/OBS/movmetaedit.changes"
cat - <<EOF > "${rpm_changelog}.new"
* ${date_rpm} MediaArea CI <info@mediaarea.net> - ${version_new}
- Version ${version_new}
- See History.txt for more info

EOF

sed -i "1e cat ${rpm_changelog}.new" "${rpm_changelog}"
rm -f "${rpm_changelog}.new"
