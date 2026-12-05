# Developer notes

## Layout

| Path | What it is |
|---|---|
| `src/copy_path.sh` | The script each menu item runs. Formats the paths and pipes them to `pbcopy`. `GFP_MODE=tilde` replaces a leading `$HOME` with `~`. |
| `src/build.py` | Generates `dist/*.workflow` (Automator service bundles) from `copy_path.sh`. |
| `dist/` | Build output, committed so `Install.command` works from a clone. Do not edit by hand. |
| `Install.command` / `Uninstall.command` | Double-click installers for users who do not use Homebrew. |
| `scripts/release.sh` | Builds the release zips, creates the GitHub release, and bumps the cask. |
| Homebrew cask | Lives in [tkykszk/homebrew-tap](https://github.com/tkykszk/homebrew-tap) at `Casks/getfinderpath.rb`. |

## Build

```sh
python src/build.py
```

The user's Mac does not need Python; only the generated `dist/` is installed.

## Add a language

Add the translation to `ACTIONS` in `src/build.py`, then rebuild:

```python
("CopyPath", "full", {"en": "Copy Path", "ja": "パスをコピー", "fr": "Copier le chemin"}),
```

The `en` name becomes the default title in `Info.plist`; every language gets
`Contents/Resources/<lang>.lproj/ServicesMenu.strings`. Do not change the `en`
names lightly: they are also the keys of the `pbs` `NSServicesStatus` entries
written by `Install.command` and the cask.

## Release

```sh
scripts/release.sh 0.3.0 --dry-run   # build and inspect the zips only
scripts/release.sh 0.3.0             # tag, GitHub release, cask bump
```

The working tree must be clean. Users then update with `brew upgrade --cask getfinderpath`.

## Design notes (macOS 27)

- **Send type.** The services use `NSSendTypes = [NSFilenamesPboardType]` with
  `NSRequiredContext = {NSTextContent: FilePath}` (the same as iTerm2). With
  `NSSendFileTypes`, Finder moves the item into the **Quick Actions ▸** submenu,
  where it stays hidden until the user enables it under **Customize…**.
- **Enable state.** The installers write
  `NSServicesStatus["(null) - <en title> - runWorkflowAsService"]` in the `pbs`
  domain with `ContextMenu = 1`, then run `pbs -update`.
- **ASCII bundle names.** `CopyPath.workflow` / `CopyPathTilde.workflow`.
  Japanese file names change Unicode normalization when they go through zip
  or Homebrew, and the cask's `service` names would stop matching.
- **Encoding.** `copy_path.sh` sets `LANG`/`LC_ALL` to UTF-8. Automator starts
  the script with an empty locale, and `pbcopy` then garbles non-ASCII names.
- **Homebrew 7 cask.** `postflight_steps` run in a sandbox. Writing the `pbs`
  preferences needs `writable_base: :home, writable_paths: ["Library/Preferences"]`.
  The sandbox cannot remove `com.apple.quarantine`; the services work with it.
- **Testing without Finder.** Invoke a service through the Services API (keep
  the caller alive, the service runs asynchronously):

  ```sh
  osascript -l JavaScript -e '
  ObjC.import("AppKit");
  const pb = $.NSPasteboard.pasteboardWithUniqueName;
  pb.declareTypesOwner($(["NSFilenamesPboardType"]), null);
  pb.setPropertyListForType($(["/etc/hosts"]), "NSFilenamesPboardType");
  $.NSPerformService("Copy Path", pb); delay(8);'
  pbpaste
  ```

## Distribution under Opusify

Signing, notarization, and any Mac App Store release use the **Opusify** Apple
Developer Program team. The planned App Store version is a small sandboxed
Swift app that declares the same `NSServices` in its own `Info.plist`.
