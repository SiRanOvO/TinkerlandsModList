# ModList

在 Tinkerlands 主菜单查看和管理已安装的模组。可以按名称或安装顺序排序、设置显示别名、建立分组，以及单独或批量启停模组。简体和繁体中文游戏均显示简体模组文案，其他语言显示英文。

## 安装 1.4.4

退出游戏，将 `Modlist_v1.4.4.zip` 原样放入 Steam 正式版 Tinkerlands 安装目录的 `mods` 文件夹。升级时移出旧版 ModList ZIP，保留已有的 `modlist.ini`，然后启动游戏。[下载安装包](https://github.com/SiRanOvO/TinkerlandsModList/releases/download/v1.4.4/Modlist_v1.4.4.zip)

## 1.4.4 更新

- **修复全部关闭后管理面板消失。** All Off 只关闭普通模组，ModList 自身的更新和绘制保持启用，即使 ZIP 被改名也能识别自身。
- **恢复已受影响的配置。** 退出游戏，用 1.4.4 替换旧包，保留 `modlist.ini`。重新启动后点击 All On 即可启用其他模组。
- 在 Steam 正式版 Build `27061276` 与 JEI 1.8.0、QoL 1.2.0 共存，原名、改名、旧版全关配置及十种语言共 105 项引擎检查和 18 项截图检查通过。[验证摘要](verification/release-1.4.4.json)

## 1.4.3 更新

- **修复界面显示不全。** 同时打开 ModList 和 QoL 设置、或调整窗口大小时，列表文字、右侧开关和底部「返回」按钮可以完整显示。
- **减少管理列表的性能开销。** 优化启动时和模组较多时的列表加载、刷新与排序；进入世界后停止更新主菜单列表，返回主菜单时立即刷新。
- **降低游玩时的后台开销。** 在同一单人存档的测试中，ModList 每帧更新耗时从 1.4.2 测试版的约 198 微秒降至约 10 微秒，减少约 95%。这项数据衡量 ModList 自身的更新耗时，不代表游戏帧率提高 20 倍。
- **兼容性已核对。** 在 Steam 正式版 Build `27061276` 验证了十种语言、分组、别名、排序、单项与批量启停，以及与 JEI 1.7.5、QoL 1.0.0 同时使用时保存、退出并重新启动读档。[详细验证记录](verification/release-1.4.3.json)

**安装与升级。** 先退出游戏，用 `Modlist_v1.4.4.zip` 替换 `mods` 文件夹中的旧版 ZIP，无需解压。保留 `modlist.ini`，即可沿用原有配置。

**添加新模组前请先退出游戏。** 在游戏运行时放入带物品和脚本的新 ZIP，可能触发游戏重新加载模组并报「内存分配失败」。测试中移除 ModList 后，在 JEI 与 QoL 共存时仍出现同类错误。当前请在关闭游戏后添加新 ZIP。

## English

ModList adds a mod manager to the Tinkerlands main menu. Sort installed mods alphabetically or by installation order, give them display names, organize them into groups, and enable or disable them individually or in bulk.

Exit the game, replace your old ModList ZIP in the Steam public build’s `mods` folder with `Modlist_v1.4.4.zip`, then start the game. Keep the ZIP compressed and retain `modlist.ini` to reuse your settings. [Download ModList 1.4.4](https://github.com/SiRanOvO/TinkerlandsModList/releases/download/v1.4.4/Modlist_v1.4.4.zip)

- **Fixed the manager disappearing after All Off.** The manager always remains enabled, even if its ZIP is renamed.
- **Recovery for affected players.** Replace the old ZIP while the game is closed, keep `modlist.ini`, and click All On after restarting.
- **Verified on Steam public build `27061276`.** With JEI 1.8.0 and QoL 1.2.0, 105 engine checks and 18 screenshot pixel checks passed, including renamed archives, legacy all-off settings and all ten languages. [Verification summary](verification/release-1.4.4.json)

### Previous 1.4.3 improvements

- **Fixed incomplete panels.** List text, right-hand switches and the Back button remain visible when ModList and QoL settings are open together or the window is resized.
- **Reduced list-management overhead.** Optimized list loading, refreshing and sorting at startup and with many mods installed. ModList stops updating its main-menu list while you play and refreshes it immediately when you return to the main menu.
- **Reduced background work during gameplay.** In the same singleplayer save, ModList's update time fell from about 198 microseconds per frame in the 1.4.2 test build to about 10 microseconds, a reduction of roughly 95%. This measures ModList's own update time; it does not mean the game runs at 20 times the frame rate.
- **Compatibility checked.** Tests on Steam public build `27061276` covered all ten languages, groups, aliases, sorting, individual and bulk toggles, and saving, exiting and restarting to reload with JEI 1.7.5 and QoL 1.0.0 installed. [Detailed verification](verification/release-1.4.3.json)

**Installation and upgrade.** Exit the game and replace the old ModList ZIP in `mods` with `Modlist_v1.4.4.zip`. Leave it zipped and keep `modlist.ini` to retain your settings.

**Exit the game before adding new mods.** Adding a new ZIP containing items and scripts while the game is running can cause the game to reload mods and report a memory allocation error. The same error occurred with JEI and QoL installed after removing ModList. Add new ZIPs while the game is closed.

## 构建 / Build

```sh
python build.py
```

输出文件为 `Modlist_v1.4.4.zip`。The build checks the packaged script, item records, and all ten language files. [全部模组 / All mods](https://github.com/SiRanOvO/Tinkerlands-mods)
