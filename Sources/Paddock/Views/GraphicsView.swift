import SwiftUI

private struct GraphicsResolution: Identifiable, Hashable {
    let width: Int
    let height: Int
    var id: String { "\(width)x\(height)" }
    var title: String { "\(width) × \(height)" }

    static let common = [
        GraphicsResolution(width: 1280, height: 720),
        GraphicsResolution(width: 1600, height: 900),
        GraphicsResolution(width: 1920, height: 1080),
        GraphicsResolution(width: 2560, height: 1440),
        GraphicsResolution(width: 3440, height: 1440),
        GraphicsResolution(width: 3840, height: 2160),
    ]
}

struct GraphicsView: View {
    @ObservedObject var model: PaddockController

    private var resolution: Binding<String> {
        Binding(
            get: { "\(model.configuration.width)x\(model.configuration.height)" },
            set: { value in
                guard let selected = GraphicsResolution.common.first(where: { $0.id == value }) else { return }
                model.configuration.width = selected.width
                model.configuration.height = selected.height
            }
        )
    }
    private var profile: Binding<GraphicsProfile?> {
        Binding(
            get: { model.configuration.graphicsProfile },
            set: { model.configuration.graphicsProfile = $0 }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 16) {
                SectionLabel(text: "Экран")
                Picker("Разрешение", selection: resolution) {
                    if !GraphicsResolution.common.contains(where: { $0.id == resolution.wrappedValue }) {
                        Text("Текущее · \(model.configuration.width) × \(model.configuration.height)")
                            .tag(resolution.wrappedValue)
                    }
                    ForEach(GraphicsResolution.common) { value in
                        Text(value.title).tag(value.id)
                    }
                }
                Text("Игра запускается в окне без рамок на внешнем мониторе. Выберите его физическое разрешение для чёткой картинки.")
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }.paddockPanel()

            VStack(alignment: .leading, spacing: 16) {
                SectionLabel(text: "Профиль качества")
                Picker("Профиль", selection: profile) {
                    Text("Не изменять настройки игры").tag(GraphicsProfile?.none)
                    ForEach(GraphicsProfile.allCases) { value in
                        Text(value.title).tag(Optional(value))
                    }
                }
                if let selected = model.configuration.graphicsProfile {
                    Label(selected.details, systemImage: "sparkles")
                        .font(.callout).foregroundStyle(.secondary)
                } else {
                    Label("Paddock сохранит текущие параметры качества из video.ini.", systemImage: "lock.open")
                        .font(.callout).foregroundStyle(.secondary)
                }
                Text("Профиль управляет сглаживанием, анизотропной фильтрацией, тенями, отражениями, дымом и постобработкой.")
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }.paddockPanel()

            Label("Изменения сохраняются вместе с пресетом и применяются при следующем запуске заезда.", systemImage: "info.circle")
                .font(.caption).foregroundStyle(.secondary)
        }
        .disabled(model.gameRunning || model.operation != nil)
    }
}
