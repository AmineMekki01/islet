// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// The screen-share guard's settings and its messages.
struct ScreenShareGuardStrings {
    let title: String
    let caption: String
    let warn: String
    let hideIcons: String
    let hideIconsCaption: String
    let started: String
    let ended: String
    let visibleFormat: String
}

extension FeatureStrings {
    static func screenShareGuard(_ language: AppLanguage) -> ScreenShareGuardStrings {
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

extension ScreenShareGuardStrings {
    static let enUS = ScreenShareGuardStrings(
        title: "Screen-share guard",
        caption: "While another app shares or records your screen, the island, clipboard history and scratchpad stay out of the picture. You still see them.",
        warn: "Warn about password managers and bank pages",
        hideIcons: "Hide desktop icons while sharing",
        hideIconsCaption: "The Finder restarts, so the desktop blinks once at the start and the end.",
        started: "Sharing guard on. Turn on a Focus to silence notifications.",
        ended: "Sharing ended. Guard off.",
        visibleFormat: "%@ is visible to viewers")
    static let ptBR = ScreenShareGuardStrings(
        title: "Proteção ao compartilhar a tela",
        caption: "Enquanto outro app compartilha ou grava a tela, a ilha, o histórico da área de transferência e o bloco de notas ficam fora da imagem. Você continua vendo tudo.",
        warn: "Avisar sobre gerenciadores de senhas e páginas de banco",
        hideIcons: "Ocultar ícones da mesa ao compartilhar",
        hideIconsCaption: "O Finder reinicia, então a mesa pisca uma vez no início e no fim.",
        started: "Proteção ativada. Ative um Foco para silenciar as notificações.",
        ended: "Compartilhamento encerrado. Proteção desativada.",
        visibleFormat: "%@ está visível para quem assiste")
    static let tr = ScreenShareGuardStrings(
        title: "Ekran paylaşımı koruması",
        caption: "Başka bir uygulama ekranınızı paylaşırken veya kaydederken ada, pano geçmişi ve not defteri görüntüye girmez. Siz görmeye devam edersiniz.",
        warn: "Parola yöneticileri ve banka sayfaları için uyar",
        hideIcons: "Paylaşırken masaüstü simgelerini gizle",
        hideIconsCaption: "Finder yeniden başlar; masaüstü başta ve sonda bir kez yanıp söner.",
        started: "Paylaşım koruması açık. Bildirimleri susturmak için bir Odak açın.",
        ended: "Paylaşım bitti. Koruma kapalı.",
        visibleFormat: "%@ izleyicilere görünüyor")
    static let ru = ScreenShareGuardStrings(
        title: "Защита при показе экрана",
        caption: "Пока другое приложение показывает или записывает экран, остров, история буфера и блокнот не попадают в изображение. Вы их по-прежнему видите.",
        warn: "Предупреждать о менеджерах паролей и страницах банков",
        hideIcons: "Скрывать значки рабочего стола при показе",
        hideIconsCaption: "Finder перезапускается, поэтому рабочий стол мигнёт в начале и в конце.",
        started: "Защита показа включена. Включите Фокус, чтобы отключить уведомления.",
        ended: "Показ завершён. Защита выключена.",
        visibleFormat: "Зрители видят: %@")
    static let es = ScreenShareGuardStrings(
        title: "Protección al compartir pantalla",
        caption: "Mientras otra app comparte o graba la pantalla, la isla, el historial del portapapeles y el bloc de notas quedan fuera de la imagen. Tú los sigues viendo.",
        warn: "Avisar de gestores de contraseñas y páginas de bancos",
        hideIcons: "Ocultar los iconos del escritorio al compartir",
        hideIconsCaption: "El Finder se reinicia, así que el escritorio parpadea una vez al empezar y al terminar.",
        started: "Protección activada. Activa un modo de concentración para silenciar las notificaciones.",
        ended: "Se dejó de compartir. Protección desactivada.",
        visibleFormat: "%@ está visible para quienes miran")
    static let sk = ScreenShareGuardStrings(
        title: "Ochrana pri zdieľaní obrazovky",
        caption: "Kým iná aplikácia zdieľa alebo nahráva obrazovku, ostrov, história schránky a zápisník zostávajú mimo obrazu. Vy ich stále vidíte.",
        warn: "Upozorniť na správcov hesiel a stránky bánk",
        hideIcons: "Skryť ikony na ploche počas zdieľania",
        hideIconsCaption: "Finder sa reštartuje, takže plocha na začiatku a na konci raz preblikne.",
        started: "Ochrana zdieľania je zapnutá. Zapnite režim Sústredenie, aby ste stíšili hlásenia.",
        ended: "Zdieľanie sa skončilo. Ochrana je vypnutá.",
        visibleFormat: "%@ vidia diváci")
    static let de = ScreenShareGuardStrings(
        title: "Schutz bei Bildschirmfreigabe",
        caption: "Während eine andere App den Bildschirm teilt oder aufnimmt, bleiben die Insel, der Zwischenablageverlauf und der Notizblock aus dem Bild. Du siehst sie weiterhin.",
        warn: "Vor Passwortmanagern und Bankseiten warnen",
        hideIcons: "Schreibtischsymbole beim Teilen ausblenden",
        hideIconsCaption: "Der Finder startet neu, daher flackert der Schreibtisch am Anfang und am Ende einmal.",
        started: "Freigabeschutz aktiv. Aktiviere einen Fokus, um Mitteilungen stummzuschalten.",
        ended: "Freigabe beendet. Schutz aus.",
        visibleFormat: "%@ ist für Zuschauer sichtbar")
    static let fr = ScreenShareGuardStrings(
        title: "Protection du partage d’écran",
        caption: "Pendant qu’une autre app partage ou enregistre l’écran, l’île, l’historique du presse-papiers et le bloc-notes restent hors de l’image. Vous les voyez toujours.",
        warn: "Avertir pour les gestionnaires de mots de passe et les pages de banque",
        hideIcons: "Masquer les icônes du bureau pendant le partage",
        hideIconsCaption: "Le Finder redémarre : le bureau clignote une fois au début et à la fin.",
        started: "Protection activée. Activez un mode de concentration pour couper les notifications.",
        ended: "Partage terminé. Protection désactivée.",
        visibleFormat: "%@ est visible par les spectateurs")
    static let it = ScreenShareGuardStrings(
        title: "Protezione condivisione schermo",
        caption: "Mentre un’altra app condivide o registra lo schermo, l’isola, la cronologia degli appunti e il blocco note restano fuori dall’immagine. Tu continui a vederli.",
        warn: "Avvisa per gestori di password e pagine bancarie",
        hideIcons: "Nascondi le icone della scrivania durante la condivisione",
        hideIconsCaption: "Il Finder si riavvia, quindi la scrivania lampeggia una volta all’inizio e alla fine.",
        started: "Protezione attiva. Attiva una full immersion per silenziare le notifiche.",
        ended: "Condivisione terminata. Protezione disattivata.",
        visibleFormat: "%@ è visibile a chi guarda")
    static let ja = ScreenShareGuardStrings(
        title: "画面共有ガード",
        caption: "ほかのアプリが画面を共有または収録している間、アイランド、クリップボード履歴、メモは映りません。自分には見えたままです。",
        warn: "パスワード管理アプリや銀行のページを警告",
        hideIcons: "共有中はデスクトップのアイコンを隠す",
        hideIconsCaption: "Finderが再起動するため、開始時と終了時にデスクトップが一度ちらつきます。",
        started: "共有ガードがオンです。通知を止めるには集中モードをオンにしてください。",
        ended: "共有が終了しました。ガードはオフです。",
        visibleFormat: "%@ が視聴者に見えています")
    static let ko = ScreenShareGuardStrings(
        title: "화면 공유 보호",
        caption: "다른 앱이 화면을 공유하거나 녹화하는 동안 아일랜드, 클립보드 기록, 메모장은 화면에 나오지 않습니다. 나에게는 계속 보입니다.",
        warn: "암호 관리자와 은행 페이지 경고",
        hideIcons: "공유 중 데스크탑 아이콘 가리기",
        hideIconsCaption: "Finder가 다시 시작되어 시작과 끝에 데스크탑이 한 번 깜빡입니다.",
        started: "공유 보호가 켜졌습니다. 알림을 끄려면 집중 모드를 켜세요.",
        ended: "공유가 끝났습니다. 보호가 꺼졌습니다.",
        visibleFormat: "%@이(가) 시청자에게 보입니다")
    static let uk = ScreenShareGuardStrings(
        title: "Захист під час показу екрана",
        caption: "Поки інша програма показує або записує екран, острів, історія буфера та нотатник не потрапляють у зображення. Ви й далі їх бачите.",
        warn: "Попереджати про менеджери паролів і сторінки банків",
        hideIcons: "Ховати іконки робочого стола під час показу",
        hideIconsCaption: "Finder перезапускається, тому робочий стіл блимне на початку й наприкінці.",
        started: "Захист показу ввімкнено. Увімкніть Зосередження, щоб вимкнути сповіщення.",
        ended: "Показ завершено. Захист вимкнено.",
        visibleFormat: "Глядачі бачать: %@")
    static let zhHans = ScreenShareGuardStrings(
        title: "屏幕共享保护",
        caption: "其他 App 共享或录制屏幕时，灵动岛、剪贴板历史和便笺不会出现在画面中。你自己仍能看到。",
        warn: "密码管理器和银行页面可见时提醒",
        hideIcons: "共享时隐藏桌面图标",
        hideIconsCaption: "访达会重新启动，所以桌面在开始和结束时各闪一下。",
        started: "共享保护已开启。打开专注模式可静音通知。",
        ended: "共享已结束，保护已关闭。",
        visibleFormat: "观众可以看到 %@")
    static let zhTW = ScreenShareGuardStrings(
        title: "螢幕分享保護",
        caption: "其他 App 分享或錄製螢幕時，動態島、剪貼板記錄和便條不會出現在畫面中。你自己仍然看得到。",
        warn: "密碼管理程式和銀行頁面可見時提醒",
        hideIcons: "分享時隱藏桌面圖像",
        hideIconsCaption: "Finder 會重新啟動，所以桌面在開始和結束時各閃一下。",
        started: "分享保護已開啟。開啟專注模式可將通知靜音。",
        ended: "分享已結束，保護已關閉。",
        visibleFormat: "觀眾看得到 %@")
    static let zhHK = ScreenShareGuardStrings(
        title: "螢幕分享保護",
        caption: "其他 App 分享或錄製螢幕時，動態島、剪貼板記錄和便條不會出現在畫面中。你自己仍然看得到。",
        warn: "密碼管理程式和銀行頁面可見時提醒",
        hideIcons: "分享時隱藏桌面圖像",
        hideIconsCaption: "Finder 會重新啟動，所以桌面在開始和結束時各閃一下。",
        started: "分享保護已開啟。開啟專注模式可將通知靜音。",
        ended: "分享已結束，保護已關閉。",
        visibleFormat: "觀眾看得到 %@")
}
