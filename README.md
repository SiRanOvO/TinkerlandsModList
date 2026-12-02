# ModList

在 Tinkerlands 主菜单查看和管理已安装的模组。可以按名称或安装顺序排序、设置显示别名、建立分组，以及单独或批量启停模组。简体和繁体中文游戏均显示简体模组文案，其他语言显示英文。

## 安装 1.4.3

退出游戏，将 `Modlist_v1.4.3.zip` 原样放入 Steam 正式版 Tinkerlands 安装目录的 `mods` 文件夹。升级时移出旧版 ModList ZIP，保留已有的 `modlist.ini`，然后启动游戏。[下载安装包](https://github.com/SiRanOvO/TinkerlandsModList/releases/download/v1.4.3/Modlist_v1.4.3.zip)

## 本版更新

- 修复 ModList 与 QoL 设置同时打开时的裁剪问题。缩放窗口后，列表文字、右侧开关和底部「返回」可以完整显示。
- 进入世界后暂停主菜单面板的更新，回到菜单的第一帧重新读取模组目录。列表复用已测量的名称和排序结果，按需建立物品数据库快照。
- 在 Steam 正式版 Build `27061276` 的同一单人存档中，ModList 的更新回调从 1.4.2 测试版的 197.7 微秒/帧降至 1.4.3 的 9.8 微秒/帧。已验证十种语言、已安装模组的单项及批量启停，以及与 JEI 1.7.5、QoL 1.0.0 共存时的跨进程存读档。[验收数据](verification/release-1.4.3.json)

**已知问题。** 游戏运行时放入含物品和脚本的新 ZIP，会触发热重载。在上述 JEI 和 QoL 组合下，游戏的重载接口可能报内存分配失败。移除 ModList 后的对照也复现了这一错误。请退出游戏后再添加新 ZIP。

## English

ModList adds a mod manager to the Tinkerlands main menu. Sort installed mods alphabetically or by installation order, give them display names, organize them into groups, and enable or disable them individually or in bulk.

Exit the game, replace your old ModList ZIP in the Steam public build’s `mods` folder with `Modlist_v1.4.3.zip`, then start the game. Keep the ZIP compressed and retain `modlist.ini` to reuse your settings. [Download ModList 1.4.3](https://github.com/SiRanOvO/TinkerlandsModList/releases/download/v1.4.3/Modlist_v1.4.3.zip)

Version 1.4.3 fixes clipped text, toggles and the Back button when ModList and QoL settings are open together. The menu suspends its updates during gameplay and refreshes on return. With the same singleplayer save on Steam public build `27061276`, the ModList update callback averaged 9.8 µs per frame, down from 197.7 µs in the 1.4.2 test build. The save and reload checks used JEI 1.7.5 and QoL 1.0.0. [Verification results](verification/release-1.4.3.json)

**Known issue.** Adding a new ZIP containing scripts and items while the game is running can cause the native reload to fail with a memory allocation error. The same error occurred with JEI and QoL installed after removing ModList. Exit the game before adding new ZIPs.

## 构建 / Build

```sh
python build.py
```

输出文件为 `Modlist_v1.4.3.zip`。The build checks the packaged script, item records, and all ten language files. [全部模组 / All mods](https://github.com/SiRanOvO/Tinkerlands-mods)
