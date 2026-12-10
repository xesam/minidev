#!/bin/bash
# 解析 skill 真实目录（跟随符号链接），输出仓库根路径（claims 在 wiki/claims）
REAL_DIR=$(cd -P "$(dirname "$0")" && pwd)
# skill 收纳在 skills/minidev-add-wiki/ 下，仓库根在上两级
REPO_DIR="$REAL_DIR/../.."
cd -P "$REPO_DIR" && pwd
