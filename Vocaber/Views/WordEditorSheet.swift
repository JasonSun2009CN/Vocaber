import SwiftUI

/// Create or edit a word inside a user-created list.
struct WordEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let isEditing: Bool
    private let onSave: (WordDraft) -> Void

    @State private var draft: WordDraft

    init(word: Word?, onSave: @escaping (WordDraft) -> Void) {
        self.isEditing = word != nil
        self.onSave = onSave
        _draft = State(initialValue: word.map { WordDraft(word: $0) } ?? WordDraft())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("单词或短语", text: $draft.word)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(.title3, design: .serif, weight: .semibold))

                    TextField("词性，例如 n. / v. / adj.", text: $draft.partOfSpeech)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("单词")
                } footer: {
                    Text("词性会显示在单词旁边，可以留空。")
                }

                Section("释义") {
                    TextField("中文释义", text: $draft.definitionCN, axis: .vertical)
                    TextField("英文释义（可选）", text: $draft.definitionEN, axis: .vertical)
                }

                Section("例句") {
                    TextField("例句（可选）", text: $draft.example, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle(isEditing ? "编辑单词" : "添加单词")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!draft.isValid)
                }
            }
            .tint(Theme.indigo)
        }
    }
}
