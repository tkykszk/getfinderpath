#!/bin/zsh
# Double-click to add "Copy Path" to the Finder context menu. / ダブルクリックで右クリックメニューに「パスをコピー」を追加する。
cd "${0:A:h}" || exit 1
DEST="$HOME/Library/Services"
mkdir -p "$DEST"
# 古い版（日本語のファイル名）が残っていれば消す
rm -rf "$DEST/パスをコピー.workflow" "$DEST/パスをコピー（~ 形式）.workflow"
for wf in dist/*.workflow; do
  name="${wf:t}"
  title=$(plutil -extract NSServices.0.NSMenuItem.default raw "$wf/Contents/Info.plist")
  rm -rf "$DEST/$name"
  cp -R "$wf" "$DEST/"
  # ダウンロードした場合に付く「インターネットから来た」印を外す（残っているとメニューに出ないことがある）
  xattr -dr com.apple.quarantine "$DEST/$name" 2>/dev/null
  # 右クリックメニューとサービスメニューに出す設定をオンにする
  defaults write pbs NSServicesStatus -dict-add "\"(null) - $title - runWorkflowAsService\"" \
    '{ presentation_modes = { ContextMenu = 1; FinderPreview = 1; ServicesMenu = 1; TouchBar = 1; }; }'
  echo "Installed: $title"
done
# サービスの一覧を作り直し、Finder を開き直してメニューに反映する
/System/Library/CoreServices/pbs -flush 2>/dev/null
/System/Library/CoreServices/pbs -update 2>/dev/null
killall Finder 2>/dev/null
# 完了の画面は、Mac の第一言語が日本語なら日本語、それ以外は英語で出す
if defaults read -g AppleLanguages | sed -n 2p | grep -q '"ja'; then
  msg='インストールしました。\n\nFinder でファイルを右クリック → メニュー下部の「パスをコピー」'
else
  msg='Installed.\n\nRight-click a file in Finder → “Copy Path” at the bottom of the menu.'
fi
[[ -n $GFP_NO_DIALOG ]] || osascript -e "display dialog \"$msg\" buttons {\"OK\"} default button 1 with title \"getfinderpath\"" >/dev/null
