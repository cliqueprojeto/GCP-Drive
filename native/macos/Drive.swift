import SwiftUI
import UniformTypeIdentifiers

struct Account: Decodable, Identifiable {
    let id: String
    let Email, Path, Problem, FileProblem: String
    let Mounted, Paused: Bool
    let Pending, Items: Int
    enum CodingKeys: String, CodingKey {
        case id = "ID", Email, Path, Problem, FileProblem, Mounted, Paused, Pending, Items
    }
}

enum Engine {
    static func process(_ args: [String]) -> Process {
        let p = Process()
        p.executableURL = Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("gcp-drive")
        p.arguments = args
        return p
    }

    static func run(_ args: [String]) throws -> Data {
        let p = process(args)
        let output = Pipe()
        p.standardOutput = output
        p.standardError = output
        try p.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        guard p.terminationStatus == 0 else {
            throw NSError(domain: "GCP-Drive", code: Int(p.terminationStatus),
                          userInfo: [NSLocalizedDescriptionKey: String(decoding: data, as: UTF8.self)])
        }
        return data
    }

    static func connect() throws -> [Account] {
        if (try? run(["status"])) == nil {
            let service = process(["daemon"])
            try service.run()
            for _ in 0..<50 {
                if (try? run(["status"])) != nil { break }
                Thread.sleep(forTimeInterval: 0.1)
            }
        }
        return try JSONDecoder().decode([Account].self, from: run(["status"]))
    }
}

@MainActor
final class Model: ObservableObject {
    @Published var accounts: [Account] = []
    @Published var busy = false
    @Published var message = ""
    @Published var available = ""
    func checkRelease() async {
        let data = await Task.detached { try? Engine.run(["check-update"]) }.value
        if let data { available = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    func installRelease() {
        guard !busy, !available.isEmpty else { return }
        busy = true
        let tag = available
        Task {
            defer { busy = false }
            do {
                _ = try await Task.detached { try Engine.run(["install-update", tag]) }.value
                NSApp.terminate(nil)
            } catch { message = error.localizedDescription }
        }
    }
    @Published var registered = false
    func perform(_ command: [String] = []) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                let result = try await Task.detached {
                    if !command.isEmpty { _ = try Engine.run(command) }
                    let rows = try Engine.connect()
                    let state = try Engine.run(["registration"])
                    return (rows, String(decoding: state, as: UTF8.self).hasPrefix("presente"))
                }.value
                accounts = result.0
                registered = result.1
                message = ""
            } catch { message = error.localizedDescription }
        }
    }
}

struct Dashboard: View {
    @StateObject private var model = Model()
    @State private var disconnect: Account?
    private let refresh = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "externaldrive.badge.icloud").font(.largeTitle).foregroundStyle(.purple)
                Text("GCP-Drive").font(.largeTitle.bold())
                Spacer()
                if model.busy { ProgressView().controlSize(.small) }
                Button("Atualizar lista") { model.perform() }
            }
            if !model.available.isEmpty {
                HStack {
                    Text("GCP-Drive \(model.available) disponível. Salve os arquivos abertos.")
                    Button("Baixar e reiniciar") { model.installRelease() }.buttonStyle(.borderedProminent)
                }
            }
            if !FileManager.default.fileExists(atPath: "/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse") {
                Link("Instale o macFUSE para abrir as pastas no Finder", destination: URL(string: "https://macfuse.github.io/")!)
            }
            if !model.registered {
                Text("Para começar, importe o cadastro OAuth do Google para aplicativos de computador.")
                Link("Como criar o cadastro", destination: URL(string: "https://github.com/cliqueprojeto/GCP-Drive/blob/main/docs/CADASTRO-GOOGLE.md")!)
            }
            HStack {
                Button("Importar JSON…") {
                    let panel = NSOpenPanel()
                    panel.allowedContentTypes = [.json]
                    if panel.runModal() == .OK, let file = panel.url {
                        model.perform(["registration", file.path])
                    }
                }
                Button("Conectar conta") { model.perform(["login"]) }
                    .buttonStyle(.borderedProminent).disabled(!model.registered)
            }
            if !model.message.isEmpty { Text(model.message).foregroundStyle(.red).textSelection(.enabled) }
            List(model.accounts) { account in
                VStack(alignment: .leading, spacing: 8) {
                    Text(account.Email).font(.headline)
                    Text("\(account.Items) itens · \(account.Pending) envios pendentes")
                    if !account.Problem.isEmpty { Text(account.Problem).foregroundStyle(.red) }
                    if !account.FileProblem.isEmpty { Text(account.FileProblem).foregroundStyle(.red) }
                    HStack {
                        Button("Abrir no Finder") {
                            NSWorkspace.shared.open(URL(fileURLWithPath: account.Path))
                        }.disabled(!account.Mounted)
                        Button(account.Paused ? "Retomar" : "Pausar") {
                            model.perform(["pause", account.id, account.Paused ? "off" : "on"])
                        }
                        Button("Desconectar…") { disconnect = account }.disabled(account.Pending > 0)
                    }.buttonStyle(.bordered)
                }.padding(.vertical, 8)
            }.overlay {
                if model.accounts.isEmpty { Text("Nenhuma conta conectada").foregroundStyle(.secondary) }
            }
            Text("Bruno Albertini | Gestão Cultural Pro").font(.caption).foregroundStyle(.secondary)
        }
        .disabled(model.busy).padding(24).frame(minWidth: 600, minHeight: 440)
        .onAppear { model.perform() }
        .task {
            while !Task.isCancelled {
                await model.checkRelease()
                do { try await Task.sleep(nanoseconds: 86_400_000_000_000) } catch { break }
            }
        }
        .onReceive(refresh) { _ in if model.message.isEmpty { model.perform() } }
        .alert(item: $disconnect) { account in
            Alert(title: Text("Desconectar \(account.Email)?"), message: Text("O cache local será removido. Seus arquivos continuam no Google Drive."),
                  primaryButton: .destructive(Text("Desconectar")) { model.perform(["disconnect", account.id]) },
                  secondaryButton: .cancel(Text("Cancelar")))
        }
    }
}

@main
struct Drive: App {
    init() {
        if CommandLine.arguments.contains("--smoke-test"), ProcessInfo.processInfo.environment["GCP_DRIVE_STATE"] != nil {
            do {
                guard try Engine.connect().isEmpty else { exit(2) }
                _ = try Engine.run(["settings"])
                _ = try Engine.run(["quit"])
                exit(0)
            } catch { print(error); exit(1) }
        }
    }
    var body: some Scene {
        Window("GCP-Drive", id: "drive") { Dashboard() }
    }
}
