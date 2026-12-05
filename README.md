# Vocaber 词库数据

来源：<https://cice.ruituschool.com/>（词测助手 · 托福进阶词汇3.0）
范围：List01 – List05，共 **250** 词，每 List 50 词。
导出字段：单词、词性、中文释义、英文释义、例句、发音音频。

## 目录结构

```
Vocaber/
├── data/
│   ├── toefl_advanced.json   # 总表：5 个 List 全部单词（程序读这个即可）
│   ├── List01.json … List05.json
├── markdown/
│   ├── List01.md … List05.md  # 人类阅读用的表格版
└── audio/
    └── List01-01-replica.mp3 … # 文件名规则：<List>-<序号>-<单词小写>.mp3
```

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
| `audio` | 音频相对路径（相对项目根目录），无音频时为 `null` |

## 音频

- 格式：MP3（ID3 头），由页面内嵌的 base64 音频解码导出。
- 关联方式：每条单词记录的 `audio` 字段直接指向 `audio/` 下的文件，按路径加载即可，无需再做单词→音频的匹配。
- 短语单词（如 `owing to`）文件名中的空格已转成 `-`。

## 备注

- 词性沿用原站缩写：`n.` 名词、`v.` 动词、`j.` 形容词、`a.` 副词、`prep.` 介词、`i.` 不及物动词、`phr v.` 短语动词。
- 本批 250 词的释义、例句、音频均无缺失；JSON 与 `audio/` 目录已逐一核对，路径全部有效。
