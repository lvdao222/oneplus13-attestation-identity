#!/system/bin/sh
set -eu

RESETPROP="${RESETPROP:-/data/adb/ksu/bin/resetprop}"
TOOL="${1:-/data/local/tmp/KmInstallKeybox-cnprops}"

if [ "$(getprop ro.boot.prjname)" != "23821" ]; then
  echo "This script is only for OnePlus 13 project 23821." >&2
  exit 1
fi

if [ ! -x "$TOOL" ]; then
  echo "Executable tool not found: $TOOL" >&2
  exit 1
fi

cleanup() {
  "$RESETPROP" -d ro.rkp.cn.brand_ >/dev/null 2>&1 || true
  "$RESETPROP" -d ro.rkp.cn.device_ >/dev/null 2>&1 || true
  "$RESETPROP" -d ro.rkp.cn.name_ >/dev/null 2>&1 || true
  "$RESETPROP" -d ro.rkp.cn.manufacturer_ >/dev/null 2>&1 || true
  "$RESETPROP" -d ro.rkp.cn.model_ >/dev/null 2>&1 || true
}

trap cleanup EXIT

"$RESETPROP" -n ro.rkp.cn.brand_ OnePlus
"$RESETPROP" -n ro.rkp.cn.device_ OP5D0DL1
"$RESETPROP" -n ro.rkp.cn.name_ PJZ110
"$RESETPROP" -n ro.rkp.cn.manufacturer_ OnePlus
"$RESETPROP" -n ro.rkp.cn.model_ PJZ110

LD_LIBRARY_PATH=/vendor/lib64/hw \
  "$TOOL" Keybox_file Device_ID true rkp
