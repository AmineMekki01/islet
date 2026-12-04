// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// The notice and the switch for an agent that stopped to ask the person.
struct AgentWaitingStrings {
    let needsYouFormat: String
    let alert: String

    func needsYou(_ agent: String) -> String { String(format: needsYouFormat, agent) }
}

extension FeatureStrings {
    static func agentWaiting(_ language: AppLanguage) -> AgentWaitingStrings {
        switch language {
        case .enUS: return .enUS
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .sk: return .sk
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .uk: return .uk
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        }
    }
}

extension AgentWaitingStrings {
    static let enUS = AgentWaitingStrings(needsYouFormat: "%@ needs you", alert: "When an agent waits for you")
    static let ptBR = AgentWaitingStrings(needsYouFormat: "%@ precisa de você", alert: "Quando um agente espera por você")
    static let tr = AgentWaitingStrings(needsYouFormat: "%@ sizi bekliyor", alert: "Bir ajan sizi beklediğinde")
    static let ru = AgentWaitingStrings(needsYouFormat: "%@ ждёт вас", alert: "Когда агент ждёт вашего ответа")
    static let es = AgentWaitingStrings(needsYouFormat: "%@ te necesita", alert: "Cuando un agente te espera")
    static let sk = AgentWaitingStrings(needsYouFormat: "%@ čaká na vás", alert: "Keď agent čaká na vás")
    static let de = AgentWaitingStrings(needsYouFormat: "%@ wartet auf dich", alert: "Wenn ein Agent auf dich wartet")
    static let fr = AgentWaitingStrings(needsYouFormat: "%@ a besoin de vous", alert: "Quand un agent vous attend")
    static let it = AgentWaitingStrings(needsYouFormat: "%@ ha bisogno di te", alert: "Quando un agente ti aspetta")
    static let ja = AgentWaitingStrings(needsYouFormat: "%@が確認を待っています", alert: "エージェントが確認を待っているとき")
    static let ko = AgentWaitingStrings(needsYouFormat: "%@이(가) 기다리고 있습니다", alert: "에이전트가 사용자를 기다릴 때")
    static let uk = AgentWaitingStrings(needsYouFormat: "%@ чекає на вас", alert: "Коли агент чекає на вашу відповідь")
    static let zhHans = AgentWaitingStrings(needsYouFormat: "%@ 在等你", alert: "智能体等待你时")
    static let zhTW = AgentWaitingStrings(needsYouFormat: "%@ 在等你", alert: "代理程式等待你時")
    static let zhHK = AgentWaitingStrings(needsYouFormat: "%@ 在等你", alert: "代理程式等待你時")
}
