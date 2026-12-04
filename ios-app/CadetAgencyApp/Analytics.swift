import SwiftUI
import Charts
import UniformTypeIdentifiers

struct AnalyticsView: View {
    @EnvironmentObject var session: SessionStore
    @State private var data: AnalyticsResponse?
    @State private var cities: [LookupItem] = []
    @State private var types: [LookupItem] = []
    @State private var cityID = ""
    @State private var typeID = ""
    @State private var status = ""
    @State private var loading = false
    @State private var error: String?
    @State private var exportData: Data?
    @State private var showExporter = false

    private let statuses = ["", "основной", "устроенный", "удаленный"]

    var body: some View {
        List {
            Section("Фильтры") {
                Picker("Город", selection: $cityID) {
                    Text("Все города").tag("")
                    ForEach(cities) { item in Text(item.label).tag(item.idString) }
                }
                Picker("Тип вакансии", selection: $typeID) {
                    Text("Все типы").tag("")
                    ForEach(types) { item in Text(item.label).tag(item.idString) }
                }
                Picker("Статус кандидата", selection: $status) {
                    Text("Все статусы").tag("")
                    Text("Основной").tag("основной")
                    Text("Устроенный").tag("устроенный")
                    Text("Удалённый").tag("удаленный")
                }
            }
            .onChange(of: cityID) { _, _ in Task { await load() } }
            .onChange(of: typeID) { _, _ in Task { await load() } }
            .onChange(of: status) { _, _ in Task { await load() } }

            if let error { Section { Text(error).foregroundStyle(.red) } }
            if loading { ProgressView() }

            if let data {
                Section("Сводка") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        TotalCard(title: "Кандидаты", value: data.totals.candidates, color: .blue)
                        TotalCard(title: "Работодатели", value: data.totals.employers, color: .green)
                        TotalCard(title: "Вакансии", value: data.totals.vacancies, color: .orange)
                        TotalCard(title: "Договоры", value: data.totals.contracts, color: .purple)
                    }
                }

                Section("Вакансии по типам") {
                    Chart(data.vacanciesByType) { item in
                        BarMark(
                            x: .value("Тип", item.label),
                            y: .value("Количество", item.value)
                        )
                        .foregroundStyle(.blue)
                    }
                    .frame(height: 240)
                }

                Section("Средняя зарплата по типам вакансий") {
                    Chart(data.salaryByType) { item in
                        BarMark(
                            x: .value("Тип", item.label),
                            y: .value("Средняя зарплата", item.value)
                        )
                        .foregroundStyle(.green)
                    }
                    .frame(height: 240)
                }

                Section("Кандидаты по статусам") {
                    Chart(data.candidatesByStatus) { item in
                        SectorMark(
                            angle: .value("Количество", item.value),
                            innerRadius: .ratio(0.45)
                        )
                        .foregroundStyle(by: .value("Статус", item.label))
                    }
                    .frame(height: 240)
                }

                Section("Работодатели по городам") {
                    Chart(data.employersByCity) { item in
                        BarMark(
                            x: .value("Город", item.label),
                            y: .value("Количество", item.value)
                        )
                        .foregroundStyle(.purple)
                    }
                    .frame(height: 240)
                }
            }
        }
        .navigationTitle("Аналитика")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await load() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    exportPNG()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(data == nil)
            }
        }
        .task {
            await loadFilters()
            await load()
        }
        .fileExporter(
            isPresented: $showExporter,
            document: PNGDocument(data: exportData ?? Data()),
            contentType: .png,
            defaultFilename: "analytics.png"
        ) { _ in }
    }

    @MainActor
    private func exportPNG() {
        guard let data else { return }
        let renderer = ImageRenderer(content: AnalyticsExportView(data: data))
        renderer.scale = 2
        if let image = renderer.uiImage, let png = image.pngData() {
            exportData = png
            showExporter = true
        }
    }

    private func loadFilters() async {
        guard let token = session.token else { return }
        do {
            let cityPath = "id_Город".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "id_Город"
            let typePath = "id_Тип_вакансии".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "id_Тип_вакансии"
            async let c: LookupResponse = APIClient.shared.request("/api/lookups/\(cityPath)", token: token)
            async let t: LookupResponse = APIClient.shared.request("/api/lookups/\(typePath)", token: token)
            let cityResponse = try await c
            let typeResponse = try await t
            cities = cityResponse.items
            types = typeResponse.items
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func load() async {
        guard let token = session.token else { return }
        loading = true
        error = nil
        do {
            var query: [URLQueryItem] = []
            if !cityID.isEmpty { query.append(URLQueryItem(name: "city_id", value: cityID)) }
            if !typeID.isEmpty { query.append(URLQueryItem(name: "vacancy_type_id", value: typeID)) }
            if !status.isEmpty { query.append(URLQueryItem(name: "status", value: status)) }
            data = try await APIClient.shared.request("/api/analytics", token: token, query: query)
        } catch {
            self.error = error.localizedDescription
        }
        loading = false
    }
}

struct TotalCard: View {
    let title: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text("\(value)").font(.title.bold()).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct AnalyticsExportView: View {
    let data: AnalyticsResponse

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Аналитика кадрового агентства")
                .font(.title.bold())

            Text("Итого: кандидаты — \(data.totals.candidates), работодатели — \(data.totals.employers), вакансии — \(data.totals.vacancies), договоры — \(data.totals.contracts)")
                .font(.headline)

            chartTitle("Вакансии по типам")
            Chart(data.vacanciesByType) { item in
                BarMark(x: .value("Тип", item.label), y: .value("Количество", item.value))
                    .foregroundStyle(.blue)
            }
            .frame(height: 260)

            chartTitle("Средняя зарплата по типам")
            Chart(data.salaryByType) { item in
                BarMark(x: .value("Тип", item.label), y: .value("Зарплата", item.value))
                    .foregroundStyle(.green)
            }
            .frame(height: 260)

            chartTitle("Кандидаты по статусам")
            Chart(data.candidatesByStatus) { item in
                SectorMark(angle: .value("Количество", item.value), innerRadius: .ratio(0.45))
                    .foregroundStyle(by: .value("Статус", item.label))
            }
            .frame(height: 260)

            chartTitle("Работодатели по городам")
            Chart(data.employersByCity) { item in
                BarMark(x: .value("Город", item.label), y: .value("Количество", item.value))
                    .foregroundStyle(.purple)
            }
            .frame(height: 260)
        }
        .padding(32)
        .frame(width: 900)
    }

    private func chartTitle(_ text: String) -> some View {
        Text(text).font(.title3.bold())
    }
}

struct PNGDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.png] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
