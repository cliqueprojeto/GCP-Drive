import SwiftUI
import ServiceManagement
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
        p.executableURL = Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("gcp-drive-core")
        p.arguments = args
        return p
    }

    static func run(_ args: [String]) throws -> Data {
        let p = process(args)
        let output = Pipe()
        p.standardOutput = output.fileHandleForWriting
        p.standardError = output.fileHandleForWriting
        try p.run()
        output.fileHandleForWriting.closeFile()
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
            service.standardInput = FileHandle.nullDevice
            service.standardError = FileHandle.nullDevice
            service.standardOutput = FileHandle.nullDevice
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
    @Published var updateHint = ""
    @Published var available = ""
    func checkRelease() async {
        let data = await Task.detached { try? Engine.run(["check-update"]) }.value
        if let data {
            available = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            updateHint = ""
        } else {
            updateHint = "Atualizações internas indisponíveis. Confira a conexão e o acesso do GitHub CLI ao repositório privado."
        }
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

struct SetupGuide: View {
    @ObservedObject var model: Model
    @State private var launch = SMAppService.mainApp.status == .enabled
    @State private var hasFuse = false
    private func detect() {
        hasFuse = FileManager.default.isExecutableFile(atPath: "/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse")
        launch = SMAppService.mainApp.status == .enabled
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !hasFuse || model.accounts.contains(where: { $0.Problem.contains("macFUSE") }) {
                Text("1. Permitir que o Finder mostre o Drive").font(.headline)
                Text("O macFUSE cria a unidade virtual. Instale o componente oficial e aprove a extensão se o macOS solicitar. Se for preciso reiniciar, volte aqui em seguida.")
                HStack {
                    Link("Obter macFUSE", destination: URL(string: "https://macfuse.github.io/")!)
                    Link("Privacidade e Segurança", destination: URL(string: "x-apple.systempreferences:com.apple.preference.security")!)
                    Button("Verificar novamente") { detect(); model.perform() }
                }
            }
            if !model.registered {
                Text("2. Identificar o aplicativo no Google").font(.headline)
                Text("Escolha o arquivo JSON do cadastro OAuth para computador. O arquivo fica neste Mac.")
                Link("Como obter o arquivo", destination: URL(string: "https://github.com/cliqueprojeto/GCP-Drive/blob/main/docs/CADASTRO-GOOGLE.md")!)
            }
            if model.accounts.isEmpty {
                Text("3. Conectar o Google Drive").font(.headline)
                Text("O navegador abrirá o Google. Autorize o acesso para ler e salvar alterações nos arquivos da conta escolhida.").foregroundStyle(.secondary)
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
                    .buttonStyle(.borderedProminent).disabled(!model.registered || !hasFuse)
                Spacer()
                Toggle("Abrir ao iniciar a sessão", isOn: Binding(get: { launch }, set: { enabled in
                    do {
                        if enabled { try SMAppService.mainApp.register() }
                        else { try SMAppService.mainApp.unregister() }
                        if SMAppService.mainApp.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
                        detect()
                    } catch { model.message = error.localizedDescription }
                }))
            }
        }
        .onAppear { detect() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in detect() }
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
            SetupGuide(model: model)
            if !model.updateHint.isEmpty {
                HStack {
                    Text(model.updateHint).font(.caption)
                    Button("Tentar de novo") { Task { await model.checkRelease() } }
                    Link("Downloads", destination: URL(string: "https://github.com/cliqueprojeto/GCP-Drive-Releases/releases")!)
                }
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
        .disabled(model.busy).padding(24).frame(minWidth: 640, minHeight: 580)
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
    var body: some Scene {
        Window("GCP-Drive", id: "drive") {
            if CommandLine.arguments.contains("--smoke-test"), ProcessInfo.processInfo.environment["GCP_DRIVE_STATE"] != nil {
                Text("Verificando o serviço…").task {
                    do {
                        try await Task.detached {
                            FileHandle.standardError.write(Data("Verificando contas\n".utf8))
                            guard try Engine.connect().isEmpty else { exit(2) }
                            FileHandle.standardError.write(Data("Lendo preferências\n".utf8))
                            _ = try Engine.run(["settings"])
                            _ = try Engine.run(["quit"])
                        }.value
                        exit(0)
                    } catch { print(error); exit(1) }
                }
            } else {
                Dashboard()
            }
        }
    }
}
