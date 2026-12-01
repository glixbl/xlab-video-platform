#!/bin/bash
# 下载 X Lab 视频平台安装包的全部分卷并校验（支持断点续传，中断后重新执行即可）。
# 用法：bash download.sh [版本，默认 r7.7] [保存目录，默认当前目录]
set -euo pipefail
TAG=${1:-r7.7}; DIR=${2:-.}
BASE=https://github.com/glixbl/xlab-video-platform/releases/download/$TAG
mkdir -p "$DIR" && cd "$DIR"
curl -fL --retry 5 -o SHA256SUMS "$BASE/SHA256SUMS"
while read -r sum name; do
  if [ -f "$name" ] && echo "$sum  $name" | sha256sum -c --quiet 2>/dev/null; then echo "已下载 $name"; continue; fi
  echo "下载 $name"
  curl -fL --retry 10 --retry-delay 10 -C - -o "$name" "$BASE/$name" || curl -fL --retry 10 -o "$name" "$BASE/$name"
done < SHA256SUMS
echo "校验全部分卷…"
sha256sum -c SHA256SUMS
echo "全部下载完成并校验通过。下一步：bash join.sh"
