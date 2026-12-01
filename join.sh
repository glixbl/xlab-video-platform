#!/bin/bash
# 校验分卷并合并解压成安装包文件夹。默认边解压边删除已用完的分卷，磁盘只需要约 1 倍安装包的空间；
# 想保留分卷就加 --keep（需要约 2 倍空间）。
# 用法：bash join.sh [--keep] [解压到的目录，默认当前目录]
set -euo pipefail
KEEP=0; [ "${1:-}" = --keep ] && { KEEP=1; shift; }
DEST=${1:-.}
[ -f SHA256SUMS ] || { echo "请在放分卷的目录里运行（要有 SHA256SUMS）"; exit 1; }
echo "校验分卷…"; sha256sum -c --quiet SHA256SUMS
mkdir -p "$DEST"
awk '{print $2}' SHA256SUMS | sort | while read -r p; do cat "$p"; [ $KEEP = 1 ] || rm -f "$p"; done | tar xf - -C "$DEST"
echo "完成。安装包在：$(cd "$DEST" && pwd)/$(ls -d "$DEST"/xlab-bundle-* | head -1 | xargs basename)"
echo "打开这个文件夹，双击「安装 X Lab 视频平台」开始安装（详见文件夹里的安装说明）。"
