# getfinderpath

Copy file and folder paths from the Finder context menu (macOS).
Finder の右クリックメニューから、ファイルやフォルダのパスをコピーします（macOS）。

| Menu / メニュー | Copied text / コピーされる文字 |
|---|---|
| Copy Path / パスをコピー | `/Users/you/Documents/a.txt` |
| Copy Path (~) / パスをコピー（~ 形式） | `~/Documents/a.txt` |

![Finder context menu with Copy Path and Copy Path (~)](docs/images/finder-menu.png)

- Multiple items are copied one per line. / 複数選択すると、1 行に 1 つずつコピーします。
- Menu names follow the system language (English, Japanese). / メニューの名前は Mac の言語設定に合わせて切り替わります（英語・日本語）。
- No extra permissions (Accessibility, Full Disk Access) are needed. / アクセシビリティやフルディスクアクセスの許可は要りません。

## Install / インストール

### Homebrew (recommended / おすすめ)

```sh
brew install --cask tkykszk/tap/getfinderpath
```

Update / 更新: `brew upgrade --cask getfinderpath`
Uninstall / アンインストール: `brew uninstall --cask getfinderpath`

### Manual / 手作業

1. Download `getfinderpath-manual-<version>.zip` from [Releases](https://github.com/tkykszk/getfinderpath/releases) and unzip it.
   [Releases](https://github.com/tkykszk/getfinderpath/releases) から `getfinderpath-manual-<version>.zip` をダウンロードして展開します。
2. Double-click `Install.command`. / `Install.command` をダブルクリックします。

The first time, macOS may say the developer cannot be verified. Right-click `Install.command` → **Open** → **Open**.
On macOS 15 or later, if there is no Open button, go to **System Settings → Privacy & Security** and click **Open Anyway**.

初回は「開発元を確認できない」と表示されることがあります。`Install.command` を右クリック →「開く」→「開く」を選んでください。
macOS 15 以降で「開く」ボタンが無いときは、「システム設定 → プライバシーとセキュリティ」の「このまま開く」を押してください。

To uninstall, double-click `Uninstall.command`. / アンインストールは `Uninstall.command` をダブルクリックします。

## Usage / 使い方

Right-click files or folders in Finder and choose **Copy Path** or **Copy Path (~)** near the bottom of the menu.
If many services are installed, macOS groups them under **Services ▸** (as in the screenshot above).

Finder でファイルやフォルダを右クリックし、メニューの下のほうにある「パスをコピー」または「パスをコピー（~ 形式）」を選びます。
サービスが多い Mac では、macOS がまとめて「サービス ▸」の中に表示します（上の画像の例）。

## Troubleshooting / メニューに出ないとき

Right after installing or upgrading, macOS needs a few seconds (about 15) to register the menu items. If nothing is copied, wait a moment and try again.
インストールや更新の直後は、macOS がメニューを登録するまで数秒（15 秒ほど）かかります。何もコピーされないときは、少し待ってからもう一度試してください。

Open **System Settings → Keyboard → Keyboard Shortcuts → Services** and turn on both items.
「システム設定 → キーボード → キーボードショートカット → サービス」で、2 つにチェックを入れてください。

## License

MIT. See [LICENSE](LICENSE). Developer notes: [DEVELOPER.md](DEVELOPER.md).
