made with Qoder and Qwen3.8-Flash

# dslp

**EN** A bash CLI for a competitive-programming practice workspace. The file you are
typing lives in `slots/` and is a *hard link* to a file under `archive/`, so solving a
problem and filing it away are the same edit: you never copy code back and forth, and
every save lands in the archive straight away.

**中文** 面向竞赛刷题工作区的 bash CLI。你正在写的文件放在 `slots/`，它是 `archive/`
中对应文件的**硬链接**，于是「做题」和「归档」是同一件事：不用来回拷贝代码，保存即归档。

---

## Workspace layout / 目录结构

```
<workspace>/
├── slots/                  # what you are working on now / 当前在写的题
│   ├── A.cpp               # hard link of archive/contests/cf1144div2/A.cpp
│   └── some_other_name.cpp # a plain file, not bound / 普通文件，未绑定
├── inbox/                  # scratch files, no slot and no archive home yet
│                           # 暂存草稿：还没分配 slot、也未归档
├── archive/                # everything solved / 已完成的归档
│   ├── contests/cf1144div2/{A,B}.cpp
│   ├── practice/graph/cf1143g1.cpp
│   └── templates/graph/dijkstra.cpp
└── templates/              # seeds for `dslp create`/`add`: default.cpp, inbox.cpp
                            # 建文件用的模板：default.cpp 与 inbox.cpp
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
| `dslp add` | Pick a folder in `inbox/`, name a file, pick a template (cursor starts on `inbox.cpp`), fill its placeholders, create it under `inbox/`. | 在 `inbox/` 里选目录（可现建），输入文件名，选模板（光标停在 `inbox.cpp`），填表后在 `inbox/` 里建文件。 |
| `dslp start <slot>` | Pick a file in `inbox/`, hard-link `<slot>.cpp` to it. If the file starts with `// dslp:` comment lines, show them and ask once whether to run them (only `assign <slot> <archive>` is supported). | 选 `inbox/` 文件硬链到 `<slot>.cpp`；若文件以 `// dslp:` 注释开头，展示并询问后执行（仅支持 `assign <slot> <archive>`）。 |
| `dslp done` | Pick a file in `inbox/` and a folder in `archive/`, move it there keeping the inode (slot links survive). The archive name is always asked: no clash defaults to the original name; on a clash a name is required and empty re-asks. | 选 `inbox/` 文件与 `archive/` 目录，保持 inode 不变地移过去（slot 链接不受影响）；始终询问归档名：不重名时默认原名（留空即取），重名时必填、留空重问。 |
| `dslp cancel` | Pick a file in `inbox/` and delete it. | 选 `inbox/` 文件删除（已硬链的 slot 内容不丢）。 |
| `dslp assign <slot>` | Browse `archive/`, hard-link `<slot>.cpp` to that file. Replaces whatever the slot held. | 浏览 `archive/`，把 `<slot>.cpp` 硬链接到选中的文件；slot 原有内容直接替换。 |
| `dslp create <slot>` | Browse `archive/` to pick a folder (or create one), give the file a name, pick a template (cursor starts on `default.cpp`), fill its placeholders, hard-link the slot to the new file. | 浏览 `archive/` 选目录（可现建），输入文件名，选模板（光标停在 `default.cpp`），填表建文件，再把 slot 硬链上去。 |
| `dslp save <slot>` | Pick a folder in `archive/`, name a file, hard-link the slot's current file to that archive name. Refuses an existing name. | 选 `archive/` 目录、输入文件名，把 slot 当前文件硬链到该归档路径上；重名则拒绝。 |
| `dslp ensure <slot>` | Create a plain `<slot>.cpp` from `templates/default.cpp`. Never overwrites. | 用默认模板建一个不绑定任何文件的 `<slot>.cpp`；已存在则不动。 |
| `dslp reset <slot>` | Replace `<slot>.cpp` with a fresh copy of the default template, unbinding it from `archive/`. | 用默认模板重建 `<slot>.cpp`，与归档解绑；归档文件不受影响。 |
| `dslp resetall` | Reset every slot at once. | 一次重置所有 slot。 |
| `dslp remove <slot>` | Delete the slot; the archived file is untouched. | 只删 `slots/<slot>.cpp`，归档文件保留。 |
| `dslp clear` | Remove every slot. | 清空 `slots/`。 |
| `dslp contest <count>` | Create `archive/contests/<name>/` with `count` files, rename the generated letters in fzf, clear the slots and bind them. Refuses an existing name. | 在 `archive/contests/` 下新建比赛目录与 `count` 个文件，可在 fzf 里改题名，清空 slots 后全部链上；目录重名则拒绝。 |

`dslp help` and `dslp --version` round it out. 另有 `dslp help` 与 `dslp --version`。

## Template placeholders / 模板插值

Whenever a template seeds a file (`add`, `create`, and `ensure`/`reset`/`contest`
through `templates/default.cpp`), `{{…}}` fields are filled interactively first;
ESC at any prompt writes nothing. Templates without `{{` are copied untouched.

凡是模板落盘（`add`、`create`，以及经 `default.cpp` 的 `ensure`/`reset`/`contest`）
都会先交互填表；任意一步 ESC 即取消且不写文件。不含 `{{` 的模板原样复制。

| Token | Behaviour | 行为 |
| --- | --- | --- |
| `{{name}}` | required text; empty answer re-asks | 必填，空输入重问 |
| `{{name\|default}}` | empty answer takes the default | 空输入取默认值 |
| `{{name:slot}}` | typed slot; the default is the first existing slot sorting after the previous answer (first existing one at the start); **Tab** picks in fzf, ESC in fzf returns to typing | 手输 slot 名；默认值取已有 slot 中排在上一项输入之后的第一个（首问取最前的一个）；Tab 打开 fzf 选择，fzf 内 ESC 返回输入 |
| `{{name:archive}}` | fzf over `archive/`, value is the archive-relative path | fzf 选归档文件，取值为 archive 相对路径 |
| `{{name:inbox}}` | same over `inbox/` | 同上，浏览 `inbox/` |
| `{{loop Title}}` … `{{endloop}}` | repeats the block; asked `add a row? [y/N]` until not yes; no nesting | 循环块，问到不再答 y 为止；不可嵌套 |

`dslp init` also seeds `templates/inbox.cpp`, whose loop renders header
directives: files created from it start with `// dslp: assign <slot> <archive>`
lines. `dslp start` shows those lines after binding and runs the confirmed ones
(`assign` only; unknown directives warn and skip). 另播种 `templates/inbox.cpp`：
其循环会渲染出 `// dslp: assign <slot> <archive>` 头指令；`dslp start` 绑定后展示
并询问执行（仅支持 `assign`，其余告警跳过）。

## A round / 一次回合

```console
$ dslp new cf1144
dslp: workspace ready at ~/cp/cf1144
$ dslp contest 7
contest name: cf1144div2
dslp: contest: cf1144div2 with 7 problem(s): A B C D E F G (cleared 0 old slot(s))

[dslp:cf1144 7] $ vim slots/C.cpp             # the archive file itself, same inode
[dslp:cf1144 7] $ dslp reset A                # A turned out to be a warm-up
[dslp:cf1144 7] $ dslp assign H               # continue an old problem instead
```

## Behaviour worth knowing / 需要知道的行为

- **Links are hard.** A slot and its archive file are the same inode, so `slots/` and
  `archive/` must live on one filesystem, and an editor that saves by replacing the
  file (IntelliJ/CLion "Safe write", vim with backups) silently breaks the link — the
  slot keeps the new content, the archive the old. Re-`assign` after such a save.
  **链接是硬链接**：slot 与归档文件是同一个 inode，二者必须在同一文件系统；会“替换文件”
  方式的保存（IntelliJ/CLion 的 Safe write、开启备份的 vim）会悄悄断开链接——slot 里是新
  内容、归档里是旧内容，重新 `assign` 即可。
- **No state file.** Bindings are real filesystem links and a crashed session leaves
  nothing inconsistent. Nothing records which archive file a slot was bound to —
  `ls -i slots archive` (shared inode number) is as close as it gets now.
  **没有配置文件**：绑定就是文件系统里的链接，中途崩溃也不会留下不一致状态；但没有任何地方
  记录 slot 当初链到归档的哪个文件，只能靠 `ls -i slots archive` 对比 inode 号。
- **`DSLP_HOME` lives in one shell.** Set by `init`/`new`, cleared by `deactivate`. While
  it is set the prompt is prefixed with `[dslp:<workspace> <slots>]`.
  **`DSLP_HOME` 只存在于当前 shell**：`init`/`new` 设置、`deactivate` 清除；设置期间提示符
  前会显示 `[dslp:<工作区> <slot 数>]`。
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
