#!/bin/bash
# App Store 截图批量采集（PRD §14.3 的 6 张，中英各一套）。
#
# 用法：
#   bash scripts/capture_appstore_shots.sh            # 全部 6 屏 × 中英
#   SCREENS="card privacy" bash scripts/capture_appstore_shots.sh
#
# 每屏一次 flutter run（--dart-define 变了就得重编），等 app.start 后取一张
# 模拟器截图，落到 screenshots/appstore/raw-<lang>-<screen>.png。
# 之后由 scripts/compose_appstore_shots.py 合成成 App Store 尺寸的成图。
set -uo pipefail

cd "$(dirname "$0")/.."

DEVICE_ID="${DEVICE_ID:-CDEECD5B-7DEE-4B63-9FA1-35FCA6D4A8F0}"
OUT_DIR="${OUT_DIR:-$(cd .. && pwd)/screenshots/appstore}"
SCREENS="${SCREENS:-mood quick wizard card wheel privacy}"
LANGS="${LANGS:-zh en}"
BOOT_WAIT="${BOOT_WAIT:-8}"

mkdir -p "$OUT_DIR"

if ! xcrun simctl list devices | grep -q "$DEVICE_ID.*Booted"; then
  echo "· 启动模拟器 $DEVICE_ID"
  xcrun simctl boot "$DEVICE_ID" || true
  sleep 12
fi

for lang in $LANGS; do
  for screen in $SCREENS; do
    out="$OUT_DIR/raw-${lang}-${screen}.png"
    log="/tmp/appshot-${lang}-${screen}.log"
    echo "· $lang / $screen"

    flutter run --machine -d "$DEVICE_ID" \
      -t lib/preview/appstore_preview.dart \
      --dart-define=SCREEN="$screen" \
      --dart-define=LANG="$lang" >"$log" 2>&1 &
    run_pid=$!

    started=0
    for _ in $(seq 1 180); do
      if grep -q '"event":"app.started"' "$log" 2>/dev/null; then
        started=1
        break
      fi
      if ! kill -0 "$run_pid" 2>/dev/null; then
        break
      fi
      sleep 1
    done

    if [ "$started" = "1" ]; then
      sleep "$BOOT_WAIT"
      xcrun simctl io booted screenshot "$out" >/dev/null
      echo "  → $out"
    else
      echo "  ! 启动失败，日志：$log"
      tail -5 "$log" | cut -c1-200
    fi

    kill "$run_pid" 2>/dev/null
    pkill -f "flutter_tools.*appstore_preview" 2>/dev/null
    wait "$run_pid" 2>/dev/null
    sleep 2
  done
done

echo "完成。原始截图在 $OUT_DIR"
