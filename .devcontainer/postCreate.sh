#!/bin/sh
set -eu
#set -euo pipefail

echo "[postCreate] start"
echo "[postCreate] whoami=$(whoami)"
echo "[postCreate] pwd=$(pwd)"
echo "[postCreate] listing .devcontainer:"
ls -la .devcontainer || true

GODOT_TEMPLATES_DIR="${GODOT_TEMPLATES_DIR:-4.6.stable}"

mkdir -p "${HOME}/.local/share/godot/export_templates/${GODOT_TEMPLATES_DIR}"

# /opt/godot-templates には tpz を展開した中身が入っている想定
# よくある構造: templates/* が直下にある
if [ -d "/opt/godot-templates/templates" ]; then
  cp -a /opt/godot-templates/templates/* \
    "${HOME}/.local/share/godot/export_templates/${GODOT_TEMPLATES_DIR}/"
else
  # 構造差異があっても一旦全部コピー
  cp -a /opt/godot-templates/* \
    "${HOME}/.local/share/godot/export_templates/${GODOT_TEMPLATES_DIR}/"
fi

# 動作確認（バージョン表示）
godot --version
echo "Export templates installed to: ${HOME}/.local/share/godot/export_templates/${GODOT_TEMPLATES_DIR}"

echo "[postCreate] done"
