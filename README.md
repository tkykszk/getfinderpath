# パスをコピー（Finder 右クリック）

Finder でファイルやフォルダを右クリックすると、メニューの一番下（iTerm2 などのサービスが並ぶ欄）に出ます。選ぶとパスをクリップボードへコピーします。

| メニュー（英語 / 日本語） | コピーされる文字 |
|---|---|
| Copy Path / パスをコピー | `/Users/you/Documents/a.txt` |
| Copy Path (~) / パスをコピー（~ 形式） | `~/Documents/a.txt` |

メニューの名前は Mac の言語設定に合わせて切り替わります（英語・日本語）。
言語を足すときは `src/build.py` の `ACTIONS` に 1 項目足して `python src/build.py`。

複数選択したときは 1 行に 1 つ（改行区切り）。

## インストール

### Homebrew（おすすめ）

```
brew install --cask tkykszk/tap/getfinderpath
```

アンインストールは `brew uninstall --cask getfinderpath`。

### 手作業

`インストール.command` をダブルクリック。

- 追加の許可（アクセシビリティ・フルディスクアクセス）は要りません。
- ほかの Mac にダウンロードで渡した場合、初回だけ「開発元を確認できない」と出ます。
  そのときは `インストール.command` を **右クリック →「開く」→「開く」**。
  （macOS 15 以降でボタンが出ないときは「システム設定 → プライバシーとセキュリティ」の下の「このまま開く」）

メニューに出ないとき：「システム設定 → キーボード → キーボードショートカット → サービス」で 2 つにチェック。

### しくみのメモ（作り直す人向け）

受け取り形式を `NSSendTypes = NSFilenamesPboardType`（iTerm2 と同じ）にしている。
`NSSendFileTypes` にすると、Finder はこのメニューを「Quick Actions ▸」の中へ回し、
「Customize…」の設定でオンにするまで表示しない（macOS 27 で確認）。

## アンインストール

`アンインストール.command` をダブルクリック。

## 中身

- `src/copy_path.sh` … パスを整形して `pbcopy` する本体
- `src/build.py` … `dist/*.workflow`（クイックアクション）を生成（`python src/build.py`）
- `dist/` … 配布用の生成物（`CopyPath.workflow` / `CopyPathTilde.workflow`）。利用者の Mac に Python は不要
