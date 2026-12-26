# my-rime-moran-2027

**魔然 × 小鹤音形 自用 mod 版**

> 基于魔然（Moran）1.9 简体版与小鹤音形 v10.9s 的 fcitx5-rime 自用配置。
> 最近整理：2026-12-25（迁移 fcitx5-rime、配置精简、补充本地注释与维护文档）。
> 上游原始说明见 `README.moran.md` / `README-en.md`，上游更新日志见 `更新纪要.txt`。
> 安装/恢复步骤（git clone、部署、fcitx5 选择 wechat 主题的 zsh 命令）见仓库根目录 `../README.md`。

## 框架

1. **魔然 1.9 简体版**：取其 Lua 功能实现，部分模块改自 2.0 发布前 main 分支。
2. **小鹤音形 v10.9s**：音形部分码表（合并为 `moran_fixed_simp.dict.yaml`）。
3. **雾凇词库 202404**：gaboolic 根据雾凇基础词库转小鹤编码，即 `base.dict.yaml`。
4. 自制词库：`moran.chars.dict.yaml`（单字）与 `moran.words.dict.yaml`（词组）；`moran.extended.dict.yaml` 只聚合 `moran.chars`、`moran.words`、`base` 三个词库。

## 运行环境

- Debian forky/sid；fcitx5 5.1.25；fcitx5-rime 5.1.17；librime 1.18.0；librime-plugin-lua 1.18.0。
- 用户配置目录：`~/.local/share/fcitx5/rime`
- 共享数据目录：`/usr/share/rime-data`
- 启用方案（`default.custom.yaml`）：`moran`、`moran_fixed`；候选数 `page_size: 3`。
- 2026-12 之前的历史环境为 ibus-rime；`MEMORY.md` 中旧路径/日志均按历史记录阅读。

## mod 原则

1. 魔然上游功能 freeze，仅做维护与必要修补（本地手感修补记录在 `LOCAL_CHANGES.md`）。
2. 小鹤音形码表 freeze。

## 特点

1. 纯双拼，支持词语/整句输入。
2. 音形码表与小鹤原版保持一致体验，包括词组。
3. 音形支持简码：国`gok`。
4. 音形支持词语：一致`yivia`。
5. 音形支持全码五码：佳`jxrt,`、佳`jxrt.`、佳`jxrt/`。

## 全码三种打法的区别

1. 佳`jxrt,`（逗号）：模拟小鹤音形排序，弹出候选，供选择（四码+逗号时全码单字前置）。
2. 佳`jxrt.`（句号）：直出第一个全码候选，主打流畅，建议常用。
3. 佳`jxrt/`（斜杠）：五码单字模式，纯单字（走 script/语言模型排序）。

> 全码连打时，四码后的补码逗号会在查询串中后台替换为 `/`（例：`qimb,jimb,` → 查 `qimb/jimb/` 出「骐骥」）；单个 `qimb,` 仍是逗号模式。

## 其他常用功能

- **部件拆字**：Ctrl+I 开关拆分注释（`opencc/moran_chaifen.txt`）。
- **反查**：`` ` `` 虎码（部件）、`obh` 笔画、`ocj` 仓颉五代、`olf` 两分（现状见「已知问题」）。
- **日期/时间**：`orq` 日期、`ojq` 节气、`oxq` 星期、`osj` 时间（`lua/moran_shijian.lua`）。
- **数字大写**：`S123` 等（`lua/moran_number.lua`）。
- **开关**：Ctrl+F 汉字/漢字、Ctrl+U Unicode 区位注释、Ctrl+Q emoji、Ctrl+I 拆分、Ctrl+Shift+0 通/臺/港/寍。
- **标点与选词**：`;` 次选、`,` 候选/分隔、Tab 音节间跳转、数字键选词。
- **用户词标记与删除**：输入过的候选带 `# ` 标记（`is_in_user_dict`）；Ctrl+Delete 只对用户词库有记录的候选生效（`userdb_guard_processor`），其余吞键，避免误写墓碑。
- **自定义短语**：`moran_custom_phrases.txt`（`ccal` 艹、`fl` 分类、`jc` 叫、`jj` 间、`jw` 均等），始终置顶。
- **官网/启动**：输入 `omorj` 或 `ogrwh` 后回车打开魔然官网（`lua/moran_launcher.lua`）。
- **语言模型**：默认启用八股文语言模型 `zh-hans-t-essay-bgw.gram`；候选不按上文重排（`contextual_suggestions: false`），出简让全已关闭（`moran/ijrq/enable: false`）。
- **飞键**：已启用 `jn/jc`、`jm/jj`、`jy/jw`（见 `moran.schema.yaml` 文件尾 `__patch`）。

## 当前配置状态（2026-12-25 精简后）

- 配置目录约 **103M**：其中 `build/` 约 41M、`sync/` 约 24M 均为自动生成（可删可重建）；源配置约 38M。
- 目录结构：
  - Schema：`moran.schema.yaml`（主方案）、`moran.yaml`（algebra/key_bindings/octagram 中枢）、`moran_fixed.schema.yaml`（启用）、`moran_sentence.schema.yaml`、`moran_reverse.schema.yaml`、`moran_english.schema.yaml`、`tiger.schema.yaml`、`zrlf.schema.yaml`。
  - 词库：`base.dict.yaml`、`moran.chars.dict.yaml`、`moran.words.dict.yaml`、`moran.extended.dict.yaml`、`moran_fixed_simp.dict.yaml`、`tiger.dict.yaml`、`zrlf.dict.yaml`、`moran_english.dict.yaml`。
  - OpenCC：`moran_chaifen.*`、`moran_emoji.*`、`moran_dzing*` 在用；`moran_t2s.json` 及 TS 文件保留未引用。
  - Lua：`lua/*.lua`（由 `lua_translator|lua_filter|lua_processor@*模块名` 引用，不需要 `rime.lua`）；`lua/zrmdb.txt` 为辅助码数据。
  - 源素材/文档：`xhup_dicts/`（小鹤源数据，非运行时）、`moran_defs.yaml`、`recipe.yaml`、`preview/`、`etc/`、`weasel.custom.yaml`、`squirrel.yaml`、`zh-hans-t-essay-bgc.gram`（保留）。
- 2026-12-25 已移出配置目录（存放在 `~/backup/rime-fcitx5-20261225-185758/` 的 `quarantine/` 或 `archive/`，**未删除，可按原相对路径移回**）：
  - 6 个被注释 import 的大词库：`moran.essay`、`moran.thuocl`、`moran.tencent`、`moran.computer`、`moran.hanyu`、`moran.moe`；
  - 未启用方案：`moran_bj.schema.yaml`、`moran_aux.schema.yaml` + `lua/moran_aux_translator.lua`、`moran_japanese.schema.yaml` + `moran_japanese.dict.yaml`；
  - `.mimocode/`、旧 `.bak`/副本/`trash/`、旧 `sync/`、`moran.userdb.bak-20261203-005932/`、过时 `build/` 残留。
- 用户数据（**不要删、不要手改**）：
  - `moran.userdb/`：当前用户词典（LevelDB，精简前导出 10697 条）；
  - `moran_custom_phrases.txt`：自定义短语；
  - 任何 `*.userdb*` / `*.userdb.txt`。
  - 禁止对实时 `moran.userdb` 使用 `rime_dict_manager`（会压缩/改写 LevelDB）；导出请先复制到副本。
- 导出与备份：
  - 全量备份：`~/backup/rime-fcitx5-20261225-185758/rime/`
  - 用户词典导出：`~/backup/rime-fcitx5-20261225-185758/export/moran.userdb.export.txt`
  - 自定义短语副本：`~/backup/rime-fcitx5-20261225-185758/export/moran_custom_phrases.txt`
  - 精简方案与执行记录：`~/backup/rime-fcitx5-20261225-185758/PLAN.md`

## 部署与验证

```sh
# 命令行预检（必须带共享目录参数）
rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data
# 然后在 fcitx5 托盘/右键菜单点「重新部署」，再试打
```

- 部署成功的判定：退出码 0；`/tmp/rime.tools.INFO` 末行 `finished updating schemas: 6 success, 0 failure`；`/tmp/rime.tools.ERROR` 为空。
- fcitx5 的 stdout 指向 `/dev/null`，运行期报错日志不可靠；以 deployer 日志 + 实际试打为准。
- 试打用例：常用词/整句；用户词（带 `# `）；自定义短语（`ccal`、`fl`、`jc`、`jj`、`jw`）；`orq/ojq/oxq/osj`、`S123`、`omorj`；Ctrl+F/U/Q/I、Ctrl+Shift+0；`,`、`;`、Tab 跳转、`YYYY.`/`YYYY,`、Ctrl+Delete；方案菜单只有 moran/moran_fixed；反查 `` ` ``、`obh`、`ocj`。
- 系统未安装 `lua`/`luac`，Lua 改动无法静态检查；YAML 可用 `python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" FILE` 预检。
- `build/`、`sync/`、`moran.userdb/`、`user.yaml`、`moran_fixed_simp.txt` 自动生成；`.gitignore` 已忽略它们。`sync/` 由 fcitx5-rime「重新部署/同步」自动重建（约 24M）。

## 本地改动与上游边界

- 文件来源、哪些文件属于上游原版、哪些做了本地改动与注释：见 `LOCAL_CHANGES.md`。
- 维护约定与已知问题：见 `AGENTS.md`。
- 输入机制、修复记录与关键语义：见 `MEMORY.md`（2026-12-25 前含 ibus 时代历史记录）。
- 本地主要改动：`moran.schema.yaml` 文件尾 `__patch`、`moran.yaml` 文件尾 `__patch`（`YYXX.` 派生）、`lua/moran_express_translator.lua`（`slashify_full_code_commas`）、`lua/userdb_guard_processor.lua`、`lua/is_in_user_dict.lua`、`default.custom.yaml`、`key_bindings.yaml`。
- 上游升级前：先备份并 diff，不要把本地 `__patch` 和 `[LOCAL ...]` 标记冲掉；具体检查清单见 `LOCAL_CHANGES.md`。

## 已知问题（待后续处理）

- `olf`（两分查字）：`reverse_zrlf` 引用的 `zrlf` 不在 `schema/dependencies`，build 中无 zrlf 产物，是否失效待实测；`cangjie5` 靠共享 `/usr/share/rime-data/build/cangjie5.*` 兜底。
- `moran_english`：文件保留但 `table_translator@english` 已注释、未启用；从零部署不会重新生成 `build/moran_english.*`（当前 build 里的 4 个文件是历史产物），去留待后续决定。
- `moran_fixed` 的 `table_translator@fixed` 为 `enable_user_dict: true` 且未指定 `user_dict`，可能产生第二份用户词库；根目录自动生成的 `moran_fixed_simp.txt`（103B，`国 gok 1`）与它相关，待查。
- 每次在 fcitx5 里「重新部署」会自动重建 `sync/`（约 24M，已由 `.gitignore` 忽略）。
- 配置重编译时出现 13 条既有的 `circular dependencies` warning（非 error，注释前源同样如此）。
- `MEMORY.md` 中 2026-12-25 之前的部分路径/版本为 ibus 时代；当前以 `AGENTS.md`、`LOCAL_CHANGES.md` 为准。

## 致谢

- 上游魔然方案：[ksqsf/rime-moran](https://github.com/ksqsf/rime-moran)（作者与贡献者见 `README.moran.md`）。
- Rime / librime 项目与共享词库；小鹤音形码表；雾凇词库（gaboolic）；虎码、rime-ice 等上游素材；其授权与鸣谢见 `LICENSE`、`README.moran.md` 及各词库文件头。
