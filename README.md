# my-rime-moran-2027

**魔然 × 小鹤音形 自用 mod 版** —— fcitx5-rime 配置仓库（Rime 配置 + WeChat 主题）。

> 详细功能、全码打法、Lua/OpenCC/词库结构、精简记录与已知问题见 [`rime/README.md`](rime/README.md)。
> 维护约定、机制笔记、本地改动清单分别在 `rime/AGENTS.md`、`rime/MEMORY.md`、`rime/LOCAL_CHANGES.md`。

## 仓库内容

- `rime/`：魔然 1.9 简体 + 小鹤音形 v10.9s 的 fcitx5-rime 配置（方案 `moran`、`moran_fixed`）。
- `themes/wechat/`：WeChat 风格 fcitx5 皮肤（`theme.conf` + `panel.svg` + `highlight.svg`）。
- 不跟踪：`rime/build/`、`rime/sync/`、`rime/moran.userdb/`、`rime/user.yaml`、`rime/moran_fixed_simp.txt`、`pinyin/`、`rime.bak/`、其他主题（规则见 `.gitignore` 与 `rime/.gitignore`）。
- 用户词典 `moran.userdb/` 属于运行时个人数据，不在仓库里；需要另行备份/迁移。

## 安装步骤（未来恢复用）

环境：Debian/Ubuntu + fcitx5-rime（Wayland/X11 均可）。

### 1. 安装依赖

```zsh
sudo apt update
sudo apt install -y fcitx5 fcitx5-rime librime-bin librime-plugin-lua librime-plugin-octagram
```

> 可选：`fcitx5-config-qt`（图形配置工具）；`fcitx5-chinese-addons` 非必需。

### 2. 备份旧目录并 git clone

```zsh
# 如已有 fcitx5 用户数据目录，先整目录备份（含 pinyin 用户词等）
if [[ -e ~/.local/share/fcitx5 ]]; then
  mv ~/.local/share/fcitx5 ~/.local/share/fcitx5.bak-$(date +%Y%m%d-%H%M%S)
fi

git clone https://github.com/bosbyj/my-rime-moran-2027.git ~/.local/share/fcitx5
```

### 3. 修正 sync_dir 并首次部署

`rime/installation.yaml` 里的 `sync_dir` 是绝对路径，若当前 `$HOME` 不同则先改成自己的路径（同一路径可跳过）：

```zsh
sed -i "s#^sync_dir:.*#sync_dir: \"$HOME/.local/share/fcitx5/rime/sync\"#" \
  ~/.local/share/fcitx5/rime/installation.yaml

# 命令行部署预检（必须带共享目录参数）
rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data
```

部署成功的判定：退出码 0；`/tmp/rime.tools.INFO` 末行 `finished updating schemas: 6 success, 0 failure`；`/tmp/rime.tools.ERROR` 为空。
若提示缺少 `rime_deployer`、Lua 或语言模型，检查第 1 步是否装了 `librime-bin`、`librime-plugin-lua`、`librime-plugin-octagram`。

### 4. 在 fcitx5 中选择 wechat 主题（zsh 命令）

皮肤文件已经随仓库在 `~/.local/share/fcitx5/themes/wechat/`；下面的 zsh 命令把 `classicui.conf` 的 `Theme` 与 `DarkTheme` 都设为 `wechat`，再让 fcitx5 重载配置：

```zsh
conf="${XDG_CONFIG_HOME:-$HOME/.config}/fcitx5/conf/classicui.conf"
mkdir -p "${conf:h}"
touch "$conf"

# 写 Theme=wechat 和 DarkTheme=wechat（有则替换，无则追加）
for kv in "Theme=wechat" "DarkTheme=wechat"; do
  key=${kv%%=*}; val=${kv#*=}
  if grep -q "^${key}=" "$conf"; then
    sed -i "s#^${key}=.*#${key}=${val}#" "$conf"
  else
    echo "${key}=${val}" >> "$conf"
  fi
done

# 重载配置；若 fcitx5 尚未运行则启动
fcitx5-remote -r 2>/dev/null || fcitx5 -d
```

确认生效：

```zsh
grep -E '^(Dark)?Theme=' ~/.config/fcitx5/conf/classicui.conf
```

> 图形方式等价于 `fcitx5-configtool` → 附加组件 → 经典用户界面 → 主题 / 深色主题 选 `WeChat`。
> 若 `fcitx5-remote -r` 后皮肤没刷新，可执行 `fcitx5 -rd` 替换运行中的实例。

### 5. 启用 fcitx5 / Rime 并试打

- 首次使用需要在 fcitx5 输入法配置里加入 `Rime`（或直接运行 `fcitx5-configtool`）。
- 输入法菜单点「重新部署」后试打：常用词、整句、`;` 次选、Tab 音节跳转、`jxrt.` 全码直出、`ccal` 等自定义短语。
- 需要时可用 `fcitx5 -d` 启动 fcitx5。

## 以后更新

```zsh
git -C ~/.local/share/fcitx5 pull --ff-only
rime_deployer --build ~/.local/share/fcitx5/rime /usr/share/rime-data
```

然后在 fcitx5 菜单点「重新部署」。注意：`build/`、`sync/`、`moran.userdb/` 等是本地生成物，`git pull` 不会覆盖它们。

## 注意事项

- `rime/moran.userdb/` 是用户词典（LevelDB），不随仓库同步；迁移时从旧机备份复制，且**不要**对实时 `moran.userdb` 使用 `rime_dict_manager`。
- `rime/moran_custom_phrases.txt` 是自定义短语，已随仓库跟踪。
- 若系统 `rime-data` 版本升级导致手感变化，请对照 `rime/default.custom.yaml` 的「保持既有手感」补丁及 `rime/LOCAL_CHANGES.md` 检查。
- 许可证：本仓库主体沿用魔然方案的 [CC-BY 4.0](LICENSE)（各文件另有声明者从其声明，如部分 Lua 文件为 GPLv3/MIT）。
