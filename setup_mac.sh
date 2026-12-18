#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v flutter >/dev/null 2>&1; then
  echo "未找到 Flutter。请先安装 Flutter SDK，确认终端输入 flutter doctor 可运行。"
  echo "https://docs.flutter.dev/install"
  exit 1
fi
if [ ! -d web ] || [ ! -d android ] || [ ! -d ios ]; then
  echo "创建缺少的平台工程目录（不会使用 --overwrite）..."
  flutter create --project-name goodoc_v2 --platforms=web,android,ios,macos --no-pub .
fi
python3 scripts/patch_platforms.py
flutter pub get
printf '\n环境准备完成。\n终端一: cd mock_server && npm install && npm start\n终端二: flutter run -d chrome --web-port=8080\n'
