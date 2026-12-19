# ModList

在 Tinkerlands 主菜单查看和管理已安装的模组。可以按名称或安装顺序排序、设置显示别名、建立分组，以及单独或批量启停模组。简体和繁体中文游戏均显示简体模组文案，其他语言显示英文。

所有语言下，模组名称和别名中的弯引号都显示为直引号。原文件名、保存的别名和分组记录保持不变，排序仍使用原文。

## 安装与升级

退出游戏，从 [最新版本](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest) 下载 `Modlist_v1.4.7.zip`，原样放入 Steam 正式版 Tinkerlands 的 `mods` 文件夹。升级时移出旧版 ZIP，保留 `modlist.ini`。如需重新启用全部模组，在主菜单点击「全开」。

请在退出游戏后增删或替换模组。游戏运行期间重载模组可能导致游戏无响应或退出。

[更新日志](https://github.com/SiRanOvO/TinkerlandsModList/releases)

## English

ModList adds a mod manager to the Tinkerlands main menu. Sort mods by name or installation order, assign display names, create groups, and enable or disable mods individually or in bulk. Both Chinese language settings use Simplified Chinese. All other languages use English.

ModList displays curly quotes in mod names and aliases as straight quotes in every language. File names, saved aliases and group membership stay unchanged. Sorting still uses the original text.

Exit the game, download `Modlist_v1.4.7.zip` from the [latest release](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest), and place it in the Steam public build’s `mods` folder without extracting it. Remove the previous ModList ZIP and keep `modlist.ini`. To re-enable all mods, click **All On** on the main menu.

Close the game before adding, removing or replacing mods. Reloading mods while the game is running can cause it to freeze or crash.

[Release notes](https://github.com/SiRanOvO/TinkerlandsModList/releases)

## 构建 / Build

```sh
python build.py
```

输出文件为 `Modlist_v1.4.7.zip`。The build checks the packaged script, item records, and all ten language files. [全部模组 / All mods](https://github.com/SiRanOvO/Tinkerlands-mods)
