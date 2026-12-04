// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// The screenshot editor's Auto-redact button and its result.
struct ScreenshotRedactStrings {
    let button: String
    let help: String
    let doneFormat: String
    let nothingFound: String
}

extension FeatureStrings {
    static func screenshotRedact(_ language: AppLanguage) -> ScreenshotRedactStrings {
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

extension ScreenshotRedactStrings {
    static let enUS = ScreenshotRedactStrings(
        button: "Auto-redact",
        help: "Blur emails, phone numbers, card numbers, IBANs, addresses, API keys, passwords and faces. Everything is found on this Mac.",
        doneFormat: "Blurred %d areas",
        nothingFound: "Nothing sensitive found")
    static let ptBR = ScreenshotRedactStrings(
        button: "Ocultar dados",
        help: "Desfoca e-mails, telefones, números de cartão, IBANs, endereços, chaves de API, senhas e rostos. Tudo é detectado neste Mac.",
        doneFormat: "%d áreas desfocadas",
        nothingFound: "Nada sensível encontrado")
    static let tr = ScreenshotRedactStrings(
        button: "Otomatik gizle",
        help: "E-postaları, telefon numaralarını, kart numaralarını, IBAN’ları, adresleri, API anahtarlarını, parolaları ve yüzleri bulanıklaştırır. Her şey bu Mac’te bulunur.",
        doneFormat: "%d alan bulanıklaştırıldı",
        nothingFound: "Hassas bir şey bulunamadı")
    static let ru = ScreenshotRedactStrings(
        button: "Скрыть данные",
        help: "Размывает адреса почты, номера телефонов и карт, IBAN, адреса, API-ключи, пароли и лица. Всё находится на этом Mac.",
        doneFormat: "Размыто областей: %d",
        nothingFound: "Ничего личного не найдено")
    static let es = ScreenshotRedactStrings(
        button: "Ocultar datos",
        help: "Desenfoca correos, teléfonos, números de tarjeta, IBAN, direcciones, claves de API, contraseñas y caras. Todo se detecta en este Mac.",
        doneFormat: "%d zonas desenfocadas",
        nothingFound: "No se encontró nada sensible")
    static let sk = ScreenshotRedactStrings(
        button: "Skryť údaje",
        help: "Rozmaže e-maily, telefónne čísla, čísla kariet, IBAN, adresy, kľúče API, heslá a tváre. Všetko sa nájde na tomto Macu.",
        doneFormat: "Rozmazané oblasti: %d",
        nothingFound: "Nenašlo sa nič citlivé")
    static let de = ScreenshotRedactStrings(
        button: "Automatisch schwärzen",
        help: "Verwischt E-Mails, Telefon- und Kartennummern, IBANs, Adressen, API-Schlüssel, Passwörter und Gesichter. Alles wird auf diesem Mac erkannt.",
        doneFormat: "%d Bereiche verwischt",
        nothingFound: "Nichts Vertrauliches gefunden")
    static let fr = ScreenshotRedactStrings(
        button: "Masquer les données",
        help: "Floute les e-mails, numéros de téléphone et de carte, IBAN, adresses, clés d’API, mots de passe et visages. Tout est détecté sur ce Mac.",
        doneFormat: "%d zones floutées",
        nothingFound: "Rien de sensible trouvé")
    static let it = ScreenshotRedactStrings(
        button: "Oscura dati",
        help: "Sfoca email, numeri di telefono e di carta, IBAN, indirizzi, chiavi API, password e volti. Tutto viene rilevato su questo Mac.",
        doneFormat: "%d aree sfocate",
        nothingFound: "Nessun dato sensibile trovato")
    static let ja = ScreenshotRedactStrings(
        button: "自動で隠す",
        help: "メールアドレス、電話番号、カード番号、IBAN、住所、APIキー、パスワード、顔をぼかします。検出はすべてこのMacで行われます。",
        doneFormat: "%d か所をぼかしました",
        nothingFound: "隠す情報は見つかりませんでした")
    static let ko = ScreenshotRedactStrings(
        button: "자동 가리기",
        help: "이메일, 전화번호, 카드 번호, IBAN, 주소, API 키, 비밀번호와 얼굴을 흐리게 합니다. 모든 감지는 이 Mac에서 이루어집니다.",
        doneFormat: "%d개 영역을 흐리게 함",
        nothingFound: "민감한 정보가 없습니다")
    static let uk = ScreenshotRedactStrings(
        button: "Приховати дані",
        help: "Розмиває адреси пошти, номери телефонів і карток, IBAN, адреси, ключі API, паролі й обличчя. Усе знаходиться на цьому Mac.",
        doneFormat: "Розмито ділянок: %d",
        nothingFound: "Нічого особистого не знайдено")
    static let zhHans = ScreenshotRedactStrings(
        button: "自动遮盖",
        help: "模糊电子邮件、电话号码、卡号、IBAN、地址、API 密钥、密码和人脸。全部在这台 Mac 上识别。",
        doneFormat: "已模糊 %d 处",
        nothingFound: "未发现敏感信息")
    static let zhTW = ScreenshotRedactStrings(
        button: "自動遮蓋",
        help: "模糊電子郵件、電話號碼、卡號、IBAN、地址、API 金鑰、密碼和人臉。全部在這部 Mac 上辨識。",
        doneFormat: "已模糊 %d 處",
        nothingFound: "未發現敏感資訊")
    static let zhHK = ScreenshotRedactStrings(
        button: "自動遮蓋",
        help: "模糊電郵、電話號碼、卡號、IBAN、地址、API 金鑰、密碼和人臉。全部在這部 Mac 上辨識。",
        doneFormat: "已模糊 %d 處",
        nothingFound: "找不到敏感資料")
}
