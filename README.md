# Vocaber

一个用来背单词的 iPhone App 原型。词表按 List 分类，支持两种查看方式：

- **列表**：一次看到整表，包含词性、中英文释义、例句和发音。
- **卡片**：一次只出现一个单词，轻点翻面看释义，左右滑动切换。

词库按 **单词书 → 词表 → 单词** 三层组织。内置的 `List01–List30` 全部放在「托福进阶词3.0」这本词书里，也可以新建自己的单词书和词表，或者给任意单词加星标。

## 快速开始

环境：Xcode 15+、iOS 17+（当前用 Xcode 26.5 验证）。

1. 双击打开 `Vocaber.xcodeproj`。
2. 左侧选中 **Vocaber** target → **Signing & Capabilities** → 选择你的 **Team**（个人 Apple ID 也可以）。
3. 在 Xcode 顶部选择你的 iPhone，点击 Run。

没有开发者账号时，免费签名安装的 App 需要每 7 天重新运行一次，这是 iOS 的限制。

### 命令行构建（模拟器）

```bash
xcodebuild -project Vocaber.xcodeproj -scheme Vocaber \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath .build build CODE_SIGNING_ALLOWED=NO
```

## 单词书、自定义词表和星标

- **单词书**：首页按词书展示。内置书「托福进阶词3.0」包含 `data/` 里的全部 List；点「新建单词书」可以创建自己的词书。
- **自定义词表**：进入自定义词书，点右上角 `+` 新建词表，再点 `+` 添加单词（单词、词性、中英文释义、例句）。自定义单词没有音频。
- **星标单词**：列表和卡片右上角都有星标按钮，点首页的「星标单词」可以集中复习所有收藏。
- **重命名 / 删除**：自定义词书和词表都可以在对应页面的 `···` 菜单里重命名或删除。

用户数据保存在 App 的 Application Support 目录，内置词库仍然只读：

```
Library/Application Support/Vocaber/custom_books.json   # 自定义词书、词表和单词
Library/Application Support/Vocaber/starred_words.json  # 星标单词
```

## 添加新词表

1. 在 `data/` 放入新的词表文件，例如 `List06.json`，格式与 `List01.json` 一致（字段说明见文末）。
2. 把对应音频放进 `audio/`，并让 JSON 的 `audio` 字段保持相对路径，例如 `audio/List06-01-word.mp3`。
3. 在 Xcode 里重新编译运行。「托福进阶词3.0」词书里会自动出现 `List06`，并按编号排序。

`data/` 和 `audio/` 在 Xcode 里是 **folder reference**，新增文件会被整个文件夹带进 App 资源，不需要往项目里拖文件。

### 代码里的词表接口

UI 只依赖这个协议，不关心数据来自哪里：

```swift
protocol WordListProviding {
    func fetchBooks() throws -> [WordBook]
}
```

`BundledWordListRepository` 会：

1. 扫描 App 资源里 `data/` 下的 `List*.json`，按文件名自然排序；
2. 如果没有任何分表文件，则回退读取 `data/toefl_advanced.json`；
3. 返回给 `VocabularyStore`，首页据此生成「托福进阶词3.0」的词书卡片。

要换数据源（例如以后从网络或 App 文档目录读取），实现一个新的 `WordListProviding` 即可。

## 项目结构

```
Vocaber/
├── Vocaber.xcodeproj/          # 直接用 Xcode 打开
├── project.yml                 # XcodeGen 配置（可选，用于重新生成项目）
├── Vocaber/
│   ├── App/                    # App 入口
│   ├── Models/                 # Word / WordList / WordBook / StarredWord
│   ├── Services/               # 词表发现、用户数据持久化、状态、音频播放
│   ├── Theme/                  # 颜色与字体
│   ├── Views/                  # 首页、单词书、词表、星标、列表/卡片模式
│   └── Assets.xcassets/        # App 图标与强调色
├── data/
│   ├── toefl_advanced.json     # 总表：全部 List
│   └── List01.json … List30.json
├── audio/
│   └── List01-01-replica.mp3 … # 文件名规则：<List>-<序号>-<单词小写>.mp3
├── markdown/
│   └── List01.md … List30.md   # 人类阅读用的表格版
└── tools/make_icon.swift       # 重新生成 App 图标
```

项目文件由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 生成。只有修改 `project.yml` 时才需要重新运行 `xcodegen generate`；平时直接改 Swift 文件即可。

---

# 词库数据

来源：<https://cice.ruituschool.com/>（词测助手 · 托福进阶词汇3.0）
当前词表：List01 – List30，共 **1500** 词，每 List 50 词。
导出字段：单词、词性、中文释义、英文释义、例句、发音音频。

## JSON 结构（data/toefl_advanced.json）

```jsonc
{
  "source": "https://cice.ruituschool.com/",
  "book": "托福进阶词汇3.0",
  "subject": "TOEFL",
  "exported_at": "2026-12-05T...",
  "lists": [
    {
      "id": "List01",
      "title": "List01",
      "words": [
        {
          "index": 1,
          "word": "replica",
          "pos": "n.",
          "definition_cn": "仿制品",
          "definition_cn_raw": "(n.) 仿制品",
          "definition_en": "a very good or exact copy of something",
          "example": "We bought a small replica of the Eiffel Tower.",
          "audio": "audio/List01-01-replica.mp3"
        }
      ]
    }
  ]
}
```

### 字段说明

| 字段 | 含义 |
|---|---|
| `index` | List 内序号（1–50） |
| `word` | 单词 / 短语 |
| `pos` | 词性（原站记号，见下方备注） |
| `definition_cn` | 中文释义（已剥掉前面的词性括号） |
| `definition_cn_raw` | 中文释义原始文本，如 `(n.) 仿制品` |
| `definition_en` | 英文释义 |
| `example` | 例句 |
| `audio` | 音频相对路径（相对 App 资源根目录），无音频时为 `null` |

## 音频

- 格式：MP3（ID3 头），由页面内嵌的 base64 音频解码导出。
- 关联方式：每条单词记录的 `audio` 字段直接指向 `audio/` 下的文件，按路径加载即可，无需再做单词→音频的匹配。
- 短语单词（如 `owing to`）文件名中的空格已转成 `-`。

## 备注

- 词性沿用原站缩写：`n.` 名词、`v.` 动词、`j.` 形容词、`a.` 副词、`prep.` 介词、`i.` 不及物动词、`phr v.` 短语动词。App 里会转换成中文词性显示。
- 本批 1500 词的释义、例句、音频均无缺失；JSON 与 `audio/` 目录已逐一核对，路径全部有效。
