"""Finder のクイックアクション（.workflow）を dist/ に生成する。

使い方: python src/build.py
生成物は利用者の Mac では Python なしで Install.command や Homebrew からコピーするだけで使える。
"""
import plistlib
import shutil
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIST = ROOT / "dist"
SCRIPT = (ROOT / "src" / "copy_path.sh").read_text(encoding="utf-8")

# (ファイル名, モード, {言語: メニューに出る名前})
# ファイル名は ASCII にする。zip や Homebrew を通すと日本語名は Unicode の正規化が変わり、名前が一致しなくなるため。
# "en" の名前が Info.plist の既定名になり、ほかの言語は ServicesMenu.strings で置き換える。
# 言語を足すときは、ここに 1 項目足すだけでよい。
ACTIONS = [
    ("CopyPath", "full", {"en": "Copy Path", "ja": "パスをコピー"}),
    ("CopyPathTilde", "tilde", {"en": "Copy Path (~)", "ja": "パスをコピー（~ 形式）"}),
]


def strings_file(key: str, value: str) -> str:
    esc = lambda t: t.replace("\\", "\\\\").replace('"', '\\"')  # noqa: E731
    return f'"{esc(key)}" = "{esc(value)}";\n'



def info_plist(menu_title: str) -> dict:
    return {
        "NSServices": [
            {
                "NSBackgroundColorName": "background",
                "NSIconName": "NSActionTemplate",
                "NSMenuItem": {"default": menu_title},
                "NSMessage": "runWorkflowAsService",
                # iTerm2 と同じ受け取り形式。Finder は NSSendFileTypes のワークフローを
                # 「Quick Actions」の中（設定でオンにしないと出ない）へ回し、
                # NSSendTypes のサービスは右クリックメニューの一番下に直接出す。
                "NSSendTypes": ["NSFilenamesPboardType"],
                "NSRequiredContext": {"NSTextContent": "FilePath"},
            }
        ]
    }


def document_wflow(mode: str) -> dict:
    # UUID は名前から決める。毎回ランダムにすると、中身が同じでもビルドのたびに差分が出る。
    uid = lambda role: str(uuid.uuid5(uuid.NAMESPACE_URL, f"getfinderpath/{mode}/{role}")).upper()  # noqa: E731
    command = f"export GFP_MODE={mode}\n" + SCRIPT
    arg = lambda i, name, default: {  # noqa: E731
        "default value": default,
        "name": name,
        "required": "0",
        "type": "0",
        "uuid": str(i),
    }
    action = {
        "AMAccepts": {"Container": "List", "Optional": True, "Types": ["com.apple.cocoa.path"]},
        "AMActionVersion": "2.0.3",
        "AMApplication": ["Automator"],
        "AMParameterProperties": {k: {} for k in ["COMMAND_STRING", "CheckedForUserDefaultShell", "inputMethod", "shell", "source"]},
        "AMProvides": {"Container": "List", "Types": ["com.apple.cocoa.path"]},
        "ActionBundlePath": "/System/Library/Automator/Run Shell Script.action",
        "ActionName": "Run Shell Script",
        "ActionParameters": {
            "COMMAND_STRING": command,
            "CheckedForUserDefaultShell": True,
            "inputMethod": 1,  # 1 = 引数として渡す
            "shell": "/bin/zsh",
            "source": "",
        },
        "BundleIdentifier": "com.apple.RunShellScript",
        "CFBundleVersion": "2.0.3",
        "CanShowSelectedItemsWhenRun": False,
        "CanShowWhenRun": True,
        "Category": ["AMCategoryUtilities"],
        "Class Name": "RunShellScriptAction",
        "InputUUID": uid("input"),
        "Keywords": ["Shell", "Script", "Command", "Run", "Unix"],
        "OutputUUID": uid("output"),
        "UUID": uid("action"),
        "UnlocalizedApplications": ["Automator"],
        "arguments": {
            "0": arg(0, "inputMethod", 0),
            "1": arg(1, "CheckedForUserDefaultShell", False),
            "2": arg(2, "source", ""),
            "3": arg(3, "COMMAND_STRING", ""),
            "4": arg(4, "shell", "/bin/sh"),
        },
        "conversionLabel": 0,
        "isViewVisible": 1,
        "location": "309.000000:305.000000",
        "nibPath": "/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib",
    }
    return {
        "AMApplicationBuild": "534",
        "AMApplicationVersion": "2.10",
        "AMDocumentVersion": "2",
        "actions": [{"action": action, "isViewVisible": 1}],
        "connectors": {},
        "workflowMetaData": {
            "applicationBundleIDsByPath": {"/System/Library/CoreServices/Finder.app": "com.apple.finder"},
            "applicationPaths": ["/System/Library/CoreServices/Finder.app"],
            "inputTypeIdentifier": "com.apple.Automator.fileSystemObject",
            "outputTypeIdentifier": "com.apple.Automator.nothing",
            "presentationMode": 15,
            "processesInput": False,
            "serviceApplicationBundleID": "com.apple.finder",
            "serviceApplicationPath": "/System/Library/CoreServices/Finder.app",
            "serviceInputTypeIdentifier": "com.apple.Automator.fileSystemObject",
            "serviceOutputTypeIdentifier": "com.apple.Automator.nothing",
            "serviceProcessesInput": False,
            "systemImageName": "NSActionTemplate",
            "useAutomaticInputType": False,
            "workflowTypeIdentifier": "com.apple.Automator.servicesMenu",
        },
    }


def main() -> None:
    if DIST.exists():
        shutil.rmtree(DIST)
    for filename, mode, titles in ACTIONS:
        contents = DIST / f"{filename}.workflow" / "Contents"
        contents.mkdir(parents=True)
        with open(contents / "Info.plist", "wb") as fp:
            plistlib.dump(info_plist(titles["en"]), fp)
        for lang, title in titles.items():
            lproj = contents / "Resources" / f"{lang}.lproj"
            lproj.mkdir(parents=True)
            (lproj / "ServicesMenu.strings").write_text(strings_file(titles["en"], title), encoding="utf-8")
        with open(contents / "document.wflow", "wb") as fp:
            plistlib.dump(document_wflow(mode), fp)
        print("built:", contents.parent.relative_to(ROOT))


if __name__ == "__main__":
    main()
