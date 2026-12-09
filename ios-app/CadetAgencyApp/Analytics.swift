import SwiftUI
import Charts
import UIKit
import Combine
import UniformTypeIdentifiers

struct AnalyticsView: View {
    @EnvironmentObject var session: SessionStore
    @State private var data: AnalyticsResponse?
    @State private var cities: [LookupItem] = []
    @State private var types: [LookupItem] = []
    @State private var cityID = ""
    @State private var typeID = ""
    @State private var status = ""
    @State private var period = "all"
    @State private var autoRefresh = false
    @State private var lastUpdated: Date?
    @State private var loading = false
    @State private var error: String?
    @State private var pngData: Data?
    @State private var pdfData: Data?
    @State private var showPNGExporter = false
    @State private var showPDFExporter = false

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollViewReader { proxy in
        List {
            Section {
                Picker("Период регистрации", selection: $period) {
                    Text("Весь период").tag("all")
                    Text("Текущий год").tag("year")
                    Text("Последние 12 месяцев").tag("12m")
                }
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
            } header: {
                Text("Фильтры")
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Период применяется к кандидатам и договорам. Остальные показатели считаются по всей базе.")
                    if let lastUpdated {
                        Text("Последнее обновление: \(timeString(lastUpdated))")
                    }
                }
                .font(.caption)
            }
            .onChange(of: cityID) { _, _ in Task { await load() } }
            .onChange(of: typeID) { _, _ in Task { await load() } }
            .onChange(of: status) { _, _ in Task { await load() } }
            .onChange(of: period) { _, _ in Task { await load() } }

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

                Section("Динамика регистрации кандидатов") {
                    Chart(data.candidatesByMonth) { item in
                        LineMark(
                            x: .value("Месяц", item.label),
                            y: .value("Кандидаты", item.value)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(.teal)
                        PointMark(
                            x: .value("Месяц", item.label),
                            y: .value("Кандидаты", item.value)
                        )
                        .foregroundStyle(.teal)
                    }
                    .chartYAxisLabel("Кандидаты")
                    .frame(height: 240)
                }
                .id("dynamics")

                Section("Вакансии по типам") {
                    Chart(data.vacanciesByType) { item in
                        BarMark(
                            x: .value("Тип", item.label),
                            y: .value("Количество", item.value)
                        )
                        .foregroundStyle(.blue)
                    }
                    .chartYAxisLabel("Количество")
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
                    .chartYAxisLabel("Рубли")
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
                    .chartYAxisLabel("Количество")
                    .frame(height: 240)
                }
            }
        }
        .navigationTitle("Аналитика")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 14) {
                    Menu {
                        Toggle("Автообновление каждые 30 с", isOn: $autoRefresh)
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    Button {
                        Task { await load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Button("Экспорт PNG") { exportPNG() }
                    Button("Экспорт PDF") { exportPDF() }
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
        .onReceive(timer) { _ in
            if autoRefresh { Task { await load() } }
        }
        .fileExporter(
            isPresented: $showPNGExporter,
            document: PNGDocument(data: pngData ?? Data()),
            contentType: .png,
            defaultFilename: "analytics"
        ) { _ in }
        .fileExporter(
            isPresented: $showPDFExporter,
            document: PDFDocument(data: pdfData ?? Data()),
            contentType: .pdf,
            defaultFilename: "analytics"
        ) { _ in }
        .onAppear {
            if DemoMode.analyticsCharts {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        proxy.scrollTo("dynamics", anchor: .top)
                    }
                }
            }
        }
        }
    }

    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }

    @MainActor
    private func exportPNG() {
        guard let data else { return }
        let renderer = ImageRenderer(content: AnalyticsExportView(data: data))
        renderer.scale = 2
        if let image = renderer.uiImage, let png = image.pngData() {
            pngData = png
            showPNGExporter = true
        }
    }

    @MainActor
    private func exportPDF() {
        guard let data else { return }
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let pdf = pdfRenderer.pdfData { context in
            for page in 0..<AnalyticsPDFPage.pageCount {
                context.beginPage()
                let renderer = ImageRenderer(content: AnalyticsPDFPage(data: data, page: page))
                renderer.scale = 2
                guard let image = renderer.uiImage else { continue }
                let maxRect = pageRect.insetBy(dx: 24, dy: 24)
                let scale = min(
                    maxRect.width / image.size.width,
                    maxRect.height / image.size.height
                )
                let size = CGSize(
                    width: image.size.width * scale,
                    height: image.size.height * scale
                )
                let origin = CGPoint(
                    x: (pageRect.width - size.width) / 2,
                    y: (pageRect.height - size.height) / 2
                )
                image.draw(in: CGRect(origin: origin, size: size))
            }
        }
        pdfData = pdf
        showPDFExporter = true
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
            if period != "all" { query.append(URLQueryItem(name: "period", value: period)) }
            data = try await APIClient.shared.request("/api/analytics", token: token, query: query)
            lastUpdated = Date()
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

/// Одна страница PDF-отчёта: сводка или отдельная диаграмма.
struct AnalyticsPDFPage: View {
    static let pageCount = 6

    let data: AnalyticsResponse
    let page: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(title)
                .font(.title.bold())
                .foregroundStyle(.black)
            if page == 0 {
                summary
            } else {
                chart
                    .frame(height: 520)
            }
            Spacer(minLength: 0)
        }
        .padding(28)
        .frame(width: 720, height: 1000, alignment: .topLeading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private var title: String {
        switch page {
        case 0: return "Аналитика кадрового агентства"
        case 1: return "Динамика регистрации кандидатов"
        case 2: return "Вакансии по типам"
        case 3: return "Средняя зарплата по типам вакансий"
        case 4: return "Кандидаты по статусам"
        default: return "Работодатели по городам"
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Сводные показатели").font(.headline).foregroundStyle(.black)
            Text("Кандидаты: \(data.totals.candidates)")
            Text("Работодатели: \(data.totals.employers)")
            Text("Вакансии: \(data.totals.vacancies)")
            Text("Договоры: \(data.totals.contracts)")
            Text("Отчёт сформирован автоматически в приложении «Кадровое агентство».")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 12)
        }
        .font(.body)
        .foregroundStyle(.black)
    }

    @ViewBuilder
    private var chart: some View {
        switch page {
        case 1:
            Chart(data.candidatesByMonth) { item in
                LineMark(x: .value("Месяц", item.label), y: .value("Кандидаты", item.value))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(.teal)
                PointMark(x: .value("Месяц", item.label), y: .value("Кандидаты", item.value))
                    .foregroundStyle(.teal)
            }
        case 2:
            Chart(data.vacanciesByType) { item in
                BarMark(x: .value("Тип", item.label), y: .value("Количество", item.value))
                    .foregroundStyle(.blue)
            }
        case 3:
            Chart(data.salaryByType) { item in
                BarMark(x: .value("Тип", item.label), y: .value("Зарплата", item.value))
                    .foregroundStyle(.green)
            }
        case 4:
            Chart(data.candidatesByStatus) { item in
                SectorMark(angle: .value("Количество", item.value), innerRadius: .ratio(0.45))
                    .foregroundStyle(by: .value("Статус", item.label))
            }
        default:
            Chart(data.employersByCity) { item in
                BarMark(x: .value("Город", item.label), y: .value("Количество", item.value))
                    .foregroundStyle(.purple)
            }
        }
    }
}

/// Изображение дашборда для экспорта в PNG.
struct AnalyticsExportView: View {
    let data: AnalyticsResponse

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Аналитика кадрового агентства")
                .font(.title.bold())

            Text("Итого: кандидаты — \(data.totals.candidates), работодатели — \(data.totals.employers), вакансии — \(data.totals.vacancies), договоры — \(data.totals.contracts)")
                .font(.headline)

            chartTitle("Динамика регистрации кандидатов")
            Chart(data.candidatesByMonth) { item in
                LineMark(x: .value("Месяц", item.label), y: .value("Кандидаты", item.value))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(.teal)
                PointMark(x: .value("Месяц", item.label), y: .value("Кандидаты", item.value))
                    .foregroundStyle(.teal)
            }
            .frame(height: 260)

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

struct PDFDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.pdf] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
