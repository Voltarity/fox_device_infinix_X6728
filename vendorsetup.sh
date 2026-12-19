#!/bin/bash
#
# This software is released under GPL version 3 or any later version.
# See <http://www.gnu.org/licenses/>.
#
# Please maintain this if you use this script or any part of it.
#

device_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
workspace_root="$(cd "${device_dir}/../../.." && pwd)"
patch_files=(
	"${device_dir}/patches/01-patch-vibration.patch"
	"${device_dir}/patches/02-patch-health-hal.patch"
	"${device_dir}/patches/03-patch-flashlight.patch"
)

export ALLOW_MISSING_DEPENDENCIES=true

if ! command -v patch >/dev/null 2>&1; then
	echo "[X6728] Missing required command: patch"
else
	for patch_file in "${patch_files[@]}"; do
		patch_name="$(basename "${patch_file}")"
		if [ ! -f "${patch_file}" ]; then
			echo "[X6728] Missing patch: ${patch_file}"
		elif (
			cd "${workspace_root}" &&
			patch -p1 -N --dry-run --silent < "${patch_file}" >/dev/null 2>&1
		); then
			if (
				cd "${workspace_root}" &&
				patch -p1 -N --silent < "${patch_file}" >/dev/null 2>&1
			); then
				echo "[X6728] Applied patch: ${patch_name}"
			else
				echo "[X6728] Failed to apply patch: ${patch_name}"
			fi
		else
			echo "[X6728] Patch already applied or not applicable: ${patch_name}"
		fi
	done
fi

unset device_dir workspace_root patch_files patch_file patch_name
