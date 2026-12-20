# Personal Blacklist (PBL) — Changelog / 更新日志

## [4.0.0] - 2026-12-20

**Interface:** 120107 (was 110005) · **Version:** 4.0.0 (was 3.7.8)

### English

#### Added

- **GUID-based entries**: each blacklist entry can store a character GUID. Matching checks the GUID first and falls back to `Name-Realm`, so renamed characters are still detected by tooltips, group alerts and unit-frame menus.
- **GUID input in Add/Edit**: a GUID field and a copyable hint (`/target <name>` → `/run print(UnitGUID("target"))`) for manual entries; GUID is captured automatically from unit-frame menus.
- **Ban List search**: instant filtering by name, realm, GUID, note, class (token or localized name), category and reason.
- **Chinese pinyin search** (new `Pinyin.lua`): full pinyin, first letters, alternate readings and radical/stroke aliases, e.g. `siwangqishi` / `swqs` → 死亡骑士, `shui` / `sds` / `nanapie` → 氵. Results are cached.
- **Sortable columns**: click the Name / Class / GUID / Category / Reason / Note headers to sort the Ban List.
- **Entry editing**: click a name in the Ban List to load it into the Add/Edit tab and update it.
- **ESC closes the window**, including while the search box has focus.

#### Changed

- Updated for 12.x: TOC Interface 120107, tooltips via `TooltipUtil.GetDisplayedUnit` + `TooltipDataProcessor` with secret-value guards, chat filters via `ChatFrameUtil.AddMessageEventFilter`.
- Group alerts now rebuild the on-party set on every `GROUP_ROSTER_UPDATE` and only alert for genuinely new blacklisted members; matching is GUID-aware.
- Chat filter normalizes the author realm and adds party/raid leader, raid warning and instance-chat-leader events; it remains **name-based** (chat events do not provide a reliable GUID).
- Unit-frame context menus (`MENU_UNIT_PLAYER/RAID_PLAYER/PARTY/FRIEND`) use `contextData.surname` with realm fallback, skip your own character, and show `Add to PBL` / `Remove from PBL`.
- Class values are stored as canonical tokens (e.g. `DEATHKNIGHT`); legacy localized values in saved data are migrated automatically on load.
- Main window fixed at 900×500; custom layout registered once; tab auto-height and scroll-frame layout fixes; new logo image.
- `embeds.xml` now loads top-level libraries directly; unused embedded libraries were dropped.

#### Fixed

- A blacklisted player joining in the same roster update that another player left could be missed by the alert system.
- Invalid `CHAT_MSG_INSTANCE` event replaced with `CHAT_MSG_INSTANCE_CHAT`.
- Scrollbar and mouse-wheel failures after switching tabs / refreshing rows.
- Tooltip errors on secret values and invalid category/reason indices (fall back to `Unknown`).
- Dead code removed (`mysplit`, `has_value`, `createRmvIcon`, `safelayoutcall`, `math_max`) and the already-disabled LFG tooltip block deleted.

#### Removed

- `deDE`, `esES` and `esMX` locale files and their TOC entries; only `enUS` and `zhCN` ship now.
- Extra localized TOC notes (only `Notes-zhCN` retained).
- Unused embedded libraries: `AceBucket-3.0`, `AceDBOptions-3.0`, `AceHook-3.0`, `AceSerializer-3.0`, `AceTab-3.0`, `AceTimer-3.0`.

### 中文

#### 新增

- **按 GUID 记录条目**：每条黑名单可保存角色 GUID；匹配时优先 GUID，再回退到 `名字-服务器`，因此改名玩家仍会被 tooltip、进队提示和右键菜单识别。
- **添加/编辑页新增 GUID 输入框**及可复制的提示（`/target <name>` → `/run print(UnitGUID("target"))`）；从单位框右键添加时自动记录 GUID。
- **黑名单即时搜索**：可按名字、服务器、GUID、备注、职业（英文标记或本地化名称）、分类和原因过滤。
- **中文拼音搜索**（新增 `Pinyin.lua`）：支持全拼、首字母、多音字和偏旁/笔画别名，例如 `siwangqishi` / `swqs` 匹配 死亡骑士，`shui` / `sds` / `nanapie` 匹配 氵；结果带缓存。
- **可排序列**：点击 Name / Class / GUID / Category / Reason / Note 列头排序。
- **编辑条目**：点击黑名单中的名字即可载入添加/编辑页进行修改。
- **Esc 关闭窗口**，搜索框获得焦点时同样有效。

#### 变更

- 适配 12.x：TOC Interface 120107；tooltip 改用 `TooltipUtil.GetDisplayedUnit` + `TooltipDataProcessor` 并加入 secret value 防护；聊天过滤改用 `ChatFrameUtil.AddMessageEventFilter`。
- 进队提示在每次 `GROUP_ROSTER_UPDATE` 时重建队伍成员集合，只对真正新加入的黑名单成员报警，并支持 GUID 匹配。
- 聊天过滤会规范化作者服务器名，并新增队长/团队警告/实例聊天队长事件；仍为**按名字匹配**（聊天事件没有可靠的 GUID）。
- 单位右键菜单（`MENU_UNIT_PLAYER/RAID_PLAYER/PARTY/FRIEND`）使用 `contextData.surname` 并回退服务器名，跳过自己，菜单文案为 `Add to PBL` / `Remove from PBL`。
- 职业改为保存标准标记（如 `DEATHKNIGHT`），旧存档中的本地化职业名会在载入时自动迁移。
- 主窗口固定为 900×500；自定义布局只注册一次；修复标签页高度与滚动框布局；更换 logo。
- `embeds.xml` 改为直接加载顶层库文件，并移除未使用的内嵌库。

#### 修复

- 同一队伍变动中一人离开、另一名黑名单玩家加入时可能漏报的问题。
- 无效事件 `CHAT_MSG_INSTANCE` 改为 `CHAT_MSG_INSTANCE_CHAT`。
- 切换标签页或刷新行后滚动条/鼠标滚轮失效的问题。
- secret value 引发的 tooltip 错误，以及分类/原因索引异常时回退为 `Unknown`。
- 清理死代码（`mysplit`、`has_value`、`createRmvIcon`、`safelayoutcall`、`math_max`）及原本已禁用的 LFG tooltip 代码。

#### 移除

- `deDE`、`esES`、`esMX` 语言文件及 TOC 引用；现仅提供 `enUS` 和 `zhCN`。
- 多余的语言化 TOC 说明（仅保留 `Notes-zhCN`）。
- 未使用的内嵌库：`AceBucket-3.0`、`AceDBOptions-3.0`、`AceHook-3.0`、`AceSerializer-3.0`、`AceTab-3.0`、`AceTimer-3.0`。

---

## [3.7.8] - 2024-09-24

- TOC bump and notes for some languages.
- Added translation dictionary and Chinese translations.
- Fixed `MENU_UNIT`.

## [3.7.7] - 2022-12-16

- TOC bump.
- Temporary fix for HandyNotes tooltip incompatibility.
