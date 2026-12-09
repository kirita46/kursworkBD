import SwiftUI
import UIKit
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
    @AppStorage("accentColor") private var accentColor: String = "blue"
    @AppStorage("apiBaseURL") private var apiBaseURL: String = APIConfig.defaultBaseURL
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
                VStack(alignment: .leading, spacing: 6) {
                    Text("Цвет акцента")
                    HStack(spacing: 16) {
                        ForEach(AppAccent.options, id: \.key) { option in
                            Button {
                                accentColor = option.key
                            } label: {
                                VStack(spacing: 4) {
                                    Circle()
                                        .fill(AppAccent.color(option.key))
                                        .frame(width: 28, height: 28)
                                        .overlay(
                                            Circle().stroke(
                                                Color.primary,
                                                lineWidth: accentColor == option.key ? 2 : 0
                                            )
                                        )
                                    Text(option.title).font(.caption2)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(option.title)
                        }
                    }
                }
                Text("Размер шрифта, тема и цвет акцента применяются сразу во всём приложении.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Подключение к серверу") {
                TextField("http://192.168.1.10:8000", text: $apiBaseURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Сбросить на адрес по умолчанию") {
                    apiBaseURL = APIConfig.defaultBaseURL
                }
                Text("Для iPhone укажите IP Mac в локальной сети. Backend должен быть запущен с --host 0.0.0.0.")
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

struct GuideStep: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let text: String
    let image: String?
}

struct GuideImageView: View {
    let name: String

    var body: some View {
        if let url = Bundle.main.url(
            forResource: name,
            withExtension: "png",
            subdirectory: "GuideScreenshots"
        ), let image = UIImage(contentsOfFile: url.path) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                )
                .padding(.top, 4)
                .accessibilityLabel("Скриншот: \(name)")
        }
    }
}

struct UserGuideView: View {
    @AppStorage("accentColor") private var accentColor: String = "blue"

    private let steps: [GuideStep] = [
        GuideStep(
            number: 1,
            title: "Вход в систему",
            text: "Запустите приложение и введите логин и пароль тестовой учетной записи, например admin / password123. Нажмите «Войти».",
            image: "01_login"
        ),
        GuideStep(
            number: 2,
            title: "Выбор раздела данных",
            text: "Вкладка «Данные» содержит справочники, основные таблицы и таблицы связей. Выберите нужный раздел в меню.",
            image: "02_main_menu"
        ),
        GuideStep(
            number: 3,
            title: "Просмотр, поиск и сортировка",
            text: "Откройте таблицу, введите строку в поле поиска или выберите столбец в меню «Сорт.». Внешние ключи показываются читаемыми названиями.",
            image: "07_candidates"
        ),
        GuideStep(
            number: 4,
            title: "Добавление записи",
            text: "Нажмите «+». Обязательные поля отмечены звездочкой. Часть значений подставляется автоматически: текущая дата, статус «основной», пол, минимальная зарплата 0, «Без опыта» и другие. Проверьте данные и нажмите «Сохранить».",
            image: "09_candidate_add"
        ),
        GuideStep(
            number: 5,
            title: "Изменение и удаление",
            text: "Смахните запись влево и выберите «Изм.» или «Удалить». Удаление нужно подтвердить в диалоге.",
            image: nil
        ),
        GuideStep(
            number: 6,
            title: "Документы",
            text: "Выберите готовый запрос или введите SELECT/WITH вручную, нажмите «Выполнить». Результат можно выгрузить в CSV.",
            image: "04_documents"
        ),
        GuideStep(
            number: 7,
            title: "Аналитика",
            text: "Задайте период регистрации, город, тип вакансии и статус кандидата. Дашборд покажет сводку, динамику регистраций и четыре диаграммы. Доступны обновление, автообновление каждые 30 секунд и экспорт в PNG или PDF.",
            image: "03_analytics"
        ),
        GuideStep(
            number: 8,
            title: "Настройки",
            text: "В разделе «Разное» измените размер шрифта, тему оформления и цвет акцента, укажите адрес сервера, смените пароль или выйдите из профиля.",
            image: "06_settings"
        ),
        GuideStep(
            number: 9,
            title: "Справка и аудит",
            text: "Раздел «Справка» содержит сведения о программе и это руководство. Администратор дополнительно видит журнал аудита в разделе «Данные → Администрирование».",
            image: "05_help"
        ),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Пошаговые инструкции по работе с приложением «Кадровое агентство».")
                    .foregroundStyle(.secondary)

                ForEach(steps) { step in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text("Шаг \(step.number)")
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppAccent.color(accentColor).opacity(0.15))
                                .foregroundStyle(AppAccent.color(accentColor))
                                .clipShape(Capsule())
                            Text(step.title).font(.headline)
                        }
                        Text(step.text)
                        if let image = step.image {
                            GuideImageView(name: image)
                        }
                    }
                    Divider()
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Роли пользователей").font(.headline)
                    Text("admin — полный доступ, включая журнал аудита; manager — работа с данными и документами (кроме назначения пособий); viewer — только просмотр.")
                    Text("Журнал аудита доступен администратору в разделе «Данные → Администрирование».")
                    Text("Справка → «О программе» содержит сведения о версии и стеке приложения.")
                }
                .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Руководство")
    }
}
