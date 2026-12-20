#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version="$(<"${release_directory}/../Project/version.txt")"

temp_directory="$(mktemp -d)"
trap 'rm -rf -- "${temp_directory}"' EXIT

#-----------------------------------------------------------------------
# Source archives
pushd "${temp_directory}"
    cp -r "${release_directory}/.." movmetaedit

    # Remove what is not wanted
    rm -rf movmetaedit/.git*
    rm -rf movmetaedit/.cvs*
    rm -rf movmetaedit/Release/source
    rm -rf movmetaedit/Release/obs

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "movmetaedit_${version}.tar.gz" movmetaedit
    BZIP=-9 tar -cj --owner=root --group=root -f "movmetaedit_${version}.tar.bz2" movmetaedit
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "movmetaedit_${version}.tar.xz" movmetaedit
    7za a -t7z -mx=9 -bd "movmetaedit_${version}.7z" movmetaedit
popd

#-----------------------------------------------------------------------
# Unix CLI archives
pushd "${temp_directory}"
    cp -r "${release_directory}/.." MOVMetaEdit_CLI_GNU_FromSource

    pushd MOVMetaEdit_CLI_GNU_FromSource
        # Script preparation
        mv Project/GNU/CLI/AddThisToRoot_CLI_compile.sh CLI_Compile.sh
        chmod +x CLI_Compile.sh
        chmod +x Project/GNU/CLI/autogen.sh
        chmod +x Project/Mac/BR_extension_CLI.sh
        chmod +x Project/Mac/mkdmg.sh

        # Autotools
        pushd Project/GNU/CLI
            ./autogen.sh
        popd

        # Remove what is not wanted
        rm -rf .git*
        rm -rf .cvs*
        rm -rf Release/source
        rm -rf Release/obs
        rm -rf debian
        rm -rf Project/Qt
        rm -rf Project/MSVC2022
        rm -rf Project/OBS
        rm -f Project/Mac/*_GUI.sh
        rm -rf Source/GUI
        rm -rf Source/Install
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.gz" MOVMetaEdit_CLI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.bz2" MOVMetaEdit_CLI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.xz" MOVMetaEdit_CLI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# Unix GUI archives
pushd "${temp_directory}"
    cp -r "${release_directory}/.." MOVMetaEdit_GUI_GNU_FromSource

    pushd MOVMetaEdit_GUI_GNU_FromSource
        # Script preparation
        mv Project/Qt/AddThisToRoot_GUI_compile.sh GUI_Compile.sh
        chmod +x GUI_Compile.sh
        chmod +x Project/Qt/prepare
        chmod +x Project/Mac/BR_extension_GUI.sh
        chmod +x Project/Mac/mkdmg.sh

        # Remove what is not wanted
        rm -rf .git*
        rm -rf .cvs*
        rm -rf Release/source
        rm -rf Release/obs
        rm -rf debian
        rm -rf Project/GNU
        rm -rf Project/MSVC2022
        rm -rf Project/OBS
        rm -f Project/Mac/*_CLI.sh
        rm -rf Source/CLI
        rm -rf Source/Install
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.gz" MOVMetaEdit_GUI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.bz2" MOVMetaEdit_GUI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.xz" MOVMetaEdit_GUI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# Copy the source packages to the source directory
mkdir -p "${release_directory}/source"
cp "${temp_directory}/movmetaedit_${version}.tar.gz" "${release_directory}/source"
cp "${temp_directory}/movmetaedit_${version}.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/movmetaedit_${version}.tar.xz" "${release_directory}/source"
cp "${temp_directory}/movmetaedit_${version}.7z" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_CLI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/MOVMetaEdit_GUI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
