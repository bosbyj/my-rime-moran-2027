# LOCAL_CHANGES.md

> 本目录（`/home/augusto/.local/share/fcitx5/rime`）的本地改动与文件来源清单。
> 更新时间：2026-12-25。本文件只是文档，rime / fcitx5-rime 不会读取它。
> 相关文件：`AGENTS.md`（维护约定）、`MEMORY.md`（机制与修复记录）、
> 完整精简方案与备份记录：`/home/augusto/backup/rime-fcitx5-20261225-185758/PLAN.md`、
> 备份：`/home/augusto/backup/rime-fcitx5-20261225-185758/rime/`。

## 0. 当前环境（事实）

- 系统：Debian forky/sid；fcitx5 5.1.25-2；fcitx5-rime 5.1.17-1；librime 1.18.0+dfsg2-2；librime-plugin-lua 1.18.0。
- 用户配置目录：`~/.local/share/fcitx5/rime`；共享数据目录：`/usr/share/rime-data`。
- 启用方案（`default.custom.yaml`）：`moran`、`moran_fixed`；`page_size: 3`。
- 重新部署：fcitx5 托盘/右键菜单「重新部署」；命令行预检
  `rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data`
  （两个目录参数都必须带）。命令行部署日志看 `/tmp/rime.tools.{INFO,ERROR,WARNING}`。
- 系统未安装 `lua` / `luac` 命令；Lua 脚本按 Lua 5.4 语法习惯编写（历史上）。YAML 可用
  `python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" FILE` 预检。

## 1. 文件归属总表

### 1.1 上游原版、本地未改（不要随意动）

- Schema：`moran_fixed.schema.yaml`、`moran_sentence.schema.yaml`、`moran_reverse.schema.yaml`、
  `moran_english.schema.yaml`、`tiger.schema.yaml`、`zrlf.schema.yaml`
- 词库：`base.dict.yaml`、`moran_english.dict.yaml`
- Lua：`moran_aux_hint.lua`、`moran_charset_comment_filter.lua`、`moran_charset_filter.lua`、
  `moran_launcher.lua`、`moran.lua`、`moran_number.lua`、`moran_quick_code_hint.lua`、
  `moran_reorder_filter.lua`、`moran_semicolon_processor.lua`、`moran_shijian.lua`、
  `moran_unicode.lua`、`moran_unicode_display_filter.lua`、`zrmdb.txt`
- OpenCC：`moran_chaifen.json/.txt`、`moran_emoji.json/.txt`、`moran_dzing.json/_variants.txt`、
  `moran_t2s.json`、`moran_TSPhrases.ocd2`、`moran_TSCharacters.txt`、`moran_t2s_fix.txt`
- 语法模型：`zh-hans-t-essay-bgw.gram`、`zh-hans-t-essay-bgc.gram`
- 其他：`punctuation.yaml`（与共享内容一致）、`recipe.yaml`、`LICENSE`、`README.moran.md`、`README-en.md`、
  `下载与安装说明.txt`、`更新纪要.txt`、`自定义记录.txt`

> `symbols.yaml` 与共享版 `/usr/share/rime-data/symbols.yaml` 有差异（本地版含 `/du` 等条目），
> 属于魔然发行版随附版本；改共享版前先 diff。

### 1.2 本地改动 / 自建（升级上游前必须看）

| 文件 | 归属 | 上游基准/来源 | 本地改动摘要 | 最近改动 |
|---|---|---|---|---|
| `default.custom.yaml` | 本地配置 | Weasel SwitcherSettings 模板（元数据保留未改） | `schema_list: [moran, moran_fixed]`；`menu/page_size: 3`；「保持既有手感」patch（switcher 全段、key_binder `__patch`、ascii_composer 禁用 Shift/Control 切换） | 2026-12-21 |
| `key_bindings.yaml` | 本地（遮蔽共享版） | 早期共享 `key_bindings.yaml` 副本 | 整文件遮蔽共享版（不合并）；文件尾 `rotate_candidate_with_tab: {}` 留空以禁用 Tab 切候选（共享 `default.yaml` 的 selector 会 `__include` 此段） | 2026-12-01 |
| `moran.schema.yaml` | 上游 + 本地 `__patch` | 魔然 Moran（`version: "20240115"`） | 文件尾 `## 自定义补丁 ##`：重写 `schema/dependencies` 为 `[moran_fixed, moran_sentence, moran_reverse, stroke, tiger]`；注入 `user_dot_commit_processor` / `userdb_guard_processor` / `is_in_user_dict`；`speller/alphabet` 与 `delimiter` 加 `,`；启用飞键 `jn/jc`、`jm/jj`、`jy/jw`；`reverse_tiger`；`translator/contextual_suggestions: false`；`moran/ijrq/enable: false`；`show_chars_anyway: true`、`show_words_anyway: false`；`enable_quick_code_hint: true`、`quick_code_indicator: ""`；`is_in_user_dict: true`、`is_in_user_dict_indicator: "# "` | 2026-12-06（12-01/12-02 改动见 MEMORY） |
| `moran.yaml` | 上游 + 本地 `__patch` | 魔然 Moran | 文件尾 `__patch`：`algebra/generate_code/__append/@0: derive|^(.+);(\w)(\w)$|$1$2$3.|`（全码 YYXX.） | 2026-12-06 |
| `lua/moran_express_translator.lua` | 上游 + 本地改 | 魔然 `Ver 0.6.2` | 2026-12-02 新增 `slashify_full_code_commas()` 并在 `top.func` 查询处用 `query_input`（连打全码补码逗号后台换 `/`，如 `qimb,jimb,` 出「骐骥」）；据 MEMORY，2026-12-01 还包含四码+逗号 fixed 候选分区（全码单字前置） | 2026-12-02 |
| `lua/is_in_user_dict.lua` | 上游改 | rime-ice `lua/is_in_user_dict.lua` | 本地只给词长 > 1 的候选加标记；标记由 schema 的 `is_in_user_dict_indicator` 配置为 `"# "`；判定 `user_table`/`user_phrase` | 2025-09-01 起 |
| `lua/userdb_guard_processor.lua` | **本地新增** | — | Ctrl+Delete 守卫：只放行有用户词库记录的候选（`user_table`/`user_phrase`），其余吞键，避免误写墓碑 | 2026-12-03 |
| `lua/user_dot_commit_processor.lua` | 本地/上游来源待核对 | 随魔然包分发（mtime 2025-09-01） | 输入长度 4 时 `.` → 模拟 `,` + `1`；否则模拟 `1`；由 `moran.schema.yaml` 注入 | 2026-09-01 前 |
| `moran_custom_phrases.txt` | **用户数据** | 本地维护 | 自定义短语（`custom_phrase` 的 user_dict）：表外字、官方更新、飞键（`叫 jc`、`间 jj 100`、`贱 jj`、`均 jw` 等）。**不要自动改写/删除**，改前备份 | 2025-09-01 |
| `moran_fixed_simp.dict.yaml` | 自制混合码表 | 小鹤音形 v10.9s（取自 rime-crane）+ `xhup_dicts` 源 | 按 `自定义记录.txt`：合并小鹤 v10.9s，header 改为可造词（encoder 规则/import_tables 注释）；正文与注释内容很长，仅在文件头维护说明 | 2025-09-01 |
| `moran.chars.dict.yaml` | 自制词库 | 小鹤音形官方字表经脚本转换（见 `自定义记录.txt`） | 单字表；`moran.extended` import | 2025-09-01 |
| `moran.words.dict.yaml` | 自制词库 | 小鹤官方词组改写（见 `自定义记录.txt`） | 词组表；`moran.extended` import | 2025-09-01 |
| `moran.extended.dict.yaml` | 本地改 | 魔然 extended | `import_tables` 仅启用 `moran.chars`、`moran.words`、`base`（essay/thuocl/tencent/computer/hanyu/moe 已注释） | 2025-09-01 |
| `xhup_dicts/`（12 文件） | 源素材 | 小鹤/雾凇相关源数据 | 非运行时文件；生成 `moran_fixed_simp.dict.yaml` 的原料（当前 import 全注释） | 2025-09-01 |
| `tiger.dict.yaml`、`zrlf.dict.yaml` | 上游 + 本地修正 | 魔然随附（radical_flypy 数据） | 删掉文件中段重复的第二段 YAML 头（`--- name: radical_flypy … ...`）：修复从零部署时 `Encode failure` 4 条 error；词条数据不变（40129 条非注释行），改前备份在 `~/backup/rime-fcitx5-20261225-185758/pre-tiger-fix/` | 2026-12-25 |
| `moran_fixed_simp.txt` | 自动生成（用户数据） | fcitx5-rime 运行产生 | 2026-12-25 19:28 出现（103B，tick 1，仅 `国 gok 1`），疑似测试 moran_fixed 生成的调频表；与已隔离的旧 15KB 文件不同。**保留待查**，见 D5 | 2026-12-25 |
| `README.md` | 本地文档 | 原 my-rime-moran-1.9 README（已截断） | 重写为 `my-rime-moran-2027`：框架、环境、功能、全码三打法、2026-12-25 精简后状态、部署验证、已知问题与待办 | 2026-12-25 |
| `.gitignore` | 本地文档/规则 | — | 将来 git 化时的忽略规则：`build/`、`sync/`、`*.userdb*/`、`*.userdb.txt`、`user.yaml`、`moran_fixed_simp.txt`；不忽略 `moran_custom_phrases.txt`、`LOCAL_CHANGES.md`、`AGENTS.md`、`MEMORY.md` | 2026-12-25 |
| `LOCAL_CHANGES.md` | 本地文档 | — | 本文件 | 2026-12-25 |
| `AGENTS.md`、`MEMORY.md` | 本地文档 | 原 ibus 时代文档 | 已更新补全 fcitx5 环境/当前目录/精简记录（详见各自文件） | 2026-12-25 |

> 数据文件（`*.dict.yaml` 正文、`*.gram`、`zrmdb.txt`）不逐行注释，只在文件头或本文件说明来源，
> 避免无谓改动与升级冲突。

### 1.3 已移出配置目录（配置目录外，可回退）

所有移出项在 `/home/augusto/backup/rime-fcitx5-20261225-185758/` 下：

| 位置 | 内容 | 说明 |
|---|---|---|
| `quarantine/` | 步骤 1、2、4、6 移出的用户决定删除项（`.bak`、副本、旧码表导出、6 个未引用大词库、未启用 schema、`.mimocode/`、`build/moran_aux.*`、`build/ibus_rime.yaml`、`build/default.yaml.bak` 等） | 每步有 `moved-stepN.txt` 与 `manifest-stepN.sha256`；步骤 3 的两个 lua 已按用户要求移回 |
| `archive/step5/` | 旧 `sync/`（44 文件）、`moran.userdb.bak-20261203-005932/`、以及 19:35 重新生成的 sync 副本 | 仅归档不删；`installation.yaml` 的 `sync_dir` 未改 |
| `export/` | `moran.userdb.export.txt`（10697 条）、`moran_custom_phrases.txt`、`old-sync-moran.userdb.txt` | 用户数据导出快照 |
| `pre-comment/` | 本次注释前的文件原样副本 | 回退注释用 |

**用户数据红线**：`moran.userdb/`、`moran_custom_phrases.txt`、任何 `*.userdb*` / `*.userdb.txt`
永远不删除、不手改；`rime_dict_manager` 只能对副本使用。

## 2. 升级上游 / 改配置前检查清单

1. 先备份：`cp -a ~/.local/share/fcitx5/rime /home/augusto/backup/rime-$(date +%Y%m%d-%H%M%S)`。
2. 对照本文件的 §1.2：凡是表里的文件，上游包覆盖前先 diff，不要把本地 patch 冲掉。
3. `moran.schema.yaml`、`moran.yaml`、`lua/moran_express_translator.lua` 覆盖前必须逐段比对
   文件尾 `__patch` / `[LOCAL ...]` 标记。
4. 共享 `rime-data` 升级后：diff `/usr/share/rime-data/default.yaml` 与 `build/default.yaml`，
   并按需同步 `key_bindings.yaml`、`punctuation.yaml`、`symbols.yaml` 的新增段。
5. 每次改完先 `rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data` 预检
   （`exit 0`、`/tmp/rime.tools.INFO` 显示 `6 success, 0 failure`、ERROR/WARNING 为空），
   再点 fcitx5「重新部署」并试打。
