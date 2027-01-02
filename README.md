# ModList

[English](#english) · [最新版本](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest) · [更新日志](https://github.com/SiRanOvO/TinkerlandsModList/releases)

在 Tinkerlands 主菜单管理和更新已安装的模组。可以按名称或安装顺序排序、设置显示别名、建立分组，以及单独或批量启停模组。ModList 可独立安装，无需外部更新器。简体和繁体中文游戏均显示简体模组文案，其他语言显示英文。

所有语言下，模组名称和别名中的弯引号都显示为直引号。原文件名、保存的别名和分组记录保持不变，排序仍使用原文。

## 安装与升级

退出游戏，从 [最新版本](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest) 下载 `Modlist_v1.5.2.zip`，原样放入 Windows Steam 正式版 Tinkerlands 的 `mods` 文件夹。从旧版升级时移出原来的 ModList ZIP，保留 `modlist.ini`。在主菜单点击左上角的「模组」展开列表，点击「全开」可以重新启用全部模组。

### 更新模组

1. 在模组标题栏点击「更新」。关闭自动更新时，每次启动游戏后首次打开此页才联网检查。再次打开会沿用本次的结果，点击「检查更新」可重新查询。有新版的模组排在前面，左边是当前版本，右边是目标版本。
2. 点击一行右侧的「更新」，或点击「全部更新」。要让游戏以后自动下载，打开「自动更新」。该选项默认关闭，开启时会立即处理可用更新，以后每次启动到主菜单时检查并更新。
3. 出现「待重启」后，退出并重新启动游戏。停用的模组更新后仍保持停用，别名、分组和安装顺序随新版保留。

ModList 从 GitHub 读取版本清单，支持自身、JEI、QoL、积分商店、行动队列、个人汉化、白面鸮和神明吞噬者的可识别正式版。只更新已经安装的模组。改过文件名的原包也能识别，自行修改过内容的包会跳过。获取清单失败时，页面使用安装包内置的版本清单，点击「检查更新」可以重新联网查询。

下载或校验失败时，点击失败的那一行重试。旧包保存在游戏目录的 `mod-backups/ModList/`。如要回退，先关闭自动更新，退出游戏，移出对应的新版 ZIP，再把备份复制回 `mods` 并恢复原文件名。手动增删或替换模组前请先退出游戏，避免运行中重载。

### 使用 SiRanLib 的模组

开启声明需要 SiRanLib 的模组时，ModList 会一起开启已安装且兼容的 SiRanLib。缺少、重复安装或版本不兼容时，列表会显示相应提示。若关闭 SiRanLib 会影响其他已开启的模组，底栏会显示受影响的数量，再点一次才能关闭。

## English

Manage and update your installed mods from the Tinkerlands main menu. Sort mods by name or installation order, assign display names, create groups, and enable or disable mods individually or in bulk. ModList works on its own and needs no external updater. Both Chinese language settings use Simplified Chinese. All other languages use English.

ModList displays curly quotes in mod names and aliases as straight quotes in every language. File names, saved aliases and group membership stay unchanged. Sorting still uses the original text.

Exit the game and download `Modlist_v1.5.2.zip` from the [latest release](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest). Place it in the Windows Steam public build’s `mods` folder without extracting it. When upgrading, remove the previous ModList ZIP and keep `modlist.ini`. Click **MODS** at the top left of the main menu to expand the list. **All On** re-enables all mods.

### Updating mods

1. Open **Updates** in the title bar. With auto-update off, ModList checks online the first time you open this page each session. Reopening it keeps the results. Select **Check** to refresh them. Mods with updates appear first, with the installed version on the left and the new version on the right.
2. Select **Update** on a row or **Update all**. **Auto-update** is off by default. Turning it on downloads available updates immediately and checks for more at the main menu each time you launch the game.
3. Once the status reads **Restart**, close and reopen the game. Disabled mods stay disabled. Display names, groups and installation order carry over.

ModList checks a catalogue on GitHub for official releases of ModList, JEI, QoL, Point Shop, Action Queue, Personal Chinese, Ptilopsis and Devourer of Gods. Only installed mods are updated. Renamed originals are recognized. Repacked copies are skipped. If the check fails, ModList uses its bundled list. Select **Check** to try again.

Click a failed download or verification to retry. Old ZIPs are kept in `mod-backups/ModList/` under the game folder. To roll back, turn off automatic updates, close the game, move the newer ZIP out of `mods` and copy the backup into `mods` under its original name. Close the game before making manual file changes to avoid a live reload.

### Mods that use SiRanLib

Enabling a mod that declares a SiRanLib dependency also enables a compatible copy of SiRanLib if installed. The list shows missing, duplicate or incompatible copies. If disabling SiRanLib would affect other enabled mods, the footer shows how many. Click again to confirm.

[Release notes](https://github.com/SiRanOvO/TinkerlandsModList/releases)

## 构建 / Build

```sh
python3 build.py
```

输出文件为 `Modlist_v1.5.2.zip`。The build checks the packaged script, item records, and all ten language files. [全部模组 / All mods](https://github.com/SiRanOvO/Tinkerlands-mods)

构建时读取 `bundled-updates.json` 以复现发布包。游戏在线更新使用主分支的 `updates.json`。

The build uses `bundled-updates.json` to reproduce the release ZIP. In-game updates use `updates.json` on the main branch.

原作者 / Original author — obfy
