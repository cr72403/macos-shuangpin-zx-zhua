# macOS 自带小鹤双拼：用 `zx` 打出「抓」

> 不安装第三方输入法，只改 macOS 自带「简体双拼」里的「自定义短语」。

记录日期：2026-12-27  
实测环境：macOS 27.2.1（26B131），Apple Silicon Mac，系统自带「简体拼音 → 简体双拼（小鹤布局）」

---

## 问题

系统自带简体拼音，切到小鹤双拼并开启模糊拼音（含 `z ↔ zh`、`c ↔ ch`、`s ↔ sh` 等）后：

- 想打「抓」（`zhuā`），输入 `zx` 打不出来。
- 候选是「执行 / 最新 / 在线 / 咨询 / 造型 / 自信」这类词，而不是单字「抓」。
- 输入 `vx`（标准小鹤编码）才能打出「抓」。

## 原因

小鹤双拼里声母、韵母各占一个键位：

| 拼音部分 | 按键 |
|---|---|
| 声母 `zh` | `V` |
| 声母 `z` | `Z` |
| 韵母 `ua` | `X` |

所以：

- `vx` = `zh + ua` = `zhua` → 抓 ✅
- `zx` = `z + ua` = `zua` → 普通话里没有 `zua` 这个音节 ❌

系统自带的「纠正模糊拼音」只在**合法音节**层面做 `z/zh` 等替换，不能把无效的 `zua` 改写成 `zhua`，也不支持在双拼里自定义模糊规则。同时 `zx` 会被输入法当成双字词的简拼（`z` + `x`），于是优先出现「执行、最新、在线」等候选。

## 解决方案：用「自定义短语」把「抓」加进 `zx` 候选

原理：macOS 的「自定义短语 / 文本替换」会进入输入法候选或直接展开，相当于给 `zx` 增加一个固定的用户词条。

### 步骤

1. 切换到系统自带「简体双拼」。
2. 点菜单栏输入法图标（显示「双」的图标）→ **编辑自定义短语…**  
   （也可以从「系统设置 → 键盘 → 文字输入 → 编辑… → 文字替换」进入。）
3. 点左下角 **+**，新增一条：

   | 输入码 | 短语 |
   |---|---|
   | `zx` | 抓 |

4. 点 **添加**，再点 **完成**。
5. 回到任意输入框，输入 `zx`。此时「抓」会出现在候选列表中（刚开始通常排在「执行」后面，是第 2 候选）。
6. 选一次「抓」。如果开启了「调整词频」（默认开启），系统会记住这次选择，之后 `zx` 的第一候选就是「抓」，按空格即可上屏。

### 验证结果

输入 `zx` 后的候选列表会变成：

```text
抓  执行  最新  在线  咨询  造型  …
```

按空格或数字 `1` 输出：`抓`。

### 检查当前配置

```sh
# 查看系统双拼设置（小鹤布局应为 shuangpinLayout = 4，模糊拼音已开）
defaults read com.apple.inputmethod.CoreChineseEngineFramework \
  | grep -E 'shuangpinLayout|fuzzyPinyinEnabled|fuzzyPinyinPairs|pinyinDialect'

# 查看「自定义短语」条目（需要读取键盘服务数据库）
sqlite3 "$HOME/Library/KeyboardServices/TextReplacements.db" \
  "SELECT ZSHORTCUT, ZPHRASE FROM ZTEXTREPLACEMENTENTRY WHERE ZSHORTCUT = 'zx';"
```

仓库内也附了一键检查脚本：

```sh
./scripts/check.sh
```

## 注意事项

- 这是**系统级文字替换**，不是修改双拼的模糊音规则。系统原来的模糊拼音设置保持不变。
- 「自定义短语」会随 iCloud（Apple ID）同步到登录同一账号的 iPhone / iPad 等设备。
- 在 ABC 等英文输入法里，输入 `zx` 再按空格也可能展开成「抓」，这是文字替换的全局副作用；如果介意，可以删除该短语。
- 删除方法：输入法菜单 → **编辑自定义短语…** → 选中 `zx / 抓` → 点 **−** 移除。
- 系统更新可能重置或保留该条目；升级后可用 `scripts/check.sh` 复查。

## 试过但没用的方法

- **改 `fuzzyPinyinPairs`**：往 `com.apple.inputmethod.CoreChineseEngineFramework` 的 `fuzzyPinyinPairs` 里追加自定义项（如 `zua_zhua`）不会被内置引擎识别；系统只认固定模糊音组合。
- **改 `pinyinDialect` 方言设置**：切换方言不会让 `zua` 变成 `zhua`，`zx` 候选不变。
- **安装鼠须管（Rime）**：通过小鹤双拼 + `derive/^zh/z/` 可以真正实现 `zx → 抓`，但需要额外安装并切换输入法；本次没有走这条路。

## 相关文件位置

| 内容 | 位置 |
|---|---|
| 系统双拼偏好设置 | `com.apple.inputmethod.CoreChineseEngineFramework`（`defaults` 域） |
| 自定义短语数据库 | `~/Library/KeyboardServices/TextReplacements.db` |

## License

MIT
