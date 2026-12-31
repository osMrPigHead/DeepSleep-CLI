made with Qoder and Qwen3.8-Flash

# dslp

**EN** A bash CLI for a competitive-programming practice workspace. The file you are
typing lives in `slots/` and is a *relative symlink* into `archive/`, so solving a
problem and filing it away are the same edit: you never copy code back and forth, and
`dslp list` always tells you where each slot points.

**中文** 面向竞赛刷题工作区的 bash CLI。你正在写的文件放在 `slots/`，它是指向 `archive/`
的**相对符号链接**，于是「做题」和「归档」是同一件事：不用来回拷贝代码，`dslp list`
随时告诉你每个 slot 指向哪里。

---

## Workspace layout / 目录结构

```
<workspace>/
├── slots/                  # what you are working on now / 当前在写的题
│   ├── A.cpp -> ../archive/contests/cf1144div2/A.cpp
│   └── some_other_name.cpp # a plain file, not bound / 普通文件，未绑定
├── archive/                # everything solved / 已完成的归档
│   ├── contests/cf1144div2/{A,B}.cpp
│   ├── practice/graph/cf1143g1.cpp
│   └── templates/graph/dijkstra.cpp
└── templates/              # seeds for `dslp create`, incl. default.cpp
                            # create 用的模板，含 default.cpp
```

`archive/` has no special subdirectories — `contests`, `practice` and `templates` are
only the three categories `dslp create` will let you put new files under. Add whatever
you like below them.

`archive/` 下的子目录本身没有特殊含义 —— `contests`、`practice`、`templates` 只是
`dslp create` 允许写入的三个分类，往深处怎么组织都行。

## Requirements / 依赖

- **bash** 4 or newer — `dslp` is a shell function, not an executable: it has to change
  your directory, your environment and your prompt.
  `dslp` 是 shell 函数而不是可执行脚本：它需要改当前目录、环境变量和提示符。
- **fzf** — every picker.
- **bat** or **batcat** — optional, used for previews; falls back to `cat`.

## Install / 安装

```bash
bash install.sh
```

Builds `dist/dslp.bash` from `src/`, puts it in `~/.local/share/dslp/`, adds a stub at
`~/.local/bin/dslp`, and appends a marked source block to `~/.bashrc`. Re-running it
replaces that block instead of stacking another one.

从 `src/` 生成 `dist/dslp.bash`，装到 `~/.local/share/dslp/`，在 `~/.local/bin/dslp`
放一个提示桩，并往 `~/.bashrc` 末尾追加一段带标记的 source 块。重复运行只会替换该块，
不会叠加。

Open a new shell to activate, or run `. ~/.local/share/dslp/dslp.bash`.

新开终端生效，或者手动 `. ~/.local/share/dslp/dslp.bash`。

To remove: delete the `# BEGIN dslp` … `# END dslp` block from `~/.bashrc`, then
`rm -rf ~/.local/share/dslp ~/.local/bin/dslp`.

卸载：删掉 `~/.bashrc` 里 `# BEGIN dslp` 到 `# END dslp` 的那段，再
`rm -rf ~/.local/share/dslp ~/.local/bin/dslp`。

## CLion terminal / CLion 终端

`dslp init` also drops a `.clion-terminal.sh` (kept if it already exists) that sources
your `~/.bashrc` and runs `dslp init`, so every CLion terminal opens with the workspace
already activated. Point CLion at it:

`dslp init` 还会生成 `.clion-terminal.sh`（已存在则不覆盖）：它先 source `~/.bashrc`
再执行 `dslp init`，这样 CLion 里每个终端打开时工作区就已激活。按下面配置：

Settings → Tools → Terminal:

| 配置项 | 值 |
| --- | --- |
| Shell path | `/bin/bash --rcfile .clion-terminal.sh -i` |
| Start directory | `$ProjectFileDir$` |

Click Apply → OK. 点击 Apply → OK。

## Commands / 命令

| Command | English | 中文 |
| --- | --- | --- |
| `dslp new <dir>` | `mkdir`, `cd`, then init. | 建目录、进入、初始化。 |
| `dslp init` | Lay down the skeleton here, activate this directory. | 在当前目录建好骨架并激活。 |
| `dslp deactivate` | Stop tracking the workspace; files stay. | 停用工作区，文件不动。 |
| `dslp assign <name>` | Browse `archive/`, bind `<name>.cpp` to that file. Replaces whatever the slot held. | 浏览 `archive/`，把 `<name>.cpp` 链到选中的文件；slot 原有内容直接替换。 |
| `dslp create <name>` | Browse `archive/` to pick a folder (or create one), give the file a name, pick a template, bind the slot to the new file. | 浏览 `archive/` 选目录（可现建），输入文件名，选模板建文件，再把 slot 链上去。 |
| `dslp ensure <name>` | Create an unbound `<name>.cpp` from `templates/default.cpp`. Never overwrites. | 用默认模板建一个不绑定任何文件的 `<name>.cpp`；已存在则不动。 |
| `dslp release <name>` | Unbind the slot, leaving a plain file with default content. | 解绑，改成一个不链接归档的普通文件（内容为默认模板）。 |
| `dslp release-all` | Release every bound slot at once. | 一次解绑所有已绑定的 slot。 |
| `dslp remove <name>` | Delete the slot; the archived file is untouched. | 只删 `slots/<name>.cpp`，归档文件保留。 |
| `dslp clean` | Remove every slot. | 清空 `slots/`。 |
| `dslp contest <count>` | Create `archive/contests/<name>/` with `count` files, rename the generated letters in fzf, clear the slots and bind them. Refuses an existing name. | 在 `archive/contests/` 下新建比赛目录与 `count` 个文件，可在 fzf 里改题名，清空 slots 后全部链上；目录重名则拒绝。 |
| `dslp list` | Show each slot and the archive path it is bound to. | 列出每个 slot 及其绑定的归档路径。 |

`dslp help` and `dslp --version` round it out. 另有 `dslp help` 与 `dslp --version`。

## A round / 一次回合

```console
$ dslp new cf1144
dslp: workspace ready at ~/cp/cf1144
$ dslp contest 7
contest name: cf1144div2
dslp: contest: cf1144div2 with 7 problem(s): A B C D E F G (cleared 0 old slot(s))

[dslp:cf1144 7/7] $ vim slots/C.cpp          # editing the archive file itself
[dslp:cf1144 7/7] $ dslp list
NAME   LINK
A      contests/cf1144div2/A.cpp
B      contests/cf1144div2/B.cpp
C      contests/cf1144div2/C.cpp
       …
G      contests/cf1144div2/G.cpp
[dslp:cf1144 6/7] $ dslp release A          # A turned out to be a warm-up
[dslp:cf1144 6/7] $ dslp assign H           # continue an old problem instead
```

## Behaviour worth knowing / 需要知道的行为

- **Links are relative.** `ln -srf` writes `../archive/...`, so the workspace can be
  moved, zipped or synced and the bindings survive.
  **链接是相对的**：写成 `../archive/...`，整个工作区可以随意搬动、打包、同步。
- **No state file.** `dslp list` reads the symlinks, so hand-made links in `slots/` show
  up correctly and a crashed session leaves nothing inconsistent.
  **没有配置文件**：`dslp list` 直接读符号链接，手工建的链接一样能显示。
- **`DSLP_HOME` lives in one shell.** Set by `init`/`new`, cleared by `deactivate`. While
  it is set the prompt is prefixed with `[dslp:<workspace> <bound>/<total>]`.
  **`DSLP_HOME` 只存在于当前 shell**：`init`/`new` 设置、`deactivate` 清除；设置期间提示符
  前会显示 `[dslp:<工作区> <已绑定>/<总数>]`。
- **Pickers browse one directory at a time.** They list names, not paths, `..` goes back,
  and a folder is entered rather than chosen. In `dslp create` the folder list also offers
  `[ok]` to use the current directory and `[+]` to create one — both only inside
  `archive/contests`, `archive/practice` or `archive/templates`, so nothing is ever written
  directly into `archive/`.
  **选择界面逐级浏览**：只显示名字，`..` 返回上一级，回车进入目录而不是选中它；
  `dslp create` 额外提供 `[ok]` 确认当前目录、`[+]` 新建目录，二者只在
  `archive/` 的三个分类内出现，因此无法直接在 `archive/` 下建东西。
- **ESC aborts.** Every text prompt cancels on ESC or Ctrl-D before anything is written;
  arrow keys are ignored. fzf cancels the same way.
  **ESC 取消**：所有文本输入按 ESC 或 Ctrl-D 即中止，此时尚未写任何文件；方向键不会插入
  乱码；fzf 同样按 ESC 取消。
- **Tab completion** lists subcommands, and for the slot commands the names already in
  `slots/`. The command list is derived from the `__dslp_cmd_*` functions, so it cannot
  drift from what actually exists.
  **Tab 补全**：补子命令名，slot 类命令补 `slots/` 里已有的名字；命令列表由
  `__dslp_cmd_*` 函数反查得到，不会和实际命令脱节。

## Development / 开发

Sources are split by module and the artifact is a single file, because a sourced library
cannot load its own modules without depending on the checkout path.

源码按模块拆分，产物是单文件 —— 被 source 的库没法在不依赖仓库路径的前提下自己加载模块。

```
src/preamble.bash     constants and the DSLP_HOME contract
src/lib/*.bash        util, browse, input, prompt, complete
src/cmd/*.bash        one file per subcommand
src/main.bash         the dslp() dispatcher
build.sh              concatenates them into dist/dslp.bash, with checks
dev.bash              source this to test src/ without building
install.sh            build.sh + copy + ~/.bashrc block
```

```bash
bash build.sh          # -> dist/dslp.bash
. ./dev.bash           # load src/ straight into your shell
```

Adding a command means adding `src/cmd/foo.bash` that defines `__dslp_cmd_foo`; the
dispatcher finds it by name and `build.sh` fails the build if the file and the function
disagree. Completion picks the new command up automatically.

加一条命令只需新增 `src/cmd/foo.bash` 并定义 `__dslp_cmd_foo`：分发器按函数名派发，
两者不一致时 `build.sh` 会直接报错；补全也会自动带上新命令。

## License

MIT — see [LICENSE](LICENSE).
