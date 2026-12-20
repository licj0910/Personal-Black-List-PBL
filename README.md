# Personal Blacklist (PBL)

[![Discord](https://img.shields.io/discord/1022324287543201824?label=Discord&logo=discord&style=flat)](https://discord.gg/pugCR2Tutr)
[![Releases](https://img.shields.io/github/v/release/AlexOvares/Personal-Black-List-PBL)]()
[![Release Date](https://img.shields.io/github/release-date/AlexOvares/Personal-Black-List-PBL)]()

**Version / 版本:** 4.0.0 · **Interface:** 120107 · **Locales / 语言:** enUS, zhCN

> English below / 中文版本见下方分隔线

---

## English

Tired of dealing with undesirable pugs? Have you ever joined a keystone, only to have a DPS leave half-way through the dungeon? Find yourself wishing you could avoid toxic people in battlegrounds? Then this addon is the perfect solution for you!

Personal Blacklist (PBL) is a lightweight addon that lets you store information about players you no longer wish to play with. In a few clicks you can add a player with a category, a reason and an optional note, and you will be notified as soon as they join your group. Blacklisted players are also marked in tooltips and (optionally) in chat.

### Features

- **Blacklist management** — store players with a category, reason and optional note.
- **Tooltip integration** — see a blacklisted player's category, reason and note in their tooltip.
- **Alert system** — a popup offers to leave the group when a blacklisted player joins (can be disabled).
- **Chat filter** — prefixes chat messages from blacklisted players with the reason and category. (Thanks Pantyphoon!)
- **GUID-based matching** — entries can store a character GUID; tooltips, group alerts and unit-frame menus recognize renamed characters. Name-based matching remains as a fallback.
- **Fast search** — filter the Ban List instantly by name, realm, GUID, note, class, category or reason.
- **Chinese pinyin search** — full pinyin, first letters, multi-readings and radical/stroke aliases, e.g. `swqs` or `siwangqishi` both match 死亡骑士.
- **Sortable columns** — click Name / Class / GUID / Category / Reason / Note headers to sort.
- **Easy add & remove** — right-click a unit frame, or use the Add/Edit tab.
- **Editable entries** — click a name in the Ban List to load it into Add/Edit.
- **Minimap button** — opens the UI; hide the icon with `/pbl icon`.

### Coming Soon

- More localization options, Spanish localization fixes.
- Blacklist backups.
- Show blacklist information in LFG tooltips.

### Usage

Click the minimap button or type `/pbl` to **open** the main window (running it again while the window is open does nothing). Press `Esc` to close it.

The main window has three tabs:

- **Ban List** — browse, search, sort, edit and remove entries.
- **Add/Edit** — add a new player or edit an existing one.
- **Credits** — contributors and translators.

#### Available Chat Commands

- `/pbl` — opens the main UI.
- `/pbl config` — opens the options panel.
- `/pbl chatfilter` — toggles the chat filter.
- `/pbl alerts` — toggles join alerts (currently the printed status text may be inverted; the toggle itself works).
- `/pbl icon` — toggles the minimap icon.

#### Adding Players

- Right-click their unit frame and choose **Add to PBL** (name, realm, class and GUID are captured automatically).
- Or open **Add/Edit** and fill in the name as `Name-Realm`, an optional GUID, class, category, reason and note. To look up a GUID manually: `/target <name>` then `/run print(UnitGUID("target"))`.

#### Removing Entries

- Right-click their unit frame and choose **Remove from PBL**.
- Or click the **X** next to their row in the Ban List.

#### Editing an Entry

Click a player's name in the Ban List. Their details are loaded into Add/Edit; change the fields and press **ADD** to save.

#### Searching the Ban List

Type in the **Search** box at the top of the Ban List. Matching is case-insensitive and covers name, realm, GUID, note, class (token or localized name), category and reason.

Chinese fields additionally match pinyin:

- `siwangqishi` or `swqs` finds 死亡骑士; `zhangsan` or `zs` finds 张三; `kgds` finds 快感大师.
- `ysgd`, `hsgd` and `sgd` all find 一神棍德一; `shudian` finds 丨丶浩克.
- Radical/stroke glyphs: `shui`, `sds` or `nanapie` find 氵; `cao` / `czt` find 艹; `tishou` / `shou` find 扌; `yi` / `y` and `heng` / `h` find 一.

Alternate readings are tried, but the number of reading paths per field is capped at 16, so very long multi-reading names may not enumerate every combination. Latin text, digits and symbols are matched literally.

#### Renamed Players

Entries store the character GUID when available (adding from the unit frame captures it automatically). GUID matching is used by tooltips, group alerts, context menus and edit/remove actions. The **chat filter matches author names only**; older entries without a GUID or realm transfers fall back to name matching.

### Known Limitations

- Only `enUS` and `zhCN` locales are bundled in this version.
- Chat filtering cannot use GUIDs because chat events do not provide a reliable one.
- The `/pbl alerts` status message may show the opposite of the current setting.
- Pinyin path expansion is capped at 16 combinations per field.

### Authors

- [@Xylons](https://github.com/AlexOvares/) — Addon Author
- [@Heomel](https://www.curseforge.com/members/heomel) — Contributor
- [@Ayr](https://github.com/Scryrz) — Contributor
- [@CheersItsJulian](https://www.curseforge.com/members/cheersitsjulian) — Translator

### Support

To report a bug, please open an issue on GitHub or report it in our Discord server. For any other questions or support, please join our Discord server.

### FAQ

#### Can I contribute?

Feel free to reach out. Cloning the repo and creating a pull request is welcome.

#### Can this addon blacklist entire servers and/or guilds?

No. PBL is intended for blacklisting individual characters; server/guild-wide blacklists may be considered in the future.

#### How does Chinese pinyin search work? Does it need an external dependency?

No dependency is needed. PBL ships a compact `Pinyin.lua` table (~90 KB; ~20,900 hanzi with 4,700+ multi-readings plus a radical/stroke table) and builds a lookup index in memory on first use. Results are cached. Full pinyin, first letters, alternate readings and radical/stroke aliases are supported; Latin text and symbols are matched literally.

### Performance Notes (v4.0.0)

| Area | Change |
|------|--------|
| `Core.lua` | Hoisted `strupper()` out of loops; merged duplicate group scans; O(1) hash set instead of a linear scan; `table.concat` for alert text; removed unused helpers. ~589 → ~549 lines. |
| `Frame.lua` | Module-level color and credits tables; removed unused widget references and dead code; search/sort UI added. ~607 → ~689 lines. |
| `Pinyin.lua` | New pinyin/radical table and converter (~612 lines), with a lazy index and cached results. |

Line counts are approximate. Overall growth comes from the pinyin data and search UI, not from the group/chat hot paths.

---

## 中文

厌倦了和糟糕的野团玩家一起玩？刚进钥匙石就有人半路掉线？想在战场里避开讨厌的人？那么这个插件正适合你！

Personal Blacklist（PBL）是一个轻量插件，用于记录你不想一起组队的玩家。只需几步即可添加玩家、分类、原因和可选备注；当他们加入你的队伍时会立刻收到提示，鼠标提示中也会显示黑名单信息。

### 功能

- **黑名单管理**：保存玩家、分类、原因和可选备注。
- **鼠标提示**：在玩家 tooltip 中显示其分类、原因和备注。
- **进队提醒**：黑名单玩家加入队伍时弹出是否离队的提示（可关闭）。
- **聊天过滤**：为黑名单玩家的聊天消息加上原因和分类前缀（感谢 Pantyphoon！）。
- **GUID 匹配**：条目可保存角色 GUID；tooltip、进队提示和单位右键菜单可识别改名玩家，并保留按名字匹配作为回退。
- **即时搜索**：按名字、服务器、GUID、备注、职业（英文标记或本地化名称）、分类或原因过滤黑名单。
- **中文拼音搜索**：支持全拼、首字母、多音字和偏旁/笔画别名，例如 `swqs` 与 `siwangqishi` 都能匹配 死亡骑士。
- **可排序列**：点击 Name / Class / GUID / Category / Reason / Note 列头排序。
- **便捷的添加与移除**：单位框右键菜单，或使用添加/编辑页。
- **可编辑条目**：点击黑名单中的名字即可载入添加/编辑页。
- **小地图按钮**：打开主界面；可用 `/pbl icon` 隐藏图标。

### 即将推出

- 更多本地化选项，修正西班牙语翻译。
- 黑名单备份。
- 在 LFG 工具提示中显示黑名单信息。

### 使用说明

点击小地图按钮或输入 `/pbl` 可**打开**主窗口（窗口已打开时再次执行不会关闭）。按 `Esc` 关闭窗口。

主窗口有三个标签页：

- **Ban List（黑名单）**：浏览、搜索、排序、编辑和删除条目。
- **Add/Edit（添加/编辑）**：添加新玩家或编辑已有条目。
- **Credits（致谢）**：贡献者与翻译者。

#### 聊天命令

- `/pbl` — 打开主界面。
- `/pbl config` — 打开设置面板。
- `/pbl chatfilter` — 切换聊天过滤。
- `/pbl alerts` — 切换进队提示（当前状态文字可能显示相反，但开关本身有效）。
- `/pbl icon` — 切换小地图图标。

#### 添加玩家

- 右键单位框，选择 **Add to PBL**（自动记录名字、服务器、职业和 GUID）。
- 或在 **Add/Edit** 页填写 `名字-服务器`、可选 GUID、职业、分类、原因和备注。手动查 GUID：`/target <名字>` 后执行 `/run print(UnitGUID("target"))`。

#### 移除条目

- 右键单位框，选择 **Remove from PBL**。
- 或在黑名单中点击对应行右侧的 **X**。

#### 编辑条目

点击黑名单中的玩家名字，信息会载入添加/编辑页；修改后按 **ADD** 保存。

#### 搜索黑名单

在黑名单顶部的 **Search** 输入框中输入关键字，不区分大小写，可匹配名字、服务器、GUID、备注、职业、分类和原因。

中文字段还支持拼音：

- `siwangqishi` 或 `swqs` 可找到 死亡骑士；`zhangsan` 或 `zs` 可找到 张三；`kgds` 可找到 快感大师。
- `ysgd`、`hsgd`、`sgd` 都能找到 一神棍德一；`shudian` 可找到 丨丶浩克。
- 偏旁/笔画：`shui`、`sds` 或 `nanapie` 可找到 氵；`cao` / `czt` 找到 艹；`tishou` / `shou` 找到 扌；`yi` / `y` 和 `heng` / `h` 找到 一。

程序会尝试多种读音，但每个字段的读音组合上限为 16，特别长的多音字名称可能无法枚举全部组合。拉丁字母、数字和符号按字面匹配。

#### 改名玩家

可用时条目会保存角色 GUID（从单位框添加时自动记录）。tooltip、进队提示、右键菜单以及编辑/删除操作都会使用 GUID 匹配。**聊天过滤只按作者名字匹配**；旧条目没有 GUID 或玩家转服时会回退到名字匹配。

### 已知限制

- 此版本仅内置 `enUS` 和 `zhCN` 语言。
- 聊天事件没有可靠的 GUID，因此聊天过滤无法使用 GUID 匹配。
- `/pbl alerts` 输出的状态文字可能与当前设置相反。
- 拼音组合展开上限为每字段 16 种。

### 作者

- [@Xylons](https://github.com/AlexOvares/) — 插件作者
- [@Heomel](https://www.curseforge.com/members/heomel) — 贡献者
- [@Ayr](https://github.com/Scryrz) — 贡献者
- [@CheersItsJulian](https://www.curseforge.com/members/cheersitsjulian) — 翻译者

### 支持

报告 bug 请在 GitHub 提 issue，或前往 Discord 服务器。其他问题也欢迎加入 Discord。

### 常见问题

#### 我可以参与贡献吗？

欢迎联系；也欢迎 clone 仓库并提交 pull request。

#### 可以拉黑整个服务器或公会吗？

不可以。目前 PBL 只支持按角色拉黑，未来可能会考虑服务器/公会级别。

#### 中文拼音搜索需要额外依赖吗？

不需要。PBL 内置紧凑的 `Pinyin.lua` 表（约 90 KB；约 20,900 个汉字，其中 4,700+ 个合并了多种读音，另含偏旁/笔画表），首次使用时在内存中建立索引并缓存结果。支持全拼、首字母、多音字和偏旁/笔画别名；拉丁字母和符号按字面匹配。

### 性能说明（v4.0.0）

| 范围 | 改动 |
|------|------|
| `Core.lua` | 将 `strupper()` 移出循环；合并重复的队伍扫描；用 O(1) 哈希集合替代线性扫描；用 `table.concat` 生成提醒文字；删除未使用的辅助函数。约 589 → 549 行。 |
| `Frame.lua` | 颜色表和致谢数据移到模块级；移除未使用的控件引用和死代码；新增搜索/排序界面。约 607 → 689 行。 |
| `Pinyin.lua` | 新增拼音/偏旁表与转换器（约 612 行），带惰性索引和结果缓存。 |

行数为近似值。总体代码增长来自拼音数据和搜索界面，而非进队/聊天等高频路径。
