import SwiftUI
import UIKit
import Combine

// ===== Настройки сервера (поменяйте при необходимости) =====
enum Config {
    static let host = "188.127.241.74"
    static let port: UInt16 = 4533
    static var address: String { "\(host):\(port)" }
    /// Ссылка на группу / сайт. Пустая строка — кнопка скрыта.
    static let groupURL = ""
    /// Где скачать лаунчер для ПК.
    static let pcLauncherURL = "https://github.com/kamran2012281228-glitch/ComfortRP"
}

private let ice = Color(red: 142/255, green: 207/255, blue: 245/255)
private let accent = Color(red: 46/255, green: 134/255, blue: 222/255)
private let panel = Color(red: 14/255, green: 22/255, blue: 42/255)

struct ContentView: View {
    @AppStorage("nick") private var nick = ""
    @State private var editingNick = false
    @State private var nickDraft = ""
    @State private var info: ServerInfo?
    @State private var state: OnlineState = .checking
    @State private var toast: String?
    @State private var showPlayAlert = false

    enum OnlineState { case checking, online, offline }

    private let timer = Timer.publish(every: 15, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 10/255, green: 16/255, blue: 34/255),
                                    Color(red: 18/255, green: 34/255, blue: 64/255),
                                    Color(red: 9/255, green: 12/255, blue: 22/255)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            SnowView().ignoresSafeArea().allowsHitTesting(false)

            VStack(spacing: 18) {
                nickBar
                Spacer(minLength: 8)
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320)
                    .shadow(color: ice.opacity(0.35), radius: 30)
                Spacer(minLength: 8)
                onlineCard
                buttons
            }
            .padding(20)

            if let t = toast {
                VStack {
                    Spacer()
                    Text(t)
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(panel.opacity(0.95), in: Capsule())
                        .padding(.bottom, 30)
                }
                .transition(.opacity)
            }
        }
        .onAppear(perform: refresh)
        .onReceive(timer) { _ in refresh() }
        .alert("Игра на iPhone", isPresented: $showPlayAlert) {
            Button("Скопировать IP") { copyIP() }
            if !Config.pcLauncherURL.isEmpty {
                Button("Лаунчер для ПК") { open(Config.pcLauncherURL) }
            }
            Button("Закрыть", role: .cancel) {}
        } message: {
            Text("Для iPhone пока нет клиента SA-MP, поэтому играть на ComfortRP можно с компьютера через лаунчер ComfortRP. IP сервера: \(Config.address)")
        }
    }

    // MARK: - Ник
    private var nickBar: some View {
        HStack(spacing: 10) {
            Text("НИК").font(.caption.weight(.semibold)).foregroundColor(ice)
            if editingNick {
                TextField("Ivan_Petrov", text: $nickDraft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .foregroundColor(.white)
                    .onSubmit(saveNick)
            } else {
                Text(nick.isEmpty ? "не задан" : nick)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer()
            Button(editingNick ? "Сохранить" : "Сменить") {
                if editingNick { saveNick() } else { nickDraft = nick; editingNick = true }
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(editingNick ? accent : Color(red: 32/255, green: 58/255, blue: 96/255),
                        in: RoundedRectangle(cornerRadius: 10))
            .foregroundColor(.white)
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(panel, in: RoundedRectangle(cornerRadius: 14))
    }

    private func saveNick() {
        let n = nickDraft.trimmingCharacters(in: .whitespaces)
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_[]().$@=")
        guard (3...20).contains(n.count), n.unicodeScalars.allSatisfy({ allowed.contains($0) }) else {
            show("Ник: 3–20 латинских букв, цифр и _ (например Ivan_Petrov)")
            return
        }
        nick = n
        editingNick = false
        show("Ник сохранён")
    }

    // MARK: - Онлайн
    private var onlineCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Circle().fill(dotColor).frame(width: 10, height: 10)
                    Text("ОНЛАЙН СЕРВЕРА").font(.caption.weight(.semibold)).foregroundColor(ice)
                }
                Text(onlineText).font(.system(size: 30, weight: .bold)).foregroundColor(.white)
                Text(Config.address).font(.caption).foregroundColor(.gray)
            }
            Spacer()
            Button(action: copyIP) {
                Image(systemName: "doc.on.doc")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(Color(red: 32/255, green: 58/255, blue: 96/255), in: RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("Скопировать IP")
        }
        .padding(16)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var dotColor: Color {
        switch state {
        case .checking: return .gray
        case .online: return Color(red: 95/255, green: 218/255, blue: 39/255)
        case .offline: return Color(red: 229/255, green: 57/255, blue: 53/255)
        }
    }

    private var onlineText: String {
        switch state {
        case .checking: return "проверка..."
        case .offline: return "сервер выключен"
        case .online: return "\(info?.players ?? 0) / \(info?.maxPlayers ?? 0)"
        }
    }

    private func refresh() {
        SAMPQuery.query(host: Config.host, port: Config.port) { result in
            info = result
            state = result == nil ? .offline : .online
        }
    }

    // MARK: - Кнопки
    private var buttons: some View {
        VStack(spacing: 12) {
            Button(action: play) {
                Text("ИГРАТЬ")
                    .font(.system(size: 24, weight: .heavy))
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .foregroundColor(.white)
                    .background(accent, in: RoundedRectangle(cornerRadius: 18))
            }
            HStack(spacing: 12) {
                smallButton("Скопировать IP", action: copyIP)
                if !Config.groupURL.isEmpty {
                    smallButton("Наша группа") { open(Config.groupURL) }
                }
            }
        }
    }

    private func smallButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundColor(.white)
                .background(Color(red: 32/255, green: 58/255, blue: 96/255), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func play() {
        // Если когда-нибудь появится клиент SA-MP для iOS со схемой samp:// — откроем его.
        if let url = URL(string: "samp://\(Config.address)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            showPlayAlert = true
        }
    }

    private func copyIP() {
        UIPasteboard.general.string = Config.address
        show("IP скопирован: \(Config.address)")
    }

    private func open(_ s: String) {
        if let url = URL(string: s) { UIApplication.shared.open(url) }
    }

    private func show(_ text: String) {
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { if toast == text { toast = nil } }
        }
    }
}

/// Простой падающий снег.
struct SnowView: View {
    private let flakes: [(x: CGFloat, size: CGFloat, speed: Double, delay: Double)] =
        (0..<70).map { _ in (CGFloat.random(in: 0...1), CGFloat.random(in: 1.5...4),
                             Double.random(in: 6...14), Double.random(in: 0...10)) }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for f in flakes {
                    let progress = ((t + f.delay) / f.speed).truncatingRemainder(dividingBy: 1)
                    let y = CGFloat(progress) * (size.height + 20) - 10
                    let x = f.x * size.width + CGFloat(sin((t + f.delay) * 0.8)) * 12
                    let rect = CGRect(x: x, y: y, width: f.size, height: f.size)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.7)))
                }
            }
        }
    }
}
