# 项目记忆 · my-rime-moran（魔然 × 小鹤音形 自用 mod）

> 项目机制、踩坑与修复记录。维护约定（改前备份、验证流程）见同目录 AGENTS.md。
>
> **2026-12-25 现状**：已从 ibus-rime 迁移到 **fcitx5-rime**，用户目录 `~/.local/share/fcitx5/rime`，共享 `/usr/share/rime-data`；部署日志 `/tmp/rime.tools.*`。**本文 2026-12-25 之前的记录中出现的 `~/.config/ibus/rime`、`/tmp/rime.ibus.*`、ibus-engine-rime、librime 1.17 为历史环境**，按历史记录阅读。当前环境、目录与改动清单见 AGENTS.md、LOCAL_CHANGES.md。
>
> **2026-12-25 精简**：6 个未引用大词库、`moran_bj`/`moran_aux`/`moran_japanese`、`.mimocode/`、旧 `.bak`/副本/`trash/`、旧 `sync/`、`moran.userdb.bak-20261203` 已移出到 `/home/augusto/backup/rime-fcitx5-20261225-185758/`（`quarantine/`、`archive/`），详细清单见 LOCAL_CHANGES.md 与 PLAN.md。当前仍在运行的 schema 只有 moran、moran_fixed（以及被 moran dependencies 引入的 moran_sentence、moran_reverse）；`moran_english` 文件保留但 translator 已注释未启用。

## 项目概览
- 目标：fcitx5-rime 上获得「小鹤音形原版体验 + 词组/整句输入」——魔然 1.9 简体 lua 框架 × 小鹤音形 v10.9s 码表 × 雾凇词库。
- 环境：Debian forky/sid + fcitx5 5.1.25 + fcitx5-rime 5.1.17 + librime 1.18.0 + librime-plugin-lua 1.18.0（脚本沿用 Lua 5.4 语法习惯；系统无 lua/luac 命令）。
- 目录：`~/.local/share/fcitx5/rime`（用户目录），共享数据 `/usr/share/rime-data`；部署日志 `/tmp/rime.tools.{INFO,WARNING,ERROR}`；fcitx5 菜单「重新部署」或 `rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data`（命令行必须带共享目录参数）。

## 目录结构
- `moran.schema.yaml` 主方案；`moran_fixed` / `moran_sentence` / `moran_reverse` / `moran_english`（英文段已注释、未启用；从零部署不重建其 build 产物）等附属；`moran_aux`、`moran_bj`、`moran_japanese` 已于 2026-12-25 移入隔离区（在备份目录 `quarantine/`，可回退）。`moran_aux` 2026-12-01 起停用；`flypy_fixed_trad.schema.yaml`（小鶴Big5）与 `gbk_chars.*` 外挂 GBK 表 **已于 2026-12-05 整体回退删除**（schema、lua 包装、`flypy_fixed_trad.dict.yaml` 词库、源数据 `output.txt` 均已移除）——若要重启，可从本次会话的 更新纪要.txt 与下方机制笔记复原。`default.custom.yaml`（方案列表 moran/moran_fixed、page_size=3、「保持既有手感」补丁段）。
- `moran.yaml`：拼写演算式 generate_code、按键绑定、「自定义补丁」（`YYXX.` 派生等）。
- `lua/*.lua`：由 `lua_translator|lua_filter|lua_processor@*模块名` 引用，不需要 rime.lua。
- 码表：`moran.chars`（单字，`音;形` 分号码，脚本转自小鹤官方字表）、`moran.words`（词组，逐字 `音;形` 对，如 眼袋 `yj;og dd;ry`）、`moran.extended`（主词库聚合）、`moran_fixed_simp`（小鹤 v10.9s 官方码表合并版，`sort: original` = 小鹤排序本体；分段：首选词/填空码/次选字词/随心码/快符/二重简码/表外字/全码词/全码字；源文件在 `xhup_dicts/`）。
- `build/` 生成物勿手改；`moran.userdb` 用户词库勿动；旧 2026-01 `trash/default.yaml`（旧行为蓝本）已于 2026-12-25 移入 `quarantine/trash/default.yaml`。
- **（功能已回退，机制笔记保留）** 外挂 GBK 全字集单字表曾以 `gbk_chars.dict.yaml` + `gbk_chars.schema.yaml`（勿用·工具方案）挂进 moran：`charset` 开关（8105/GBK）+ `lua/moran_gbk_translator.lua` 透传 + `initial_quality: -100` 沉底 + Control+c 切换。**排查这类问题先看日志有无 `updated option: <name>`——没有就是开关压根没切过**。编码保持紧凑四码（如 `vzre`）即可，不要插分号：`;` 是主表「音;形」源码的内部标记会被 erase，且 ; 键是「次选」不能进按键序列。**librime 1.17 的 engine 组件列表不支持 `{name:, when:}` 条件条目**（map 形式被 `CreateComponentsFromList` 的 `As<ConfigValue>` 判空后静默跳过，翻译器压根不创建；条件挂载是 master 特性）——条件挂载一律用 lua_translator 包一层（同 express_translator 的 `Component.Translator` 模式）。**部署只编译各 schema 的 `translator/dictionary`**——子翻译器/命名段的词库必须由独立 schema 认领（`schema/dependencies` 挂进来）才会编译，moran_reverse 与此同理；词库表头须 `---`…`...` 闭合（用第二个 `---` 会报 `incomplete dict header`）。

## 输入机制
- 码表码 `YY;XX`（音;形）经 generate_code 派生为：
  - `YYXX`（abbrev 降权 → 四码时词组优先于单字）
  - `YYXXo` / `YYXX/` / `YYXX.`（全码后缀；`.` 由自定义补丁追加并顶替了上游的 `o`）
  - `YYX` / `YY`（构词用），原始 `YY;XX` 擦除
- README「全码三种打法」：`YYXX,` 逗号=小鹤排序弹候选（现为全码单字前置）、`YYXX.` 句号=直出第一个全码候选、`YYXX/` 斜杠=纯单字。
- `,` 同时在 `speller/alphabet` 与 `speller/delimiter`；`.` 键被 `lua/user_dot_commit_processor.lua` 拦截：输入长度为 4 时模拟 `,`+`1`，否则模拟 `1`。
- **码位碰撞（五码全码连打词语，2026-12 排查）**：二字词双音码连写与单字全码同码——`qimb`=骐(`qi;mb`)=器+皿（构词码 `qi`+`mb`）、`jimb`=骥=机+敏（moran.words 器皿/机敏、moran.chars 骐/骥、moran_fixed_simp 同码并存）。连打时两种补码语义不同：`,` 只是 delimiter，无 `YYXX,` 派生，参与匹配的仍是裸四码，歧义保留，整句翻译器按 qi·mb·ji·mb 四音节解析且 LM 偏好常见词 → `qimb,jimb,` 出「器皿机敏」；`/` 是派生拼写 `YYXX/`（`mb/` 等更短拼写不存在）→ 只能整段命中全码单字 → `qimb/jimb/` 出「骐骥」。**2026-12-02 已修**：express_translator 查询前把全码补码逗号后台换成 `/`（`qimb,jimb,`→查 `qimb/jimb/`），连打逗号补码即按单字全码组词；连打仍可用手打 `/`（或逐字 `.`），两者等价。
- **补码逗号→斜杠的后台替换规则（2026-12-02，实测通过）**：`lua/moran_express_translator.lua` 的 `slashify_full_code_commas`——查询串里把「前接四码」的逗号换成 `/`（`(%f[%a]%a%a%a%a),`→`%1/`），仅当整个输入恰为 `^%a%a%a%a,$`（单全码+补码）时保留逗号。效果：`qimb,jimb,`→查 `qimb/jimb/` 出「骐骥」；`qimb,`/`yjdd,` 单字逗号模式（弹候选、全码单字前置）不变；辅码构词逗号不误伤（`qid,ji`、`qi,jim` 前接非四码不动）；`qimbd,`（四码+辅码+逗号）不动。检查逻辑（`input_len==5` 逗号模式判定等）仍用原始 input，仅三个查询点（fixed/smart/兜底）用替换串；候选跨度不受影响（1:1 换字）。显示 preedit 保持用户所输逗号（真·后台）。另：express_translator 的四码+逗号单字前置仍仅 `input_len==5` 单段生效（长连打不重排，但因逗号已换 `/`，连打出的本来就是全码单字组词，无须重排）。
- **打词方式速查（实测 2026-12）**：
  - 直接连打 / 逗号分隔——不打全码，可任意位置插辅码，构词拼写 `YYX`+`YY` 组合，词出自 rime 词库：`qidji`、`qijiz`、`qid,ji` → 奇迹（奇`qi;dk`+迹`ji;zd`）；`qi,jim` → 契机（契`qi;fd`+机`ji;mj`）。
  - 逐字全五码 `/` 连打——用小鹤全码，准确但每字必须打全 `YYXX/`，非全码不成词：`qimb/jimb/` → 骐骥；反例 `qim/ji` 只出棋（`qim` 是棋简码，`qim/` 不是派生拼写，余码残留）。
- **全码单字三式（以 `qimb` 为例，棋/骐 同码 `qi;mb`）**：`qimb.` 句号=直出上屏（模拟 `,`+1）→ 骐；`qimb,` 逗号=弹候选、小鹤序+全码单字前置、空格上屏 → 首选骐；`qimb/` 斜杠=纯单字全码候选列表，但排序走 script/LM（≠小鹤序）→ 首选棋（棋词频 1142 > 骐 106；fixed 表 `qimb` 序：器皿→骐→棋，故逗号模式骐在前）。

## 翻译管线
- `fixed:` 表翻译器（moran_fixed_simp，无用户词典）→ 小鹤原序候选；`translator:` 整句脚本翻译器（moran.extended + 八股文语言模型）→ 词组/整句。
- `moran_express_translator.lua@with_reorder`：fixed 先、smart 后；四码时仅 inflexible（固词模式）出 2 字词，`show_chars_anyway: true` 把 fixed 单字注到首选之后；**四码+逗号模式**下 fixed 候选分区输出（全码单字先出、其余按小鹤原序在后）。
- `moran_reorder_filter.lua`：按 text+preedit 用 script 候选对齐覆盖 table 候选（解决长期使用后字频漂移），`'`F 注释转 ⚡。
- 其余滤镜：emoji/简繁/charset/拆分/Unicode 提示，末位 `uniquifier` 去重。
- 已禁用：`table_translator@english`（英语混输）、ijrq 出简让全（`moran/ijrq/enable: false`）、词辅 `enable_word_filter`、`enable_aux_hint`、`enable_quick_code_hint`。

## librime 关键语义（1.17 源码核实）
- 翻译器收到的 `input` 是 **segment 子串**（`engine.cc` TranslateSegments），不是全串；lua 翻译器签名 `(input, seg, env)`，实现于 librime-lua `src/lua_gears.cc`。
- **`translator/contextual_suggestions: true` + octagram 会按「上一个词」重排候选**（2026-12-02 排查）：`ScriptTranslator::Query` 把候选包进 `ContextualTranslation`，按 `原权重 + grammar->Query(latest_text(), 候选词)` 逐组重排；上文取 `commit_history().latest_text()`，**为空则整段不重排**。`commit_history` 被未消费的 BackSpace/Return **清空**（`CommitHistory::Push(KeyEvent)` 直接 `clear()`；engine.cc 只把未被处理器接受的键记入）。故「连续打字」时候选受上文调制（userdb 高频词可能被上文更常见的同码词挤掉），而「退格删错词后重打 / 回车换行后打第一个词」时候选回到纯权重序（userdb 词置顶）——用户感知为「快打出错、慢打正确」，实为上文有无。
- syllabifier 把尾随分隔符**吞进** syllable 边界 → `yjdd,` 是一个 segment，input 为含逗号的 5 字符全串。
- `TableTranslator::Query` 查询前 **trim 尾部 delimiter**（回落 `speller/delimiter`）→ `fixed:query("yjdd,")` 命中 `yjdd` 词条；候选 `end = seg.start + #input`（逗号在跨度内）。
- 结论：尾随分隔符从不阻碍匹配、也不需要专属派生，只影响输入长度与 segment 跨度；逗号模式本质是纯**排序**问题。

## patch / 配置语义（实测 2026-12）
- `.custom.yaml` 的 `patch:` 里嵌套 map 是**整节点替换**（不深合并）——改 `switcher`/`ascii_composer` 等段必须写全段，否则兄弟键丢失。
- `__patch` 键**不能**用 `a/b` 路径写法赋值（报 `copy on write failed; incompatible node type: __patch` 且整个 build 失败），只能嵌套写法。
- 用户 `key_bindings.yaml` **遮蔽**共享同名文件（不合并），其段只有被 `default.yaml` 引用才生效；缺 `rotate_candidate_with_tab` 曾导致 `error building config: default`（已补空段）。
- 共享 rime-data（2026-05 起）与 2026-01 旧 default.yaml（旧 `trash/default.yaml`，现归档于 `quarantine/trash/default.yaml`）存在行为差异；重建会带入上游手感变化，已在 `default.custom.yaml`「保持既有手感」段固化（Tab 按词移动、Shift_L=commit_code、切换热键 Control+Shift+grave 与 Control+Shift+asciitilde 两个名字并存〔Shift 把 keysym 换成 asciitilde，单写 grave 不生效〕、save_options 含 traditionalization/emoji/inflexible/unicode_comment）。想换上游手感：删该段重新部署（Tab 会变为切换候选）。

## 架构决策
- **四码+逗号单字前置放在 `moran_express_translator.lua` 的 fixed 输出分支**（1 字候选先出、其余按小鹤原序在后），不加 `YYXX,` algebra derive——derive 会让词组从候选彻底消失（与 `/` 纯单字模式重复），且 fixed 本就 trim 尾逗号查表，本质只是排序。**不变量：逗号模式候选 #1 = 全码单字**，`.` 直出模式（模拟 `,`+`1`）依赖它。
- 关闭英语混输时保留 `english:`/`japanese:` 死配置段（沿上游先例），只注释 translator 列表项。
- 运行时手感以 `build/default.yaml` 的实际内容为准；共享 default.yaml 升级后一律 diff 新旧产物再决定是否接受。

## 修复记录
- 2026-12-02
  - userdb 墓碑批量还原（数据修复）：plyvel 把 56 个单字的 `c=-N` 翻回 `c=N`（词频原数恢复），单字墓碑清零。成因：tick 235410 一批删掉几乎全部 f 声母单字（fa/ff/fg/fh/fj/fu/fw 全系列，含 放 c=308、非 c=75、费 c=45）+ 就/摹/蘼/事；「时」「心」早已自行复活。**还原手法（可复用）**：`cp -a moran.userdb 备份` → 停 `ibus-engine-rime`（LevelDB 锁独占；`pkill -f` 会误杀执行它的 shell，要避开）→ `uv run --with plyvel` 翻转值 → 引擎下次输入自动重启。解析 userdb 时键尾有 8 字节封装（`\x01`+4字节+3零），先剥掉才能按 `码 \t字` 拆。词组墓碑 160 条（我们/医生/银行/真实/指导 与 魔粗/蘑粗 类造词碎屑混在一起）按用户要求未动。
  - 修正 `userdb_guard_processor` 语义（首版理解错需求）：Ctrl+Delete **只放行「用户词库里有记录」的候选**（`cand:get_genuine().type` 为 `user_phrase`/`user_table`，即注释带 `#` 的词），删除即写墓碑去掉用户词记录、`#` 随之消失（舒服 这类用例）；无用户词记录的候选吞键——那种情况没有可删的记录，写墓碑只会让它在短码处失去加权沉底（`ui` 上「时」沉到 196 位/约 66 页）。`is_in_user_dict_indicator` 保持 `"# "`（曾误改为 `""`，已还原）。
  - 注意：删掉用户词记录后该词回落码表权重，短码大音节（`ui`）处可能沉底；恢复手段是打全码/短码上屏一次（`uio`）重新入用户词库。
  - 修「打字快时 userdb 词不置顶」（`uixn`+空格 上屏 实效 而非 userdb 里的 失效）：`moran.schema.yaml` 自定义补丁段加 `translator/contextual_suggestions: false`。根因是八股文（librime-plugin-octagram，`zh-hans-t-essay-bgw`）按 commit_history 上文重排候选，把 c=5 的「失效」挤到 c=1 的「实效」之后；退格/回车清空历史后又恢复原序，故被误认为与打字速度有关。代价：上一个词不再影响下一个词候选排序（整句造句的句内 LM 打分仍在）。userdb 实据：`ui;pf xn;ww 失效 c=5 d=3.47`、`ui;bd xn;ww 实效 c=1 d=1`（base.dict 词频 195450 / 106985）。待用户实测。
  - 修「五码全码连打撞码出词」（`qimb,jimb,` 出器皿机敏）：`lua/moran_express_translator.lua` 新增 `slashify_full_code_commas`，查询前把全码补码逗号后台换成 `/`（`qimb,jimb,`→查 `qimb/jimb/`）出骐骥；单字 `qimb,` 逗号模式、辅码构词逗号（`qid,ji`）均保持原手感。实测通过。
- 2026-12-01
  - 修 `error creating translator: ''`：注释 `table_translator@english`、删除 `engine/translators/@7: ''` 空补丁（AGENTS.md 已知问题第 1 条）。
  - 修 `error building config: default`：`key_bindings.yaml` 补 `rotate_candidate_with_tab: {}` 空段（不启用 Tab 切换候选，保持现状手感）。
  - `default.custom.yaml` 增加「保持既有手感」补丁，防止 rime-data 共享 default.yaml 更新改变手感。
  - 优化四码+逗号：小鹤全码单字前置（`yjdd,` 首选奄），词组等按小鹤原序在后；`.` 直出同步改为出全码单字。
  - 更新 AGENTS.md 已知问题（旧问题标记已修，记录 patch 语义等新坑）。
- 备份：`moran.schema.yaml.bak`、`key_bindings.yaml.bak`、`default.custom.yaml.bak`、`lua/moran_express_translator.lua.bak`、`build/default.yaml.bak`（行为基准，可用 diff 校验重建结果）。

## 2026-12-25 fcitx5 精简与文档更新
- 配置目录：`~/.local/share/fcitx5/rime`。备份/隔离/归档：`/home/augusto/backup/rime-fcitx5-20261225-185758/`（`PLAN.md` 为逐项方案，`LOCAL_CHANGES.md` 为文件来源与本地改动清单）。
- 精简后配置目录约 80M（原 211M）；保留启用链、保留用户词典与自定义短语、保留 xhup_dicts/bgc.gram/zrlf/t2s 组/weasel/squirrel/preview/etc 及两个未引用 lua（用户决定保留）。
- 预检部署：`rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data`，看退出码 + `/tmp/rime.tools.INFO`（`6 success, 0 failure`）+ ERROR/WARNING 为空；然后在 fcitx5 菜单点「重新部署」并试打。
- 注释边界：本地文件/本地改动的上游文件加 `[LOCAL]` 注释；纯上游文件不动；数据文件不逐行注释；`moran_custom_phrases.txt`、`moran.userdb/` 不改。
- 未决项（拍板另行）：D1 本地 `__patch` 迁到 `*.custom.yaml`；D2 zrlf/`olf` 实测与修复；D4 英语混输；D5 `moran_fixed` 第二份 userdb；`sync/` 若再次触发「同步」会被重建（旧版在 `archive/step5/`）。

## 维护约定
见 AGENTS.md：改前备份到配置目录外、一次只改一个脚本/块、`rime_deployer --build` 预检 + `/tmp/rime.tools.INFO` 无 error、候选/上屏等真实行为由用户实测反馈。本文中 2026-12-25 之前的环境描述（ibus 路径、ibus-engine-rime 停进程、Lua 5.4 链接等）均为历史记录。
