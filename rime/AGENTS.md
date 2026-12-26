# fcitx5-rime（魔然 Moran 方案）配置

## 环境
- Debian forky/sid + fcitx5 5.1.25 + fcitx5-rime 5.1.17 + librime 1.18.0 + librime-plugin-lua 1.18.0
- 用户目录：`~/.local/share/fcitx5/rime`；共享数据目录：`/usr/share/rime-data`
- 启用方案：`moran`、`moran_fixed`（见 `default.custom.yaml`），`page_size` 为 3
- Lua 通过 `lua_translator|lua_filter|lua_processor@*模块名` 引用 `lua/模块名.lua`，不需要 `rime.lua`
- 系统没有安装 `lua` / `luac` 命令；脚本沿用 Lua 5.4 语法习惯，静态语法检查目前不可用
- 部署与日志：
  - fcitx5 托盘/右键菜单「重新部署」；
  - 命令行预检：`rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data`（**必须带共享目录参数**，否则报 `failed to include section default:key_binder` 假错误）。部署工具日志在 `/tmp/rime.tools.{INFO,ERROR,WARNING}`（软链到当次日志）；`/tmp` 下不再有 `rime.ibus.*`。
  - fcitx5 自身 stdout 指向 `/dev/null`，运行期 rime 报错日志目前不可靠；以命令行 deployer 的退出码 + `/tmp/rime.tools.INFO` 的 `N success, 0 failure` + 用户试打为准。
  - 命令行部署后用 fcitx5 菜单「重新部署」让运行中的引擎载入；`fcitx5-remote -r` 只重载配置。
- 完整备份与精简记录：`/home/augusto/backup/rime-fcitx5-20261225-185758/`（`rime/` 全量备份、`export/` 用户词典与短语导出、`quarantine/` 隔离区、`archive/` 归档、`PLAN.md`）。**移出的文件不要直接删除，从隔离区按相对路径移回即可回退。**

## 结构（2026-12-25 精简后现状）
- 主配置：`default.custom.yaml`（方案列表 / page_size / 保持既有手感 patch）、`key_bindings.yaml`（遮蔽共享同名文件）、`punctuation.yaml`（与共享一致）、`symbols.yaml`（魔然随附版，与共享有差异）。
- Schema：`moran.schema.yaml`（主方案，文件尾含本地 `__patch`）、`moran.yaml`（algebra/key_bindings/octagram 中枢，含本地 `__patch`）、`moran_fixed.schema.yaml`（启用）、`moran_sentence.schema.yaml`、`moran_reverse.schema.yaml`、`moran_english.schema.yaml`、`tiger.schema.yaml`、`zrlf.schema.yaml`。
- 词库：`base.dict.yaml`、`moran.chars.dict.yaml`、`moran.words.dict.yaml`、`moran.extended.dict.yaml`（仅 import chars/words/base）、`moran_fixed_simp.dict.yaml`、`tiger.dict.yaml`、`zrlf.dict.yaml`、`moran_english.dict.yaml`；`moran_custom_phrases.txt`（自定义短语，用户数据）。
- 语法模型：`zh-hans-t-essay-bgw.gram`（启用）、`zh-hans-t-essay-bgc.gram`（保留，当前仅注释引用）。
- OpenCC：`opencc/moran_chaifen.*`、`moran_emoji.*`、`moran_dzing*`（启用）；`moran_t2s.json` + `moran_TS*` + `moran_t2s_fix.txt`（保留未引用）。
- 源素材/文档：`xhup_dicts/`（小鹤源数据，非运行时）、`moran_defs.yaml`、`recipe.yaml`、`README*`、`LICENSE`、`更新纪要.txt`、`下载与安装说明.txt`、`自定义记录.txt`、`LOCAL_CHANGES.md`（**来源与本地改动清单**）、`MEMORY.md`、`.gitignore`（git 忽略 `build/`、`sync/`、`*.userdb*/`、`user.yaml`、`moran_fixed_simp.txt` 等）、`preview/`、`etc/`、`weasel.custom.yaml`、`squirrel.yaml`。
- `lua/` 下的脚本：
  - 翻译器：`moran_express_translator`、`moran_shijian`（日期 orq / 节气 ojq / 星期 oxq / 时间 osj）、`moran_number`（S 引导数字大写）
  - 过滤器：`moran_reorder_filter`、`moran_aux_hint`、`moran_quick_code_hint`、`moran_charset_comment_filter`、`moran_unicode_display_filter`、`is_in_user_dict`（本地修改）
  - 处理器：`moran_semicolon_processor`、`moran_launcher`、`user_dot_commit_processor`（本地来源待核对）、`userdb_guard_processor`（本地新增）
  - 其他：`moran.lua`（被 require）、`zrmdb.txt`（被 moran.lua 读）、`moran_charset_filter.lua`、`moran_unicode.lua`（保留未引用）
- 已移出（在 `quarantine/` / `archive/`，不在配置目录）：旧 `.bak`/副本/`trash/`、6 个被注释 import 的大词库（essay/thuocl/tencent/computer/hanyu/moe）、`moran_bj`、`moran_aux` + `moran_aux_translator.lua`、`moran_japanese` + dict、`.mimocode/`、过时 `build/moran_aux.*`/`ibus_rime.yaml`/`default.yaml.bak`；旧 `sync/` 与 `moran.userdb.bak-20261203-005932/`（归档到 `archive/step5/`）。

## 不要动 / 不要整文件读
- `build/` 是生成物，不要手改；可整体重建，但 20MB 的 base 词库重编译耗时，单独操作。
- `moran.userdb/` 是当前用户词库（LevelDB，10697 条），**不要移动、删除、手改**；任何 `*.userdb*` 同理。
- **禁止对实时 `moran.userdb` 使用 `rime_dict_manager`**：它会压缩/改写它打开的 LevelDB。导出请先复制到副本再操作。
- `moran_custom_phrases.txt` 是自定义短语（用户数据），不改写、不删除。
- `*.dict.yaml` 很大（最大 base 约 20MB），不要整文件读，只用 grep/head。
- `moran_shijian.lua`（约 86k）和 `moran_charset_comment_filter.lua`（约 34k）含大块数据表，按函数分段读。
- 运行时会重写 `user.yaml`；`sync/` 若被「同步」触发会重建（旧版已归档），与用户词典无关但别混淆；`moran_fixed_simp.txt` 是运行时生成的调频表导出（当前 103B，含 `国 gok 1`），保留待查。

## 文件归属（详见 LOCAL_CHANGES.md）
- **上游原版未改**：`moran_fixed/sentence/reverse/english.schema.yaml`、`tiger.schema.yaml`、`zrlf.schema.yaml`、多数 lua、所有 opencc、gram、punctuation、LICENSE/README 等。
- **上游原版 + 本地改动**：`moran.schema.yaml`（文件尾 `## 自定义补丁 ##`）、`moran.yaml`（文件尾 `__patch` 追加 `YYXX.`）、`lua/moran_express_translator.lua`（12/2 `slashify_full_code_commas`，见文中 `[LOCAL ...]` 标记）、`lua/is_in_user_dict.lua`（仅词长>1、`# ` 标记）、`tiger.dict.yaml` / `zrlf.dict.yaml`（2026-12-25 删掉中段重复 YAML 头，修复从零部署 Encode failure；改前在 `pre-tiger-fix/`）。
- **本地自建/自改**：`default.custom.yaml`、`key_bindings.yaml`、`lua/userdb_guard_processor.lua`（新增）、`moran_custom_phrases.txt`（用户短语）、`moran_fixed_simp.dict.yaml` / `moran.chars.dict.yaml` / `moran.words.dict.yaml` / `moran.extended.dict.yaml`（按 `自定义记录.txt` 自制/改动）、`LOCAL_CHANGES.md`、`AGENTS.md`、`MEMORY.md`。
- 升级上游前：先看 `LOCAL_CHANGES.md`，备份文件并与上游 diff；不要把本地 `__patch` 和 `[LOCAL]` 段冲掉。

## 工作方式
- 不用 git；改某个文件前先备份（`cp -a` 到 `/home/augusto/backup/...` 或同目录临时副本，但配置目录内不留 `.bak`）。
- 一次只改一个改动块，改完立刻验证；真实候选/上屏/按键行为由用户实测反馈。
- 不要静默改用户数据；删/移文件先移到配置目录外隔离区，保留相对路径与清单。
- 改完更新 `LOCAL_CHANGES.md` / `MEMORY.md` 的变更记录。

## 验证流程
1. YAML 语法预检：`python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" FILE`（PyYAML 6.0.3 可用）。
2. Lua：没有 `luac`/`lua5.4`；只加 `--` 注释或小改动，靠部署与用户试打验证。
3. 部署预检：`rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data`，确认退出码 0、`/tmp/rime.tools.INFO` 末行 `finished updating schemas: 6 success, 0 failure`、ERROR/WARNING 日志为空；然后让用户在 fcitx5 菜单点「重新部署」并试打。
4. 每步检查：核心文件 sha256（`/home/augusto/backup/rime-fcitx5-20261225-185758/baseline/core-sha256.txt`，注意步骤 7 注释后 `default.custom.yaml` 等会变，届时另存新基线）、关键 build 产物存在、`moran.userdb/` 未被本操作触碰。
5. 试打用例：常用词/整句；用户词（带 `# ` 标记）；自定义短语（`ccal`、`fl`、`jc`、`jj`、`jw`）；`orq/ojq/oxq/osj`、`S123`、`omorj`；Ctrl+F/U/Q/I、Ctrl+Shift+0；`,` 与 `;`、Tab 音节跳转、`YYYY.`/`YYYY,`、Ctrl+Delete；方案菜单只有 moran/moran_fixed 且 moran_fixed 正常；反查 `` ` ``、`obh`、`ocj`（`olf` 现状待确认）。

## 已知问题
- 空翻译器条目（`error creating translator: ''`）已于 2026-12 修复：注释 `table_translator@english` 并删除 `engine/translators/@7: ''` patch。若日志再现此报错，说明改动被回滚。
- 用户 `key_bindings.yaml` 遮蔽共享同名文件（不合并），文件尾 `rotate_candidate_with_tab: {}` 留空以禁用 Tab 切候选；共享 rime-data 升级后需 diff 共享版补新增段。
- `default.custom.yaml` 尾部「保持既有手感」补丁：rime-data 2026-05 起共享 default.yaml 与旧行为有差异（Tab 按词移动、Shift_L、方案切换热键、save_options），删掉那段会切到上游手感。
- patch 语法：`default.custom.yaml` 的 patch 里嵌套 map 是整节点替换（会丢兄弟键），改段须写全段；`__patch` 键不能用 `a/b` 路径写入，只能用嵌套写法。
- `zrlf` 反查（`olf`）：`reverse_zrlf` 引用 `dictionary: zrlf`，但 zrlf 不在 patch 后的 `schema/dependencies`，build 中也没有 zrlf 产物；是否失效待实测（D2）。`cangjie5` 不在 deps，靠共享 `/usr/share/rime-data/build/cangjie5.*` 兜底（待实测）。
- `moran_sentence`、`moran_reverse` 由 `moran` 的 dependencies 引入（`moran_reverse` 疑似负责编译 `moran.chars.reverse.bin`），不要直接移除；`moran_english` 文件保留但 `table_translator@english` 已注释、未启用；从零部署不会重建 `build/moran_english.*`（现存为历史产物），D4 另行决定去留。
- `moran_fixed` 的 `table_translator@fixed` 为 `enable_user_dict: true` 且未指定 `user_dict`，可能产生第二份用户词库（D5 另行处理）；根目录 103B `moran_fixed_simp.txt` 是测试 moran_fixed 后出现的调频表导出，保留待查。
- `sync/` 已归档；若在 fcitx5 菜单点「同步」，rime 会重新生成 `sync/`（约 23M，本轮已再次归档）。`installation.yaml` 的 `sync_dir` 未改。
- `MEMORY.md` 中 2026-12-25 之前的记录多为 ibus 时代（路径 `~/.config/ibus/rime`、日志 `/tmp/rime.ibus.*`、librime 1.17），按历史记录阅读；当前环境以本文件和 `LOCAL_CHANGES.md` 为准。
