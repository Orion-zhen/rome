#!/bin/bash
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 初始化脚本 (init.sh)
# 功能：
# 1. 自动同步白霜拼音与雾凇拼音词库 (融合 scripts/init-dicts.sh)
# 2. 下载万象 LTS 简体语言模型
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT
DICT_DEST="$REPO_ROOT/dicts"

echo "🚀 开始初始化 Rome 输入法配置..."
echo "📂 项目根目录: $REPO_ROOT"
echo "📂 词库目录: $DICT_DEST"
echo "📂 临时缓存: $TEMP_DIR"
echo ""

# =======================================================
# 第一部分：词库同步 (逻辑源自 scripts/init-dicts.sh)
# =======================================================

# 1. 克隆白霜拼音
echo "❄️  [1/4] 正在拉取白霜拼音 (rime-frost)..."
git clone --depth 1 https://github.com/gaboolic/rime-frost.git "$TEMP_DIR/rime-frost"

echo "   → 同步核心词库..."
mkdir -p "$DICT_DEST"
cp -f "$TEMP_DIR/rime-frost/cn_dicts/8105.dict.yaml"  "$DICT_DEST/frost.8105.dict.yaml"
cp -f "$TEMP_DIR/rime-frost/cn_dicts/41448.dict.yaml" "$DICT_DEST/frost.41448.dict.yaml"
cp -f "$TEMP_DIR/rime-frost/cn_dicts/base.dict.yaml"  "$DICT_DEST/frost.base.dict.yaml"
cp -f "$TEMP_DIR/rime-frost/cn_dicts/ext.dict.yaml"   "$DICT_DEST/frost.ext.dict.yaml"

echo "   → 同步细胞词库..."
for file in "$TEMP_DIR/rime-frost/cn_dicts_cell"/*.dict.yaml; do
  filename=$(basename "$file")
  cp -f "$file" "$DICT_DEST/frost_cell.${filename}"
done

# 2. 克隆雾凇拼音
echo ""
echo "🧊 [2/4] 正在拉取雾凇拼音 (rime-ice)..."
git clone --depth 1 https://github.com/iDvel/rime-ice.git "$TEMP_DIR/rime-ice"

echo "   → 同步腾讯词库和杂项..."
cp -f "$TEMP_DIR/rime-ice/cn_dicts/tencent.dict.yaml" "$DICT_DEST/rime_ice.tencent.dict.yaml"
cp -f "$TEMP_DIR/rime-ice/cn_dicts/others.dict.yaml"  "$DICT_DEST/rime_ice.others.dict.yaml"

echo "   → 同步英文词库..."
cp -f "$TEMP_DIR/rime-ice/en_dicts/en.dict.yaml"     "$DICT_DEST/rime_ice.en.dict.yaml"
cp -f "$TEMP_DIR/rime-ice/en_dicts/en_ext.dict.yaml" "$DICT_DEST/rime_ice.en_ext.dict.yaml"

echo "   → 同步 OpenCC 数据..."
mkdir -p "$REPO_ROOT/opencc"
cp -rf "$TEMP_DIR/rime-ice/opencc"/. "$REPO_ROOT/opencc/" 2>/dev/null || true

echo "   → 同步中英混输词库..."
[ -f "$TEMP_DIR/rime-ice/cn_dicts/cn_en.txt" ] && cp -f "$TEMP_DIR/rime-ice/cn_dicts/cn_en.txt" "$DICT_DEST/rime_ice.cn_en.txt" || true

# 3. 清理旧文件
echo ""
echo "🧹 [3/4] 清理旧的词库文件..."
rm -f "$DICT_DEST/rime_ice.8105.dict.yaml"
rm -f "$DICT_DEST/rime_ice.41448.dict.yaml"
rm -f "$DICT_DEST/rime_ice.base.dict.yaml"
rm -f "$DICT_DEST/rime_ice.ext.dict.yaml"

# =======================================================
# 第二部分：下载 Octagram 语言模型
# =======================================================
echo ""
echo "🧠 [4/4] 下载万象 LTS 简体语言模型..."
model="wanxiang-lts-zh-hans.gram"
curl -fL -o "$TEMP_DIR/$model" "https://github.com/amzxyz/rime-wanxiang-data/releases/download/LTS/$model"
mv -f "$TEMP_DIR/$model" "$REPO_ROOT/$model"

echo ""
echo "🎉 所有初始化步骤已完成！"
echo "   请重新部署 Rime 以使更改生效。"
