import SwiftUI

struct HowToAddListsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    intro

                    step(
                        number: "1",
                        title: "放入词表 JSON",
                        detail: "在项目的 data/ 文件夹里加入 List06.json（格式与 List01.json 相同）。"
                    )
                    step(
                        number: "2",
                        title: "放入音频（可选）",
                        detail: "把音频放进 audio/，并保证 JSON 里的 audio 字段是相对 App 资源根目录的路径。"
                    )
                    step(
                        number: "3",
                        title: "重新构建 App",
                        detail: "App 启动时会扫描 data/ 下所有 List*.json，按编号排序后放进「托福进阶词3.0」词书，不需要改代码。"
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("示例路径")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                        Text("data/List06.json\naudio/List06-01-word.mp3")
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundStyle(Theme.ink)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.surfaceMuted, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Text("词表列表由 WordListProviding 提供：BundledWordListRepository 自动发现文件，界面只负责展示返回的结果。")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .lineSpacing(3)
                }
                .padding(20)
            }
            .background(Theme.paper)
            .navigationTitle("添加词表")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("词表是自动发现的")
                .font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink)
            Text("新增内容不会被写死在代码里。放好文件并重新构建后，「托福进阶词3.0」里就会多出一个词表。")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .lineSpacing(3)
        }
    }

    private func step(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Theme.indigo)
                .frame(width: 28, height: 28)
                .background(Theme.accentSoft, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .lineSpacing(3)
            }
        }
    }
}
