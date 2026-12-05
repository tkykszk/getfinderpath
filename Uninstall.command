#!/bin/zsh
# Double-click to remove "Copy Path" from the Finder context menu. / ダブルクリックで「パスをコピー」を外す。
rm -rf "$HOME/Library/Services/CopyPath.workflow" "$HOME/Library/Services/CopyPathTilde.workflow" \
       "$HOME/Library/Services/パスをコピー.workflow" "$HOME/Library/Services/パスをコピー（~ 形式）.workflow"
# 現在の名前（英語）と、v0.1.0 までの名前（日本語）の両方を消す
for title in "Copy Path" "Copy Path (~)" "パスをコピー" "パスをコピー（~ 形式）"; do
  tmp=$(mktemp)
  defaults export pbs "$tmp" && plutil -remove "NSServicesStatus.(null) - $title - runWorkflowAsService" "$tmp" 2>/dev/null && defaults import pbs "$tmp"
  rm -f "$tmp"
done
/System/Library/CoreServices/pbs -flush 2>/dev/null
/System/Library/CoreServices/pbs -update 2>/dev/null
killall Finder 2>/dev/null
[[ -n $GFP_NO_DIALOG ]] || osascript -e 'display dialog "Uninstalled. / アンインストールしました。" buttons {"OK"} default button 1 with title "getfinderpath"' >/dev/null
