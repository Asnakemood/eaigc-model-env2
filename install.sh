#!/usr/bin/env bash
# 合并分片并安装到 E-AIGC 引擎的 models/ 目录
# 用法：./install.sh [/path/to/eaigc/engine/models]
set -euo pipefail
MODEL="env2"
EXPECT="cb66b5a8c6027bbc79c2e27fb27bb759e919b609b60d61cdf158c76c0c608bd6"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HERE/../eaigc/engine/models}"
DEST="$TARGET/$MODEL"
mkdir -p "$DEST"
echo "合并分片 -> $DEST/pytorch_model.bin"
cat "$HERE/$MODEL"/pytorch_model.bin.part-* > "$DEST/pytorch_model.bin"
GOT="$(sha256sum "$DEST/pytorch_model.bin" | cut -d' ' -f1)"
if [ "$GOT" != "$EXPECT" ]; then
  echo "校验失败：期望 $EXPECT，实际 $GOT" >&2
  rm -f "$DEST/pytorch_model.bin"
  exit 1
fi
cp "$HERE/$MODEL"/*.json "$DEST"/ 2>/dev/null || true
[ -f "$HERE/$MODEL/vocab.json" ] && cp "$HERE/$MODEL/vocab.json" "$HERE/$MODEL/merges.txt" "$DEST"/
echo "完成，sha256 校验通过。"
