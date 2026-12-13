#!/bin/sh
# update-kernel.sh —— 从内核仓库取指定 Image.gz 覆盖 prebuilts/kernel 并写 manifest
# 用法: sh scripts/update-kernel.sh <Image.gz 路径> <kernel-repo commit>
set -e
SRC="${1:?need Image.gz path}"
COMMIT="${2:-unknown}"
test -f "$SRC" || { echo "no such file: $SRC"; exit 1; }
if command -v gzip >/dev/null 2>&1; then gzip -t "$SRC"; fi
cp "$SRC" prebuilts/kernel
MD5=$(md5sum prebuilts/kernel | cut -d' ' -f1)
SIZE=$(wc -c < prebuilts/kernel | tr -d ' ')
cat > prebuilts/KERNEL-MANIFEST <<EOF
source_commit=${COMMIT}
image_md5=${MD5}
image_size=${SIZE}
updated=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF
cat prebuilts/KERNEL-MANIFEST
