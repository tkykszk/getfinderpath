#!/bin/zsh
# Finder で選んだ項目のパスをクリップボードへ入れる。
#   引数: 選んだ項目のフルパス（複数可）
#   環境変数 GFP_MODE=tilde のとき、$HOME で始まる部分を ~ に置き換える。
# 複数のときは改行区切り。最後の行の後ろには改行を付けない。

# Automator から呼ばれると LANG が空で、pbcopy が日本語のファイル名を文字化けさせる。
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

out=""
for f in "$@"; do
  if [[ "$GFP_MODE" == tilde ]]; then
    if [[ "$f" == "$HOME" ]]; then
      f="~"
    elif [[ "$f" == "$HOME/"* ]]; then
      f="~${f#$HOME}"
    fi
  fi
  out+="$f"$'\n'
done

printf '%s' "${out%$'\n'}" | /usr/bin/pbcopy
