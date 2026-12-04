import SwiftUI
import UniformTypeIdentifiers

struct DocumentsView: View {
    @EnvironmentObject var session: SessionStore
    @State private var presets: [PresetDoc] = []
    @State private var sql = "SELECT id, \"Фамилия\", \"Имя\", \"Статус\" FROM \"Кандидат\" ORDER BY id;"
    @State private var result: SQLRunResponse?
    @State private var error: String?
    @State private var loading = false
    @State private var exportData: Data?
    @State private var showExporter = false

    var body: some View {
        List {
            Section("Готовые документы") {
                ForEach(presets) { p in
                    Button(p.title) { sql = p.sql }
                }
            }
            Section("SQL-запрос") {
                TextEditor(text: $sql).frame(minHeight: 140).font(.system(.footnote, design: .monospaced))
                HStack {
                    Button("Выполнить") { Task { await run() } }.buttonStyle(.borderedProminent)
                    Button("Экспорт CSV") { Task { await export() } }.buttonStyle(.bordered)
                }
            }
            if let error { Section { Text(error).foregroundStyle(.red) } }
            if loading { ProgressView() }
            if let result {
                Section("Результат: \(result.rows.count) строк") {
                    ScrollView(.horizontal) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                ForEach(result.columns, id: \.self) { c in
                                    Text(c).font(.caption.bold()).frame(width: 140, alignment: .leading)
                                }
                            }
                            Divider()
                            ForEach(Array(result.rows.enumerated()), id: \.offset) { _, row in
                                HStack {
                                    ForEach(result.columns, id: \.self) { c in
                                        Text(row[c]?.displayValue ?? "").font(.caption).frame(width: 140, alignment: .leading).lineLimit(2)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Документы")
        .task { await loadPresets() }
        .fileExporter(isPresented: $showExporter, document: CSVDocument(data: exportData ?? Data()), contentType: .commaSeparatedText, defaultFilename: "report.csv") { _ in }
    }

    func loadPresets() async {
        guard let token = session.token else { return }
        do { let r: PresetsResponse = try await APIClient.shared.request("/api/docs/presets", token: token); presets = r.items }
        catch { self.error = error.localizedDescription }
    }
    func run() async {
        guard let token = session.token else { return }
        loading = true; error = nil
        do { result = try await APIClient.shared.request("/api/docs/run", method: "POST", token: token, body: JSONEncoder().encode(["sql": sql])) }
        catch { self.error = error.localizedDescription }
        loading = false
    }
    func export() async {
        guard let token = session.token else { return }
        loading = true; error = nil
        do { exportData = try await APIClient.shared.exportCSV(sql: sql, token: token); showExporter = true }
        catch { self.error = error.localizedDescription }
        loading = false
    }
}

struct CSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}

struct AuditView: View {
    @EnvironmentObject var session: SessionStore
    @State private var items: [AuditEntry] = []
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        List {
            if let error {
                Section { Text(error).foregroundStyle(.red) }
            }
            if loading {
                ProgressView()
            }
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(item.action).font(.headline)
                        Spacer()
                        Text(item.username ?? "—").font(.caption).foregroundStyle(.secondary)
                    }
                    if let details = item.details, !details.isEmpty {
                        Text(details).font(.caption)
                    }
                    Text(formatDate(item.createdAt))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Журнал аудита")
        .refreshable { await load() }
        .task { await load() }
    }

    private func formatDate(_ value: String) -> String {
        value.replacingOccurrences(of: "T", with: " ").prefix(19).description
    }

    private func load() async {
        guard let token = session.token else { return }
        loading = true
        error = nil
        do {
            let response: AuditResponse = try await APIClient.shared.request("/api/audit?limit=200", token: token)
            items = response.items
        } catch {
            self.error = error.localizedDescription
        }
        loading = false
    }
}

struct SettingsView: View {
    @EnvironmentObject var session: SessionStore
    @AppStorage("fontScale") private var fontScale: Double = 1.0
    @AppStorage("appTheme") private var appTheme: String = "system"
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var message: String?
    @State private var error: String?

    var body: some View {
        Form {
            Section("Пользователь") {
                Text(session.user?.fullName ?? "")
                Text("Роль: \(session.user?.role ?? "")").foregroundStyle(.secondary)
            }
            Section("Настройки") {
                HStack {
                    Text("Размер шрифта")
                    Slider(value: $fontScale, in: 0.85...1.4, step: 0.05)
                    Text(String(format: "%.2f", fontScale)).font(.caption)
                }
                Picker("Тема оформления", selection: $appTheme) {
                    Text("Системная").tag("system")
                    Text("Светлая").tag("light")
                    Text("Тёмная").tag("dark")
                }
                .pickerStyle(.segmented)
                Text("Размер шрифта и тема применяются сразу во всём приложении.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Сменить пароль") {
                SecureField("Старый пароль", text: $oldPassword)
                SecureField("Новый пароль", text: $newPassword)
                Button("Изменить пароль") { Task { await changePassword() } }
                    .disabled(oldPassword.isEmpty || newPassword.count < 6)
            }
            if let message { Section { Text(message).foregroundStyle(.green) } }
            if let error { Section { Text(error).foregroundStyle(.red) } }
            Section {
                Button("Выход из профиля", role: .destructive) { session.logout() }
            }
        }
        .navigationTitle("Разное")
    }

    func changePassword() async {
        guard let token = session.token else { return }
        error = nil; message = nil
        do {
            let body = try JSONEncoder().encode(["old_password": oldPassword, "new_password": newPassword])
            try await APIClient.shared.requestVoid("/api/change-password", method: "POST", token: token, body: body)
            message = "Пароль изменен"
            oldPassword = ""; newPassword = ""
        } catch { self.error = error.localizedDescription }
    }
}

struct HelpView: View {
    var body: some View {
        List {
            Section("О программе") {
                Text("Кадровое агентство — учебное iPhone-приложение для лабораторных работ №7–8.")
                Text("Стек: SwiftUI + FastAPI + PostgreSQL.")
                Text("Версия: 1.0")
            }
            Section("Руководство пользователя") {
                NavigationLink("Открыть руководство") { UserGuideView() }
            }
        }
        .navigationTitle("Справка")
    }
}

struct UserGuideView: View {
    let guide = """
    1. Аутентификация: введите логин и пароль, нажмите «Войти».
    2. Меню «Данные»: выберите справочник или таблицу. Доступные действия зависят от роли.
    3. Добавление: нажмите «+», заполните обязательные поля и сохраните.
    4. Изменение: свайп по записи влево, нажмите «Изм.».
    5. Удаление: свайп по записи влево, нажмите «Удалить» и подтвердите в системе.
    6. Поиск: используйте строку поиска сверху. Сортировка — меню «Сорт.».
    7. Документы: выберите готовый SQL-запрос или введите SELECT/WITH запрос, нажмите «Выполнить» или «Экспорт CSV».
    8. Аналитика: выберите фильтры, обновите данные или экспортируйте графики в PNG.
    9. Разное: измените размер шрифта и тему оформления либо смените пароль. «Выход из профиля» возвращает на экран входа.
    10. Роли: admin — полный доступ; manager — работа с данными (кроме пособий); viewer — только просмотр.
    11. База данных: PostgreSQL «hr-agency» с таблицами предметной области из предыдущих работ.
    """
    var body: some View {
        ScrollView { Text(guide).padding().frame(maxWidth: .infinity, alignment: .leading) }
            .navigationTitle("Руководство")
    }
}
