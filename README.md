# ModList

在 Tinkerlands 主菜单查看和管理已安装的模组。可以按名称或安装顺序排序、设置显示别名、建立分组，以及单独或批量启停模组。简体和繁体中文游戏均显示简体模组文案，其他语言显示英文。

## 安装与升级

退出游戏，从 [最新版本](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest) 下载 `Modlist_v1.4.5.zip`，原样放入 Steam 正式版 Tinkerlands 的 `mods` 文件夹。升级时移出旧版 ZIP，保留 `modlist.ini`。如需重新启用全部模组，在主菜单点击「全开」。

请在游戏关闭时增添模组。在运行中加入含物品和脚本的新 ZIP 可能触发游戏重新加载模组，导致内存分配失败。

[更新日志](https://github.com/SiRanOvO/TinkerlandsModList/releases)

## English

ModList adds a mod manager to the Tinkerlands main menu. Sort mods by name or installation order, assign display names, create groups, and enable or disable mods individually or in bulk. Both Chinese language settings use Simplified Chinese. All other languages use English.

Exit the game, download `Modlist_v1.4.5.zip` from the [latest release](https://github.com/SiRanOvO/TinkerlandsModList/releases/latest), and place it in the Steam public build’s `mods` folder without extracting it. Remove the previous ModList ZIP and keep `modlist.ini`. To re-enable all mods, click **All On** on the main menu.

Add mods while the game is closed. Adding a ZIP with items and scripts during play may trigger a reload and a memory allocation error.

[Release notes](https://github.com/SiRanOvO/TinkerlandsModList/releases)

## 构建 / Build

```sh
python build.py
```

输出文件为 `Modlist_v1.4.5.zip`。The build checks the packaged script, item records, and all ten language files. [全部模组 / All mods](https://github.com/SiRanOvO/Tinkerlands-mods)
