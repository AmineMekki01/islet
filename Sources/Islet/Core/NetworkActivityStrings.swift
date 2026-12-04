// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// Localized strings for the Network Activity window.
struct NetworkActivityStrings {
    let windowTitle: String
    let subtitle: String
    let openButton: String
    let commandSubtitle: String
    let filterPlaceholder: String
    let activeOnly: String
    let clear: String
    let empty: String
    let loading: String
    let oneServer: String
    let serversFormat: String
    let earlier: String
    let footnote: String
    let appsLabel: String
    let serversLabel: String
    let dataLabel: String
}

extension FeatureStrings {
    static func networkActivity(_ language: AppLanguage) -> NetworkActivityStrings {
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

extension NetworkActivityStrings {
    static let enUS = NetworkActivityStrings(
        windowTitle: "Network Activity",
        subtitle: "Which apps are talking to the internet, and to which servers. Read on this Mac with macOS’s own nettop.",
        openButton: "Connections",
        commandSubtitle: "See which apps connect to the internet",
        filterPlaceholder: "Filter apps or servers",
        activeOnly: "Active only",
        clear: "Clear",
        empty: "No internet connections right now.",
        loading: "Looking at connections…",
        oneServer: "1 server",
        serversFormat: "%d servers",
        earlier: "Earlier",
        footnote: "Servers seen since launch are kept in memory only and cleared when the app quits.",
        appsLabel: "Apps",
        serversLabel: "Servers",
        dataLabel: "Data since launch")

    static let ptBR = NetworkActivityStrings(
        windowTitle: "Atividade de rede",
        subtitle: "Quais apps estão falando com a internet e com quais servidores. Lido neste Mac com o nettop do próprio macOS.",
        openButton: "Conexões",
        commandSubtitle: "Veja quais apps se conectam à internet",
        filterPlaceholder: "Filtrar apps ou servidores",
        activeOnly: "Só ativos",
        clear: "Limpar",
        empty: "Nenhuma conexão com a internet agora.",
        loading: "Verificando conexões…",
        oneServer: "1 servidor",
        serversFormat: "%d servidores",
        earlier: "Antes",
        footnote: "Os servidores vistos desde a abertura ficam só na memória e são apagados quando o app fecha.",
        appsLabel: "Apps",
        serversLabel: "Servidores",
        dataLabel: "Dados desde a abertura")

    static let tr = NetworkActivityStrings(
        windowTitle: "Ağ Etkinliği",
        subtitle: "Hangi uygulamaların internetle ve hangi sunucularla konuştuğu. Bu Mac’te macOS’un kendi nettop aracıyla okunur.",
        openButton: "Bağlantılar",
        commandSubtitle: "İnternete bağlanan uygulamaları gör",
        filterPlaceholder: "Uygulama veya sunucu filtrele",
        activeOnly: "Yalnızca etkin",
        clear: "Temizle",
        empty: "Şu anda internet bağlantısı yok.",
        loading: "Bağlantılara bakılıyor…",
        oneServer: "1 sunucu",
        serversFormat: "%d sunucu",
        earlier: "Önceden",
        footnote: "Açılıştan beri görülen sunucular yalnızca bellekte tutulur ve uygulama kapanınca silinir.",
        appsLabel: "Uygulamalar",
        serversLabel: "Sunucular",
        dataLabel: "Açılıştan beri veri")

    static let ru = NetworkActivityStrings(
        windowTitle: "Сетевая активность",
        subtitle: "Какие приложения обращаются к интернету и к каким серверам. Данные читаются на этом Mac через встроенный nettop.",
        openButton: "Соединения",
        commandSubtitle: "Посмотреть, какие приложения выходят в интернет",
        filterPlaceholder: "Фильтр по приложениям или серверам",
        activeOnly: "Только активные",
        clear: "Очистить",
        empty: "Сейчас нет интернет-соединений.",
        loading: "Проверка соединений…",
        oneServer: "1 сервер",
        serversFormat: "Серверов: %d",
        earlier: "Ранее",
        footnote: "Серверы с момента запуска хранятся только в памяти и стираются при выходе из приложения.",
        appsLabel: "Приложения",
        serversLabel: "Серверы",
        dataLabel: "Данные с запуска")

    static let es = NetworkActivityStrings(
        windowTitle: "Actividad de red",
        subtitle: "Qué apps hablan con internet y con qué servidores. Se lee en este Mac con el nettop del propio macOS.",
        openButton: "Conexiones",
        commandSubtitle: "Mira qué apps se conectan a internet",
        filterPlaceholder: "Filtrar apps o servidores",
        activeOnly: "Solo activas",
        clear: "Borrar",
        empty: "No hay conexiones a internet ahora mismo.",
        loading: "Revisando conexiones…",
        oneServer: "1 servidor",
        serversFormat: "%d servidores",
        earlier: "Antes",
        footnote: "Los servidores vistos desde el inicio se guardan solo en memoria y se borran al cerrar la app.",
        appsLabel: "Apps",
        serversLabel: "Servidores",
        dataLabel: "Datos desde el inicio")

    static let sk = NetworkActivityStrings(
        windowTitle: "Sieťová aktivita",
        subtitle: "Ktoré aplikácie komunikujú s internetom a s akými servermi. Čítané na tomto Macu nástrojom nettop zo systému macOS.",
        openButton: "Pripojenia",
        commandSubtitle: "Pozrite, ktoré aplikácie sa pripájajú na internet",
        filterPlaceholder: "Filtrovať aplikácie alebo servery",
        activeOnly: "Len aktívne",
        clear: "Vymazať",
        empty: "Momentálne žiadne internetové pripojenia.",
        loading: "Kontrolujú sa pripojenia…",
        oneServer: "1 server",
        serversFormat: "Servery: %d",
        earlier: "Predtým",
        footnote: "Servery od spustenia sa uchovávajú len v pamäti a vymažú sa pri ukončení aplikácie.",
        appsLabel: "Aplikácie",
        serversLabel: "Servery",
        dataLabel: "Dáta od spustenia")

    static let de = NetworkActivityStrings(
        windowTitle: "Netzwerkaktivität",
        subtitle: "Welche Apps mit dem Internet sprechen und mit welchen Servern. Auf diesem Mac mit dem nettop von macOS gelesen.",
        openButton: "Verbindungen",
        commandSubtitle: "Sehen, welche Apps sich mit dem Internet verbinden",
        filterPlaceholder: "Apps oder Server filtern",
        activeOnly: "Nur aktive",
        clear: "Leeren",
        empty: "Gerade keine Internetverbindungen.",
        loading: "Verbindungen werden geprüft…",
        oneServer: "1 Server",
        serversFormat: "%d Server",
        earlier: "Früher",
        footnote: "Seit dem Start gesehene Server bleiben nur im Arbeitsspeicher und werden beim Beenden gelöscht.",
        appsLabel: "Apps",
        serversLabel: "Server",
        dataLabel: "Daten seit dem Start")

    static let fr = NetworkActivityStrings(
        windowTitle: "Activité réseau",
        subtitle: "Quelles apps parlent à internet, et à quels serveurs. Lu sur ce Mac avec le nettop de macOS.",
        openButton: "Connexions",
        commandSubtitle: "Voir quelles apps se connectent à internet",
        filterPlaceholder: "Filtrer apps ou serveurs",
        activeOnly: "Actives seulement",
        clear: "Effacer",
        empty: "Aucune connexion internet pour le moment.",
        loading: "Analyse des connexions…",
        oneServer: "1 serveur",
        serversFormat: "%d serveurs",
        earlier: "Plus tôt",
        footnote: "Les serveurs vus depuis le lancement restent en mémoire uniquement et sont effacés à la fermeture de l’app.",
        appsLabel: "Apps",
        serversLabel: "Serveurs",
        dataLabel: "Données depuis le lancement")

    static let it = NetworkActivityStrings(
        windowTitle: "Attività di rete",
        subtitle: "Quali app parlano con internet e con quali server. Letto su questo Mac con il nettop di macOS.",
        openButton: "Connessioni",
        commandSubtitle: "Vedi quali app si collegano a internet",
        filterPlaceholder: "Filtra app o server",
        activeOnly: "Solo attive",
        clear: "Cancella",
        empty: "Nessuna connessione a internet al momento.",
        loading: "Controllo delle connessioni…",
        oneServer: "1 server",
        serversFormat: "%d server",
        earlier: "Prima",
        footnote: "I server visti dall’avvio restano solo in memoria e vengono cancellati alla chiusura dell’app.",
        appsLabel: "App",
        serversLabel: "Server",
        dataLabel: "Dati dall’avvio")

    static let ja = NetworkActivityStrings(
        windowTitle: "ネットワークアクティビティ",
        subtitle: "どのアプリがどのサーバーとインターネット通信しているか。この Mac 上で macOS 標準の nettop から読み取ります。",
        openButton: "接続",
        commandSubtitle: "インターネットに接続しているアプリを表示",
        filterPlaceholder: "アプリまたはサーバーで絞り込む",
        activeOnly: "アクティブのみ",
        clear: "消去",
        empty: "現在インターネット接続はありません。",
        loading: "接続を確認中…",
        oneServer: "1 サーバー",
        serversFormat: "%d サーバー",
        earlier: "以前",
        footnote: "起動後に見つかったサーバーはメモリ上にのみ保持され、アプリ終了時に消去されます。",
        appsLabel: "アプリ",
        serversLabel: "サーバー",
        dataLabel: "起動後のデータ")

    static let ko = NetworkActivityStrings(
        windowTitle: "네트워크 활동",
        subtitle: "어떤 앱이 어떤 서버와 인터넷 통신을 하는지 보여 줍니다. 이 Mac에서 macOS 기본 nettop으로 읽습니다.",
        openButton: "연결",
        commandSubtitle: "인터넷에 연결하는 앱 보기",
        filterPlaceholder: "앱 또는 서버 필터",
        activeOnly: "활성만",
        clear: "지우기",
        empty: "현재 인터넷 연결이 없습니다.",
        loading: "연결 확인 중…",
        oneServer: "서버 1개",
        serversFormat: "서버 %d개",
        earlier: "이전",
        footnote: "실행 후 본 서버는 메모리에만 보관되며 앱을 종료하면 지워집니다.",
        appsLabel: "앱",
        serversLabel: "서버",
        dataLabel: "실행 후 데이터")

    static let uk = NetworkActivityStrings(
        windowTitle: "Мережева активність",
        subtitle: "Які застосунки звертаються до інтернету і до яких серверів. Дані читаються на цьому Mac через вбудований nettop.",
        openButton: "З’єднання",
        commandSubtitle: "Подивитися, які застосунки виходять в інтернет",
        filterPlaceholder: "Фільтр за застосунками або серверами",
        activeOnly: "Лише активні",
        clear: "Очистити",
        empty: "Зараз немає інтернет-з’єднань.",
        loading: "Перевірка з’єднань…",
        oneServer: "1 сервер",
        serversFormat: "Серверів: %d",
        earlier: "Раніше",
        footnote: "Сервери від запуску зберігаються лише в пам’яті й стираються після виходу із застосунку.",
        appsLabel: "Застосунки",
        serversLabel: "Сервери",
        dataLabel: "Дані від запуску")

    static let zhHans = NetworkActivityStrings(
        windowTitle: "网络活动",
        subtitle: "哪些 App 正在连接互联网，以及连接到哪些服务器。在这台 Mac 上通过 macOS 自带的 nettop 读取。",
        openButton: "连接",
        commandSubtitle: "查看哪些 App 连接互联网",
        filterPlaceholder: "筛选 App 或服务器",
        activeOnly: "仅活跃",
        clear: "清除",
        empty: "当前没有互联网连接。",
        loading: "正在查看连接…",
        oneServer: "1 个服务器",
        serversFormat: "%d 个服务器",
        earlier: "之前",
        footnote: "启动以来看到的服务器只保存在内存中，App 退出时清除。",
        appsLabel: "App",
        serversLabel: "服务器",
        dataLabel: "启动以来的数据")

    static let zhTW = NetworkActivityStrings(
        windowTitle: "網路活動",
        subtitle: "哪些 App 正在連線網際網路，以及連到哪些伺服器。在這台 Mac 上透過 macOS 內建的 nettop 讀取。",
        openButton: "連線",
        commandSubtitle: "查看哪些 App 連線網際網路",
        filterPlaceholder: "篩選 App 或伺服器",
        activeOnly: "僅限使用中",
        clear: "清除",
        empty: "目前沒有網際網路連線。",
        loading: "正在查看連線…",
        oneServer: "1 個伺服器",
        serversFormat: "%d 個伺服器",
        earlier: "先前",
        footnote: "啟動以來看到的伺服器只保存在記憶體中，App 結束時清除。",
        appsLabel: "App",
        serversLabel: "伺服器",
        dataLabel: "啟動以來的資料")

    static let zhHK = NetworkActivityStrings(
        windowTitle: "網絡活動",
        subtitle: "邊啲 App 正連線互聯網，同埋連去邊啲伺服器。喺呢部 Mac 用 macOS 內置嘅 nettop 讀取。",
        openButton: "連線",
        commandSubtitle: "睇吓邊啲 App 連線互聯網",
        filterPlaceholder: "篩選 App 或伺服器",
        activeOnly: "只顯示使用中",
        clear: "清除",
        empty: "而家冇互聯網連線。",
        loading: "正在查看連線…",
        oneServer: "1 個伺服器",
        serversFormat: "%d 個伺服器",
        earlier: "較早",
        footnote: "啟動以嚟見到嘅伺服器只會留喺記憶體，App 結束時清除。",
        appsLabel: "App",
        serversLabel: "伺服器",
        dataLabel: "啟動以嚟嘅數據")
}
