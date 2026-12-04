// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// Localized strings for searching screenshots by their text.
struct ScreenshotSearchStrings {
    let windowTitle: String
    let subtitle: String
    let settingsToggle: String
    let settingsCaption: String
    let openButton: String
    let commandSubtitle: String
    let placeholder: String
    let readingFormat: String
    let searchableFormat: String
    let empty: String
    let noMatches: String
    let disabled: String
    let enableButton: String
    let revealInFinder: String
    let relatedBadge: String
    let findSimilar: String
    let similarToFormat: String
    let backToSearch: String
    let filterAll: String
    let filterToday: String
    let filterThisWeek: String
    let groupYesterday: String
    let copyImage: String
    let copyText: String
    let keyboardHint: String
}

extension FeatureStrings {
    static func screenshotSearch(_ language: AppLanguage) -> ScreenshotSearchStrings {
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

extension ScreenshotSearchStrings {
    static let enUS = ScreenshotSearchStrings(
        windowTitle: "Search Screenshots",
        subtitle: "Find a screenshot by any word that appears in it. Text is read on this Mac and never leaves it.",
        settingsToggle: "Make screenshots searchable",
        settingsCaption: "Covers Islet’s screenshots and the ones macOS saves with ⌘⇧3 and ⌘⇧4. The text in each is read once, on this Mac, and kept in Islet’s private folder; its words are also added to each file so Spotlight can find it.",
        openButton: "Search Screenshots",
        commandSubtitle: "Find a screenshot by the text in it",
        placeholder: "Search text in screenshots",
        readingFormat: "Reading screenshots… %d left",
        searchableFormat: "%d screenshots searchable",
        empty: "No screenshots yet",
        noMatches: "No screenshot contains that text",
        disabled: "Screenshot search is off.",
        enableButton: "Turn On",
        revealInFinder: "Show in Finder",
        relatedBadge: "Similar meaning",
        findSimilar: "Find Similar",
        similarToFormat: "Looks like %@",
        backToSearch: "Back to Search",
        filterAll: "All",
        filterToday: "Today",
        filterThisWeek: "This Week",
        groupYesterday: "Yesterday",
        copyImage: "Copy Image",
        copyText: "Copy Text",
        keyboardHint: "↑↓←→ move · ↵ open · Space or ⌘Y preview · ⌘⇧C copy text · ⌥⌘C copy image"
    )
    static let ptBR = ScreenshotSearchStrings(
        windowTitle: "Pesquisar capturas",
        subtitle: "Encontre uma captura por qualquer palavra que apareça nela. O texto é lido neste Mac e nunca sai dele.",
        settingsToggle: "Tornar capturas pesquisáveis",
        settingsCaption: "Lê o texto de cada captura uma vez, neste Mac, e guarda só esse texto na pasta privada do Islet.",
        openButton: "Pesquisar capturas",
        commandSubtitle: "Encontre uma captura pelo texto nela",
        placeholder: "Pesquisar texto nas capturas",
        readingFormat: "Lendo capturas… faltam %d",
        searchableFormat: "%d capturas pesquisáveis",
        empty: "Nenhuma captura ainda",
        noMatches: "Nenhuma captura contém esse texto",
        disabled: "A pesquisa de capturas está desligada.",
        enableButton: "Ligar",
        revealInFinder: "Mostrar no Finder",
        relatedBadge: "Sentido parecido",
        findSimilar: "Encontrar parecidas",
        similarToFormat: "Parecidas com %@",
        backToSearch: "Voltar à pesquisa",
        filterAll: "Todas",
        filterToday: "Hoje",
        filterThisWeek: "Esta semana",
        groupYesterday: "Ontem",
        copyImage: "Copiar imagem",
        copyText: "Copiar texto",
        keyboardHint: "↑↓←→ mover · ↵ abrir · Espaço ou ⌘Y pré-visualizar · ⌘⇧C copiar texto · ⌥⌘C copiar imagem"
    )
    static let tr = ScreenshotSearchStrings(
        windowTitle: "Ekran Görüntülerinde Ara",
        subtitle: "Bir ekran görüntüsünü içindeki herhangi bir kelimeyle bulun. Metin bu Mac’te okunur ve asla dışarı çıkmaz.",
        settingsToggle: "Ekran görüntülerini aranabilir yap",
        settingsCaption: "Her ekran görüntüsündeki metni bu Mac’te bir kez okur ve yalnızca bu metni Islet’in özel klasöründe tutar.",
        openButton: "Ekran Görüntülerinde Ara",
        commandSubtitle: "Bir ekran görüntüsünü içindeki metinle bulun",
        placeholder: "Ekran görüntülerinde metin ara",
        readingFormat: "Ekran görüntüleri okunuyor… %d kaldı",
        searchableFormat: "%d ekran görüntüsü aranabilir",
        empty: "Henüz ekran görüntüsü yok",
        noMatches: "Bu metni içeren ekran görüntüsü yok",
        disabled: "Ekran görüntüsü araması kapalı.",
        enableButton: "Aç",
        revealInFinder: "Finder’da Göster",
        relatedBadge: "Benzer anlam",
        findSimilar: "Benzerlerini Bul",
        similarToFormat: "%@ benzeri",
        backToSearch: "Aramaya Dön",
        filterAll: "Tümü",
        filterToday: "Bugün",
        filterThisWeek: "Bu Hafta",
        groupYesterday: "Dün",
        copyImage: "Görüntüyü Kopyala",
        copyText: "Metni Kopyala",
        keyboardHint: "↑↓←→ gezin · ↵ aç · Boşluk veya ⌘Y önizle · ⌘⇧C metni kopyala · ⌥⌘C görüntüyü kopyala"
    )
    static let ru = ScreenshotSearchStrings(
        windowTitle: "Поиск по снимкам",
        subtitle: "Найдите снимок экрана по любому слову на нём. Текст распознаётся на этом Mac и никуда не отправляется.",
        settingsToggle: "Искать по тексту на снимках",
        settingsCaption: "Один раз распознаёт текст каждого снимка на этом Mac и хранит только этот текст в личной папке Islet.",
        openButton: "Поиск по снимкам",
        commandSubtitle: "Найти снимок по тексту на нём",
        placeholder: "Искать текст на снимках",
        readingFormat: "Распознавание снимков… осталось %d",
        searchableFormat: "Доступно для поиска: %d",
        empty: "Снимков пока нет",
        noMatches: "Ни на одном снимке нет такого текста",
        disabled: "Поиск по снимкам выключен.",
        enableButton: "Включить",
        revealInFinder: "Показать в Finder",
        relatedBadge: "Похожий смысл",
        findSimilar: "Найти похожие",
        similarToFormat: "Похожие на %@",
        backToSearch: "Назад к поиску",
        filterAll: "Все",
        filterToday: "Сегодня",
        filterThisWeek: "На этой неделе",
        groupYesterday: "Вчера",
        copyImage: "Скопировать изображение",
        copyText: "Скопировать текст",
        keyboardHint: "↑↓←→ перемещение · ↵ открыть · Пробел или ⌘Y просмотр · ⌘⇧C скопировать текст · ⌥⌘C скопировать изображение"
    )
    static let es = ScreenshotSearchStrings(
        windowTitle: "Buscar capturas",
        subtitle: "Encuentra una captura por cualquier palabra que aparezca en ella. El texto se lee en este Mac y nunca sale de él.",
        settingsToggle: "Hacer las capturas buscables",
        settingsCaption: "Lee el texto de cada captura una vez, en este Mac, y guarda solo ese texto en la carpeta privada de Islet.",
        openButton: "Buscar capturas",
        commandSubtitle: "Encuentra una captura por su texto",
        placeholder: "Buscar texto en las capturas",
        readingFormat: "Leyendo capturas… quedan %d",
        searchableFormat: "%d capturas buscables",
        empty: "Aún no hay capturas",
        noMatches: "Ninguna captura contiene ese texto",
        disabled: "La búsqueda de capturas está desactivada.",
        enableButton: "Activar",
        revealInFinder: "Mostrar en Finder",
        relatedBadge: "Significado similar",
        findSimilar: "Buscar similares",
        similarToFormat: "Parecidas a %@",
        backToSearch: "Volver a la búsqueda",
        filterAll: "Todas",
        filterToday: "Hoy",
        filterThisWeek: "Esta semana",
        groupYesterday: "Ayer",
        copyImage: "Copiar imagen",
        copyText: "Copiar texto",
        keyboardHint: "↑↓←→ moverse · ↵ abrir · Espacio o ⌘Y vista previa · ⌘⇧C copiar texto · ⌥⌘C copiar imagen"
    )
    static let sk = ScreenshotSearchStrings(
        windowTitle: "Hľadať v snímkach",
        subtitle: "Nájdite snímku obrazovky podľa ľubovoľného slova na nej. Text sa číta na tomto Macu a nikdy ho neopustí.",
        settingsToggle: "Sprístupniť snímky vyhľadávaniu",
        settingsCaption: "Text každej snímky prečíta raz, na tomto Macu, a uchová iba tento text v súkromnom priečinku Isletu.",
        openButton: "Hľadať v snímkach",
        commandSubtitle: "Nájdite snímku podľa textu na nej",
        placeholder: "Hľadať text v snímkach",
        readingFormat: "Čítam snímky… zostáva %d",
        searchableFormat: "Snímky na vyhľadávanie: %d",
        empty: "Zatiaľ žiadne snímky",
        noMatches: "Žiadna snímka neobsahuje tento text",
        disabled: "Vyhľadávanie v snímkach je vypnuté.",
        enableButton: "Zapnúť",
        revealInFinder: "Zobraziť vo Finderi",
        relatedBadge: "Podobný význam",
        findSimilar: "Nájsť podobné",
        similarToFormat: "Podobné ako %@",
        backToSearch: "Späť na hľadanie",
        filterAll: "Všetky",
        filterToday: "Dnes",
        filterThisWeek: "Tento týždeň",
        groupYesterday: "Včera",
        copyImage: "Kopírovať obrázok",
        copyText: "Kopírovať text",
        keyboardHint: "↑↓←→ pohyb · ↵ otvoriť · Medzerník alebo ⌘Y náhľad · ⌘⇧C kopírovať text · ⌥⌘C kopírovať obrázok"
    )
    static let de = ScreenshotSearchStrings(
        windowTitle: "Bildschirmfotos durchsuchen",
        subtitle: "Finde ein Bildschirmfoto über jedes Wort darin. Der Text wird auf diesem Mac gelesen und verlässt ihn nie.",
        settingsToggle: "Bildschirmfotos durchsuchbar machen",
        settingsCaption: "Liest den Text jedes Bildschirmfotos einmal auf diesem Mac und speichert nur diesen Text in Islets privatem Ordner.",
        openButton: "Bildschirmfotos durchsuchen",
        commandSubtitle: "Ein Bildschirmfoto über seinen Text finden",
        placeholder: "Text in Bildschirmfotos suchen",
        readingFormat: "Bildschirmfotos werden gelesen … noch %d",
        searchableFormat: "%d Bildschirmfotos durchsuchbar",
        empty: "Noch keine Bildschirmfotos",
        noMatches: "Kein Bildschirmfoto enthält diesen Text",
        disabled: "Die Suche in Bildschirmfotos ist aus.",
        enableButton: "Einschalten",
        revealInFinder: "Im Finder zeigen",
        relatedBadge: "Ähnliche Bedeutung",
        findSimilar: "Ähnliche finden",
        similarToFormat: "Ähnlich wie %@",
        backToSearch: "Zurück zur Suche",
        filterAll: "Alle",
        filterToday: "Heute",
        filterThisWeek: "Diese Woche",
        groupYesterday: "Gestern",
        copyImage: "Bild kopieren",
        copyText: "Text kopieren",
        keyboardHint: "↑↓←→ bewegen · ↵ öffnen · Leertaste oder ⌘Y Vorschau · ⌘⇧C Text kopieren · ⌥⌘C Bild kopieren"
    )
    static let fr = ScreenshotSearchStrings(
        windowTitle: "Rechercher dans les captures",
        subtitle: "Retrouvez une capture grâce à n’importe quel mot qu’elle contient. Le texte est lu sur ce Mac et ne le quitte jamais.",
        settingsToggle: "Rendre les captures cherchables",
        settingsCaption: "Lit une fois le texte de chaque capture, sur ce Mac, et ne garde que ce texte dans le dossier privé d’Islet.",
        openButton: "Rechercher dans les captures",
        commandSubtitle: "Retrouver une capture par son texte",
        placeholder: "Rechercher du texte dans les captures",
        readingFormat: "Lecture des captures… encore %d",
        searchableFormat: "%d captures cherchables",
        empty: "Aucune capture pour l’instant",
        noMatches: "Aucune capture ne contient ce texte",
        disabled: "La recherche dans les captures est désactivée.",
        enableButton: "Activer",
        revealInFinder: "Afficher dans le Finder",
        relatedBadge: "Sens proche",
        findSimilar: "Trouver des captures similaires",
        similarToFormat: "Ressemble à %@",
        backToSearch: "Retour à la recherche",
        filterAll: "Toutes",
        filterToday: "Aujourd’hui",
        filterThisWeek: "Cette semaine",
        groupYesterday: "Hier",
        copyImage: "Copier l’image",
        copyText: "Copier le texte",
        keyboardHint: "↑↓←→ se déplacer · ↵ ouvrir · Espace ou ⌘Y aperçu · ⌘⇧C copier le texte · ⌥⌘C copier l’image"
    )
    static let it = ScreenshotSearchStrings(
        windowTitle: "Cerca negli screenshot",
        subtitle: "Trova uno screenshot tramite qualsiasi parola contenuta. Il testo viene letto su questo Mac e non lo lascia mai.",
        settingsToggle: "Rendi ricercabili gli screenshot",
        settingsCaption: "Legge una volta il testo di ogni screenshot, su questo Mac, e conserva solo quel testo nella cartella privata di Islet.",
        openButton: "Cerca negli screenshot",
        commandSubtitle: "Trova uno screenshot dal suo testo",
        placeholder: "Cerca testo negli screenshot",
        readingFormat: "Lettura degli screenshot… ne mancano %d",
        searchableFormat: "%d screenshot ricercabili",
        empty: "Ancora nessuno screenshot",
        noMatches: "Nessuno screenshot contiene quel testo",
        disabled: "La ricerca negli screenshot è disattivata.",
        enableButton: "Attiva",
        revealInFinder: "Mostra nel Finder",
        relatedBadge: "Significato simile",
        findSimilar: "Trova simili",
        similarToFormat: "Simili a %@",
        backToSearch: "Torna alla ricerca",
        filterAll: "Tutti",
        filterToday: "Oggi",
        filterThisWeek: "Questa settimana",
        groupYesterday: "Ieri",
        copyImage: "Copia immagine",
        copyText: "Copia testo",
        keyboardHint: "↑↓←→ spostati · ↵ apri · Spazio o ⌘Y anteprima · ⌘⇧C copia testo · ⌥⌘C copia immagine"
    )
    static let ja = ScreenshotSearchStrings(
        windowTitle: "スクリーンショットを検索",
        subtitle: "写っている語でスクリーンショットを探せます。文字はこの Mac 上で読み取られ、外部に送信されません。",
        settingsToggle: "スクリーンショットを検索可能にする",
        settingsCaption: "各スクリーンショットの文字をこの Mac 上で一度だけ読み取り、その文字だけを Islet の専用フォルダに保存します。",
        openButton: "スクリーンショットを検索",
        commandSubtitle: "写っている文字でスクリーンショットを探す",
        placeholder: "スクリーンショット内の文字を検索",
        readingFormat: "読み取り中… 残り %d 件",
        searchableFormat: "検索可能: %d 件",
        empty: "スクリーンショットはまだありません",
        noMatches: "その文字を含むスクリーンショットはありません",
        disabled: "スクリーンショット検索はオフです。",
        enableButton: "オンにする",
        revealInFinder: "Finder で表示",
        relatedBadge: "意味が近い",
        findSimilar: "似たものを探す",
        similarToFormat: "%@ に似たもの",
        backToSearch: "検索に戻る",
        filterAll: "すべて",
        filterToday: "今日",
        filterThisWeek: "今週",
        groupYesterday: "昨日",
        copyImage: "画像をコピー",
        copyText: "テキストをコピー",
        keyboardHint: "↑↓←→ 移動 · ↵ 開く · スペースまたは ⌘Y プレビュー · ⌘⇧C テキストをコピー · ⌥⌘C 画像をコピー"
    )
    static let ko = ScreenshotSearchStrings(
        windowTitle: "스크린샷 검색",
        subtitle: "스크린샷에 보이는 단어로 찾으세요. 텍스트는 이 Mac에서 읽히며 밖으로 나가지 않습니다.",
        settingsToggle: "스크린샷을 검색 가능하게",
        settingsCaption: "각 스크린샷의 텍스트를 이 Mac에서 한 번 읽고 그 텍스트만 Islet 개인 폴더에 보관합니다.",
        openButton: "스크린샷 검색",
        commandSubtitle: "텍스트로 스크린샷 찾기",
        placeholder: "스크린샷 속 텍스트 검색",
        readingFormat: "스크린샷 읽는 중… %d개 남음",
        searchableFormat: "검색 가능한 스크린샷 %d개",
        empty: "아직 스크린샷이 없습니다",
        noMatches: "그 텍스트가 있는 스크린샷이 없습니다",
        disabled: "스크린샷 검색이 꺼져 있습니다.",
        enableButton: "켜기",
        revealInFinder: "Finder에서 보기",
        relatedBadge: "비슷한 의미",
        findSimilar: "비슷한 항목 찾기",
        similarToFormat: "%@와(과) 비슷한 항목",
        backToSearch: "검색으로 돌아가기",
        filterAll: "전체",
        filterToday: "오늘",
        filterThisWeek: "이번 주",
        groupYesterday: "어제",
        copyImage: "이미지 복사",
        copyText: "텍스트 복사",
        keyboardHint: "↑↓←→ 이동 · ↵ 열기 · 스페이스 또는 ⌘Y 미리보기 · ⌘⇧C 텍스트 복사 · ⌥⌘C 이미지 복사"
    )
    static let uk = ScreenshotSearchStrings(
        windowTitle: "Пошук у знімках",
        subtitle: "Знайдіть знімок екрана за будь-яким словом на ньому. Текст розпізнається на цьому Mac і нікуди не надсилається.",
        settingsToggle: "Шукати за текстом на знімках",
        settingsCaption: "Один раз розпізнає текст кожного знімка на цьому Mac і зберігає лише цей текст в особистій папці Islet.",
        openButton: "Пошук у знімках",
        commandSubtitle: "Знайти знімок за текстом на ньому",
        placeholder: "Шукати текст на знімках",
        readingFormat: "Розпізнавання знімків… залишилося %d",
        searchableFormat: "Доступно для пошуку: %d",
        empty: "Знімків поки немає",
        noMatches: "Жоден знімок не містить цього тексту",
        disabled: "Пошук у знімках вимкнено.",
        enableButton: "Увімкнути",
        revealInFinder: "Показати у Finder",
        relatedBadge: "Схожий зміст",
        findSimilar: "Знайти схожі",
        similarToFormat: "Схожі на %@",
        backToSearch: "Назад до пошуку",
        filterAll: "Усі",
        filterToday: "Сьогодні",
        filterThisWeek: "Цього тижня",
        groupYesterday: "Учора",
        copyImage: "Скопіювати зображення",
        copyText: "Скопіювати текст",
        keyboardHint: "↑↓←→ переміщення · ↵ відкрити · Пробіл або ⌘Y перегляд · ⌘⇧C скопіювати текст · ⌥⌘C скопіювати зображення"
    )
    static let zhHans = ScreenshotSearchStrings(
        windowTitle: "搜索截图",
        subtitle: "用截图中出现的任意文字找到它。文字在这台 Mac 上识别，绝不会离开它。",
        settingsToggle: "让截图可搜索",
        settingsCaption: "在这台 Mac 上对每张截图的文字识别一次，仅将这些文字保存在 Islet 的私有文件夹中。",
        openButton: "搜索截图",
        commandSubtitle: "按截图中的文字查找",
        placeholder: "搜索截图中的文字",
        readingFormat: "正在读取截图… 还剩 %d 张",
        searchableFormat: "%d 张截图可搜索",
        empty: "还没有截图",
        noMatches: "没有截图包含这段文字",
        disabled: "截图搜索已关闭。",
        enableButton: "打开",
        revealInFinder: "在 Finder 中显示",
        relatedBadge: "含义相近",
        findSimilar: "查找相似截图",
        similarToFormat: "与 %@ 相似",
        backToSearch: "返回搜索",
        filterAll: "全部",
        filterToday: "今天",
        filterThisWeek: "本周",
        groupYesterday: "昨天",
        copyImage: "拷贝图像",
        copyText: "拷贝文字",
        keyboardHint: "↑↓←→ 移动 · ↵ 打开 · 空格或 ⌘Y 预览 · ⌘⇧C 拷贝文字 · ⌥⌘C 拷贝图像"
    )
    static let zhTW = ScreenshotSearchStrings(
        windowTitle: "搜尋截圖",
        subtitle: "用截圖中出現的任何文字找到它。文字在這台 Mac 上辨識，絕不會離開它。",
        settingsToggle: "讓截圖可搜尋",
        settingsCaption: "在這台 Mac 上對每張截圖的文字辨識一次，只把這些文字保存在 Islet 的私人資料夾中。",
        openButton: "搜尋截圖",
        commandSubtitle: "依截圖中的文字尋找",
        placeholder: "搜尋截圖中的文字",
        readingFormat: "正在讀取截圖… 還剩 %d 張",
        searchableFormat: "%d 張截圖可搜尋",
        empty: "還沒有截圖",
        noMatches: "沒有截圖包含這段文字",
        disabled: "截圖搜尋已關閉。",
        enableButton: "開啟",
        revealInFinder: "在 Finder 中顯示",
        relatedBadge: "含義相近",
        findSimilar: "尋找相似截圖",
        similarToFormat: "與 %@ 相似",
        backToSearch: "返回搜尋",
        filterAll: "全部",
        filterToday: "今天",
        filterThisWeek: "本週",
        groupYesterday: "昨天",
        copyImage: "拷貝影像",
        copyText: "拷貝文字",
        keyboardHint: "↑↓←→ 移動 · ↵ 打開 · 空白鍵或 ⌘Y 預覽 · ⌘⇧C 拷貝文字 · ⌥⌘C 拷貝影像"
    )
    static let zhHK = ScreenshotSearchStrings(
        windowTitle: "搜尋截圖",
        subtitle: "用截圖入面出現嘅任何文字搵返佢。文字喺呢部 Mac 上辨識，絕對唔會離開佢。",
        settingsToggle: "令截圖可以搜尋",
        settingsCaption: "喺呢部 Mac 上將每張截圖嘅文字辨識一次，只將呢啲文字保存喺 Islet 嘅私人資料夾。",
        openButton: "搜尋截圖",
        commandSubtitle: "按截圖入面嘅文字搵",
        placeholder: "搜尋截圖入面嘅文字",
        readingFormat: "讀取緊截圖… 仲有 %d 張",
        searchableFormat: "%d 張截圖可以搜尋",
        empty: "仲未有截圖",
        noMatches: "冇截圖有呢段文字",
        disabled: "截圖搜尋已關閉。",
        enableButton: "開啟",
        revealInFinder: "喺 Finder 顯示",
        relatedBadge: "意思相近",
        findSimilar: "搵相似截圖",
        similarToFormat: "同 %@ 相似",
        backToSearch: "返回搜尋",
        filterAll: "全部",
        filterToday: "今日",
        filterThisWeek: "今個星期",
        groupYesterday: "尋日",
        copyImage: "拷貝圖像",
        copyText: "拷貝文字",
        keyboardHint: "↑↓←→ 移動 · ↵ 打開 · 空白鍵或 ⌘Y 預覽 · ⌘⇧C 拷貝文字 · ⌥⌘C 拷貝圖像"
    )
}
