import Foundation
import Network

/// Информация о сервере SA-MP (ответ на query-пакет 'i').
struct ServerInfo {
    let players: Int
    let maxPlayers: Int
    let hostname: String
}

/// Запрос онлайна SA-MP сервера по UDP (тот же протокол, что в браузере серверов SA-MP).
enum SAMPQuery {
    static func query(host: String, port: UInt16, timeout: TimeInterval = 3,
                      completion: @escaping (ServerInfo?) -> Void) {
        let ipParts = host.split(separator: ".").compactMap { UInt8($0) }
        guard ipParts.count == 4, let nwPort = NWEndpoint.Port(rawValue: port) else {
            completion(nil)
            return
        }

        let queue = DispatchQueue(label: "comfortrp.query")
        let conn = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .udp)
        var finished = false

        // Все вызовы finish идут на одной очереди, поэтому флаг безопасен.
        func finish(_ info: ServerInfo?) {
            if finished { return }
            finished = true
            conn.cancel()
            DispatchQueue.main.async { completion(info) }
        }

        var packet = Data("SAMP".utf8)
        packet.append(contentsOf: ipParts)
        packet.append(UInt8(port & 0xFF))
        packet.append(UInt8(port >> 8))
        packet.append(UInt8(ascii: "i"))

        conn.stateUpdateHandler = { state in
            switch state {
            case .ready:
                conn.send(content: packet, completion: .contentProcessed { _ in })
                conn.receiveMessage { data, _, _, _ in
                    guard let data = data else { finish(nil); return }
                    let b = [UInt8](data)
                    // 0-3 "SAMP", 4-7 IP, 8-9 порт, 10 'i', 11 пароль, 12-13 игроки, 14-15 слоты
                    guard b.count >= 16, b[10] == UInt8(ascii: "i") else { finish(nil); return }
                    let players = Int(b[12]) | (Int(b[13]) << 8)
                    let maxPlayers = Int(b[14]) | (Int(b[15]) << 8)
                    var name = ""
                    if b.count >= 20 {
                        let len = Int(b[16]) | (Int(b[17]) << 8) | (Int(b[18]) << 16) | (Int(b[19]) << 24)
                        if len > 0 && 20 + len <= b.count {
                            name = String(data: Data(b[20..<(20 + len)]), encoding: .windowsCP1251) ?? ""
                        }
                    }
                    finish(ServerInfo(players: players, maxPlayers: maxPlayers, hostname: name))
                }
            case .failed(_), .cancelled:
                finish(nil)
            default:
                break
            }
        }
        conn.start(queue: queue)
        queue.asyncAfter(deadline: .now() + timeout) { finish(nil) }
    }
}
