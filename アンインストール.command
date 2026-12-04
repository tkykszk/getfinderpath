#!/bin/zsh
# ダブルクリックで「パスをコピー」を右クリックメニューから外す。
rm -rf "$HOME/Library/Services/CopyPath.workflow" "$HOME/Library/Services/CopyPathTilde.workflow" \
       "$HOME/Library/Services/パスをコピー.workflow" "$HOME/Library/Services/パスをコピー（~ 形式）.workflow"
for title in "パスをコピー" "パスをコピー（~ 形式）"; do
  tmp=$(mktemp)
  defaults export pbs "$tmp" && plutil -remove "NSServicesStatus.(null) - $title - runWorkflowAsService" "$tmp" 2>/dev/null && defaults import pbs "$tmp"
  rm -f "$tmp"
done
/System/Library/CoreServices/pbs -flush 2>/dev/null
/System/Library/CoreServices/pbs -update 2>/dev/null
killall Finder 2>/dev/null
[[ -n $GFP_NO_DIALOG ]] || osascript -e 'display dialog "アンインストールしました。" buttons {"OK"} default button 1 with title "パスをコピー"' >/dev/null
