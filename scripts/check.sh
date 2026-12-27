#!/bin/bash
# 检查 macOS 自带小鹤双拼的配置，以及「自定义短语 zx → 抓」是否存在。
set -u

echo "== 系统双拼设置 =="
defaults read com.apple.inputmethod.CoreChineseEngineFramework 2>/dev/null \
  | grep -E 'shuangpinLayout|fuzzyPinyinEnabled|fuzzyPinyinPairs|pinyinDialect' || true

echo
echo "== 小鹤双拼布局对照 =="
cat <<'EOF'
小鹤双拼：zh → V，z → Z，ua → X
抓 (zhuā) 标准编码：vx
EOF

echo
echo "== 自定义短语 zx → 抓 =="
DB="$HOME/Library/KeyboardServices/TextReplacements.db"
if [ -f "$DB" ]; then
  sqlite3 "$DB" "SELECT ZSHORTCUT || ' -> ' || ZPHRASE FROM ZTEXTREPLACEMENTENTRY WHERE ZSHORTCUT = 'zx';"
else
  echo "未找到 $DB"
fi
