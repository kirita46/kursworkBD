import SwiftUI
import UniformTypeIdentifiers

struct RootView: View {
    @EnvironmentObject var session: SessionStore
    var body: some View {
        Group {
            if session.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .task {
            if DemoMode.enabled && !session.isLoggedIn {
                await session.login(username: "admin", password: "password123")
            }
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var session: SessionStore
    @State private var username = ""
    @State private var password = ""
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Вход в систему") {
                    TextField("Логин", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Пароль", text: $password)
                }
                Section {
                    Button {
                        Task {
                            loading = true; error = nil
                            await session.login(username: username, password: password)
                            error = session.error
                            loading = false
                        }
                    } label: {
                        if loading { ProgressView() } else { Text("Войти").frame(maxWidth: .infinity) }
                    }
                    .disabled(username.isEmpty || password.isEmpty || loading)
                }
                if let error {
                    Section { Text(error).foregroundStyle(.red) }
                }
                Section("Тестовые пользователи") {
                    Text("admin / password123 — администратор")
                    Text("manager / password123 — менеджер")
                    Text("viewer / password123 — наблюдатель")
                }
            }
            .navigationTitle("Кадровое агентство")
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var session: SessionStore
    @State private var selection: String = DemoMode.initialTab
    @State private var entityPath: [String] = DemoMode.initialEntity.map { [$0] } ?? []
    @State private var showAudit = DemoMode.showAudit

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack(path: $entityPath) {
                EntityListMenuView()
                    .navigationDestination(for: String.self) { key in
                        let meta = session.meta?.entities.first { $0.entity == key }
                        EntityScreen(
                            entity: key,
                            title: meta?.title ?? key,
                            canWrite: meta?.canWrite ?? false
                        )
                    }
                    .navigationDestination(isPresented: $showAudit) { AuditView() }
            }
            .tabItem { Label("Данные", systemImage: "tablecells") }
            .tag("data")
            NavigationStack { AnalyticsView() }
                .tabItem { Label("Аналитика", systemImage: "chart.bar") }
                .tag("analytics")
            if session.meta?.canDocs == true {
                NavigationStack { DocumentsView() }
                    .tabItem { Label("Документы", systemImage: "doc.text") }
                    .tag("docs")
            }
            NavigationStack {
                if DemoMode.openGuide { UserGuideView() } else { HelpView() }
            }
                .tabItem { Label("Справка", systemImage: "questionmark.circle") }
                .tag("help")
            NavigationStack { SettingsView() }
                .tabItem { Label("Разное", systemImage: "gearshape") }
                .tag("settings")
        }
    }
}

struct EntityListMenuView: View {
    @EnvironmentObject var session: SessionStore

    private var grouped: [(String, [EntityMeta])] {
        let all = session.meta?.entities ?? []
        return ["Справочники", "Основные таблицы", "Таблицы связей"].compactMap { group in
            let items = all.filter { ($0.group ?? "Основные таблицы") == group }
            return items.isEmpty ? nil : (group, items)
        }
    }

    var body: some View {
        List {
            if session.user?.role == "admin" {
                Section("Администрирование") {
                    NavigationLink("Журнал аудита") { AuditView() }
                }
            }
            ForEach(grouped, id: \.0) { group, items in
                Section(group) {
                    ForEach(items) { e in
                        NavigationLink(value: e.entity) {
                            Text(e.title)
                        }
                    }
                }
            }
        }
        .navigationTitle("Данные")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text(session.user?.role ?? "")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

@MainActor
final class EntityVM: ObservableObject {
    @Published var response: EntityListResponse?
    @Published var loading = false
    @Published var error: String?
    @Published var search = ""
    @Published var sortColumn = ""
    @Published var sortAsc = true
    @Published var lookupItems: [String: [LookupItem]] = [:]

    func load(entity: String, token: String) async {
        loading = true; error = nil
        do {
            let q = [URLQueryItem(name: "q", value: search), URLQueryItem(name: "sort", value: sortColumn), URLQueryItem(name: "order", value: sortAsc ? "asc" : "desc")]
            let r: EntityListResponse = try await APIClient.shared.request("/api/entities/\(entity)", token: token, query: q)
            response = r
            for field in r.lookups.keys {
                if lookupItems[field] == nil {
                    let encoded = field.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? field
                    let lr: LookupResponse = try await APIClient.shared.request("/api/lookups/\(encoded)", token: token)
                    lookupItems[field] = lr.items
                }
            }
        } catch { self.error = error.localizedDescription }
        loading = false
    }

    func delete(entity: String, id: JSONValue, token: String) async {
        guard let idInt = Int(id.stringValue) else { return }
        do {
            try await APIClient.shared.requestVoid("/api/entities/\(entity)/\(idInt)", method: "DELETE", token: token)
            await load(entity: entity, token: token)
        } catch { self.error = error.localizedDescription }
    }
}

struct EntityScreen: View {
    let entity: String
    let title: String
    let canWrite: Bool
    @EnvironmentObject var session: SessionStore
    @StateObject private var vm = EntityVM()
    @State private var showEditor = false
    @State private var editRow: [String: JSONValue]? = nil
    @State private var showDeleteConfirm = false
    @State private var pendingDeleteID: JSONValue? = nil
    @State private var didAutoOpen = false

    private var effectiveCanWrite: Bool {
        session.meta?.entities.first(where: { $0.entity == entity })?.canWrite ?? canWrite
    }

    var body: some View {
        List {
            if let err = vm.error { Text(err).foregroundStyle(.red) }
            if vm.loading { ProgressView() }
            if let r = vm.response {
                Section("Записи: \(r.rows.count)") {
                    ForEach(Array(r.rows.enumerated()), id: \.offset) { _, row in
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(r.columns.prefix(4), id: \.self) { col in
                                let label = r.labels[col] ?? col
                                let value = display(row: row, col: col, lookups: r.lookups)
                                HStack {
                                    Text(label).font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Text(value).font(.caption)
                                }
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if effectiveCanWrite {
                                Button("Изм.") { editRow = row; showEditor = true }.tint(.blue)
                                Button("Удалить", role: .destructive) {
                                    pendingDeleteID = row[r.columns.first ?? "id"] ?? .null
                                    showDeleteConfirm = true
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
        .searchable(text: $vm.search, prompt: "Поиск")
        .onSubmit(of: .search) { Task { if let t = session.token { await vm.load(entity: entity, token: t) } } }
        .toolbar {
            if effectiveCanWrite {
                Button { editRow = nil; showEditor = true } label: { Image(systemName: "plus") }
            }
            Menu("Сорт.") {
                if let r = vm.response {
                    ForEach(r.columns, id: \.self) { col in
                        Button(r.labels[col] ?? col) {
                            vm.sortColumn = col; vm.sortAsc.toggle()
                            Task { if let t = session.token { await vm.load(entity: entity, token: t) } }
                        }
                    }
                }
            }
        }
        .task {
            if let t = session.token {
                await vm.load(entity: entity, token: t)
                if DemoMode.openEditor && !didAutoOpen && effectiveCanWrite {
                    didAutoOpen = true
                    editRow = nil
                    // Даём навигационному переходу завершиться, иначе sheet
                    // может быть проигнорирован при автоматическом открытии.
                    try? await Task.sleep(nanoseconds: 900_000_000)
                    showEditor = true
                }
            }
        }
        .confirmationDialog("Удалить запись?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Удалить", role: .destructive) {
                Task {
                    if let token = session.token, let id = pendingDeleteID {
                        await vm.delete(entity: entity, id: id, token: token)
                    }
                }
            }
            Button("Отмена", role: .cancel) { }
        }
        .sheet(isPresented: $showEditor, onDismiss: { Task { if let t = session.token { await vm.load(entity: entity, token: t) } } }) {
            if let r = vm.response {
                EntityEditorView(entity: entity, response: r, row: editRow, lookups: vm.lookupItems)
            }
        }
    }

    func display(row: [String: JSONValue], col: String, lookups: [String:String]) -> String {
        let val = row[col] ?? .null
        if lookups[col] != nil, let items = vm.lookupItems[col] {
            if let item = items.first(where: { $0.id.stringValue == val.stringValue }) { return item.label }
        }
        return val.displayValue
    }
}

struct EntityEditorView: View {
    let entity: String
    let response: EntityListResponse
    let row: [String: JSONValue]?
    let lookups: [String: [LookupItem]]
    @EnvironmentObject var session: SessionStore
    @Environment(\.dismiss) var dismiss
    @State private var values: [String: String] = [:]
    @State private var bools: [String: Bool] = [:]
    @State private var error: String?
    @State private var saving = false

    var body: some View {
        NavigationStack {
            Form {
                ForEach(response.editable, id: \.self) { col in
                    let label = response.labels[col] ?? col
                    let required = response.required.contains(col)
                    if let items = lookups[col] {
                        Picker(required ? "\(label) *" : label, selection: binding(col)) {
                            Text("Не выбрано").tag("")
                            ForEach(items) { item in Text(item.label).tag(item.idString) }
                        }
                    } else if response.defaults[col] == .bool(true) || response.defaults[col] == .bool(false) || bools[col] != nil {
                        Toggle(label, isOn: Binding(get: { bools[col] ?? false }, set: { bools[col] = $0 }))
                    } else {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(required ? "\(label) *" : label)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("", text: binding(col))
                                .textInputAutocapitalization(.never)
                        }
                    }
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle(row == nil ? "Добавление" : "Изменение")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { Task { await save() } }.disabled(saving)
                }
            }
            .onAppear { loadInitial() }
        }
    }

    func binding(_ col: String) -> Binding<String> {
        Binding(get: { values[col] ?? "" }, set: { values[col] = $0 })
    }

    func loadInitial() {
        for col in response.editable {
            if let row, let v = row[col] {
                if case .bool(let b) = v { bools[col] = b } else { values[col] = v.stringValue }
            } else if let def = response.defaults[col] {
                if case .bool(let b) = def { bools[col] = b } else { values[col] = def.stringValue }
            } else {
                values[col] = ""
            }
        }
    }

    func save() async {
        saving = true; error = nil
        var payload: [String: Any] = [:]
        for col in response.editable {
            if let b = bools[col], response.defaults[col]?.stringValue == "true" || response.defaults[col]?.stringValue == "false" || row?[col]?.stringValue == "true" || row?[col]?.stringValue == "false" {
                payload[col] = b
            } else {
                let v = values[col] ?? ""
                payload[col] = v.isEmpty ? NSNull() : v
            }
        }
        // Better bool handling for known bool column
        if response.editable.contains("is_active") { payload["is_active"] = bools["is_active"] ?? false }
        if response.editable.contains("fee_paid") { payload["fee_paid"] = bools["fee_paid"] ?? false }
        do {
            let data = try JSONSerialization.data(withJSONObject: payload)
            guard let token = session.token else { return }
            if let row, let idVal = row[response.columns.first ?? "id"], let idInt = Int(idVal.stringValue) {
                try await APIClient.shared.requestVoid("/api/entities/\(entity)/\(idInt)", method: "PUT", token: token, body: data)
            } else {
                let _: [String: JSONValue] = try await APIClient.shared.request("/api/entities/\(entity)", method: "POST", token: token, body: data)
            }
            dismiss()
        } catch { self.error = error.localizedDescription }
        saving = false
    }
}
