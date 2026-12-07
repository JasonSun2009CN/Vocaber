import Foundation

struct Word: Identifiable, Codable, Hashable {
    let index: Int
    let word: String
    let partOfSpeech: String
    let definitionCN: String
    let definitionCNRaw: String?
    let definitionEN: String?
    let example: String?
    let audioPath: String?

    var id: Int { index }

    init(
        index: Int,
        word: String,
        partOfSpeech: String = "",
        definitionCN: String = "",
        definitionCNRaw: String? = nil,
        definitionEN: String? = nil,
        example: String? = nil,
        audioPath: String? = nil
    ) {
        self.index = index
        self.word = word
        self.partOfSpeech = partOfSpeech
        self.definitionCN = definitionCN
        self.definitionCNRaw = definitionCNRaw
        self.definitionEN = definitionEN
        self.example = example
        self.audioPath = audioPath
    }

    /// The source site uses a few non-standard abbreviations (for example `j.` and `a.`).
    /// Translate them for display while keeping the original in the data.
    var partOfSpeechLabel: String {
        switch partOfSpeech.lowercased() {
        case "n.": return "名词"
        case "v.": return "动词"
        case "j.", "adj.": return "形容词"
        case "a.", "adv.": return "副词"
        case "prep.": return "介词"
        case "i.": return "不及物动词"
        case "phr v.", "phr.": return "短语动词"
        default: return partOfSpeech
        }
    }

    enum CodingKeys: String, CodingKey {
        case index
        case word
        case partOfSpeech = "pos"
        case definitionCN = "definition_cn"
        case definitionCNRaw = "definition_cn_raw"
        case definitionEN = "definition_en"
        case example
        case audioPath = "audio"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        index = try container.decode(Int.self, forKey: .index)
        word = try container.decode(String.self, forKey: .word)
        partOfSpeech = try container.decodeIfPresent(String.self, forKey: .partOfSpeech) ?? ""
        definitionCN = try container.decodeIfPresent(String.self, forKey: .definitionCN) ?? ""
        definitionCNRaw = try container.decodeIfPresent(String.self, forKey: .definitionCNRaw)
        definitionEN = try container.decodeIfPresent(String.self, forKey: .definitionEN)
        example = try container.decodeIfPresent(String.self, forKey: .example)
        audioPath = try container.decodeIfPresent(String.self, forKey: .audioPath)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(word, forKey: .word)
        try container.encode(partOfSpeech, forKey: .partOfSpeech)
        try container.encode(definitionCN, forKey: .definitionCN)
        try container.encodeIfPresent(definitionCNRaw, forKey: .definitionCNRaw)
        try container.encodeIfPresent(definitionEN, forKey: .definitionEN)
        try container.encodeIfPresent(example, forKey: .example)
        try container.encodeIfPresent(audioPath, forKey: .audioPath)
    }
}
