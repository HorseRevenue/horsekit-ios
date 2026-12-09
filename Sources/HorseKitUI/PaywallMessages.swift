import Foundation

/// The few words the SDK says itself — alerts and the grown-up check — in the paywall's language.
/// Everything else on a paywall comes from the design.
struct PaywallMessages {
    var errorTitle = "Something went wrong"
    var ok = "OK"
    var nothingToRestore = "There are no purchases to restore on this Apple ID."
    var restored = "Your purchases were restored."
    var pending = "Your purchase is waiting for approval."
    var gateTitle = "Ask a grown-up"
    /// Two numbers to multiply.
    var gateQuestion = "What is %d × %d?"
    var cancel = "Cancel"
    var close = "Close"
    var retry = "Try again"
    var unavailable = "This page can't be shown right now."
    /// In place of the plans when StoreKit returned none of them.
    var pricesUnavailable = "Couldn't load prices. Check your connection and try again."

    static func forLocale(_ identifier: String) -> PaywallMessages {
        let lang = identifier.lowercased()
        let key = lang.hasPrefix("zh") ? (lang.contains("hant") || lang.contains("tw") || lang.contains("hk") ? "zh-hant" : "zh-hans") : String(lang.prefix(2))
        return table[key] ?? PaywallMessages()
    }

    private static let table: [String: PaywallMessages] = [
        "de": .init(errorTitle: "Etwas ist schiefgelaufen", ok: "OK", nothingToRestore: "Mit dieser Apple-ID gibt es keine Käufe zum Wiederherstellen.", restored: "Deine Käufe wurden wiederhergestellt.", pending: "Dein Kauf wartet auf Genehmigung.", gateTitle: "Frag einen Erwachsenen", gateQuestion: "Wie viel ist %d × %d?", cancel: "Abbrechen", close: "Schließen", retry: "Erneut versuchen", unavailable: "Diese Seite kann gerade nicht angezeigt werden.", pricesUnavailable: "Preise konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut."),
        "fr": .init(errorTitle: "Une erreur est survenue", ok: "OK", nothingToRestore: "Aucun achat à restaurer pour cet identifiant Apple.", restored: "Vos achats ont été restaurés.", pending: "Votre achat est en attente d’approbation.", gateTitle: "Demande à un adulte", gateQuestion: "Combien font %d × %d ?", cancel: "Annuler", close: "Fermer", retry: "Réessayer", unavailable: "Cette page ne peut pas être affichée pour le moment.", pricesUnavailable: "Impossible de charger les prix. Vérifiez votre connexion et réessayez."),
        "es": .init(errorTitle: "Algo salió mal", ok: "OK", nothingToRestore: "No hay compras que restaurar en este Apple ID.", restored: "Tus compras se han restaurado.", pending: "Tu compra está pendiente de aprobación.", gateTitle: "Pídeselo a un adulto", gateQuestion: "¿Cuánto es %d × %d?", cancel: "Cancelar", close: "Cerrar", retry: "Reintentar", unavailable: "Esta página no se puede mostrar ahora.", pricesUnavailable: "No se pudieron cargar los precios. Revisa tu conexión e inténtalo de nuevo."),
        "it": .init(errorTitle: "Qualcosa è andato storto", ok: "OK", nothingToRestore: "Non ci sono acquisti da ripristinare per questo ID Apple.", restored: "I tuoi acquisti sono stati ripristinati.", pending: "Il tuo acquisto è in attesa di approvazione.", gateTitle: "Chiedi a un adulto", gateQuestion: "Quanto fa %d × %d?", cancel: "Annulla", close: "Chiudi", retry: "Riprova", unavailable: "Questa pagina non può essere mostrata ora.", pricesUnavailable: "Impossibile caricare i prezzi. Controlla la connessione e riprova."),
        "pt": .init(errorTitle: "Algo deu errado", ok: "OK", nothingToRestore: "Não há compras para restaurar neste ID Apple.", restored: "Suas compras foram restauradas.", pending: "Sua compra está aguardando aprovação.", gateTitle: "Peça a um adulto", gateQuestion: "Quanto é %d × %d?", cancel: "Cancelar", close: "Fechar", retry: "Tentar novamente", unavailable: "Esta página não pode ser exibida agora.", pricesUnavailable: "Não foi possível carregar os preços. Verifique sua conexão e tente novamente."),
        "nl": .init(errorTitle: "Er ging iets mis", ok: "OK", nothingToRestore: "Er zijn geen aankopen om te herstellen voor deze Apple ID.", restored: "Je aankopen zijn hersteld.", pending: "Je aankoop wacht op goedkeuring.", gateTitle: "Vraag het een volwassene", gateQuestion: "Hoeveel is %d × %d?", cancel: "Annuleer", close: "Sluit", retry: "Probeer opnieuw", unavailable: "Deze pagina kan nu niet worden getoond.", pricesUnavailable: "Prijzen konden niet worden geladen. Controleer je verbinding en probeer het opnieuw."),
        "sv": .init(errorTitle: "Något gick fel", ok: "OK", nothingToRestore: "Det finns inga köp att återställa för detta Apple‑ID.", restored: "Dina köp har återställts.", pending: "Ditt köp väntar på godkännande.", gateTitle: "Fråga en vuxen", gateQuestion: "Vad är %d × %d?", cancel: "Avbryt", close: "Stäng", retry: "Försök igen", unavailable: "Sidan kan inte visas just nu.", pricesUnavailable: "Det gick inte att läsa in priserna. Kontrollera anslutningen och försök igen."),
        "pl": .init(errorTitle: "Coś poszło nie tak", ok: "OK", nothingToRestore: "Brak zakupów do przywrócenia dla tego Apple ID.", restored: "Twoje zakupy zostały przywrócone.", pending: "Twój zakup czeka na zatwierdzenie.", gateTitle: "Poproś dorosłego", gateQuestion: "Ile to jest %d × %d?", cancel: "Anuluj", close: "Zamknij", retry: "Spróbuj ponownie", unavailable: "Nie można teraz wyświetlić tej strony.", pricesUnavailable: "Nie udało się wczytać cen. Sprawdź połączenie i spróbuj ponownie."),
        "tr": .init(errorTitle: "Bir sorun oluştu", ok: "Tamam", nothingToRestore: "Bu Apple Kimliğinde geri yüklenecek satın alma yok.", restored: "Satın alımlarınız geri yüklendi.", pending: "Satın alımınız onay bekliyor.", gateTitle: "Bir yetişkine sor", gateQuestion: "%d × %d kaç eder?", cancel: "Vazgeç", close: "Kapat", retry: "Tekrar dene", unavailable: "Bu sayfa şu anda gösterilemiyor.", pricesUnavailable: "Fiyatlar yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin."),
        "ru": .init(errorTitle: "Что-то пошло не так", ok: "OK", nothingToRestore: "Для этого Apple ID нет покупок для восстановления.", restored: "Ваши покупки восстановлены.", pending: "Ваша покупка ожидает одобрения.", gateTitle: "Спроси взрослого", gateQuestion: "Сколько будет %d × %d?", cancel: "Отменить", close: "Закрыть", retry: "Повторить", unavailable: "Сейчас эту страницу нельзя показать.", pricesUnavailable: "Не удалось загрузить цены. Проверьте подключение и повторите попытку."),
        "ja": .init(errorTitle: "問題が発生しました", ok: "OK", nothingToRestore: "このApple Accountで復元できる購入はありません。", restored: "購入を復元しました。", pending: "購入は承認待ちです。", gateTitle: "大人の人に聞いてね", gateQuestion: "%d × %d は？", cancel: "キャンセル", close: "閉じる", retry: "再試行", unavailable: "このページは現在表示できません。", pricesUnavailable: "価格を読み込めませんでした。接続を確認して、もう一度お試しください。"),
        "ko": .init(errorTitle: "문제가 발생했습니다", ok: "확인", nothingToRestore: "이 Apple ID로 복원할 구입 항목이 없습니다.", restored: "구입 항목이 복원되었습니다.", pending: "구입이 승인을 기다리고 있습니다.", gateTitle: "어른에게 물어보세요", gateQuestion: "%d × %d는?", cancel: "취소", close: "닫기", retry: "다시 시도", unavailable: "지금은 이 페이지를 표시할 수 없습니다.", pricesUnavailable: "가격을 불러올 수 없습니다. 연결을 확인하고 다시 시도하세요."),
        "zh-hans": .init(errorTitle: "出现问题", ok: "好", nothingToRestore: "此 Apple 账户没有可恢复的购买项目。", restored: "已恢复你的购买项目。", pending: "你的购买正在等待批准。", gateTitle: "请大人帮忙", gateQuestion: "%d × %d 等于多少？", cancel: "取消", close: "关闭", retry: "重试", unavailable: "此页面暂时无法显示。", pricesUnavailable: "无法载入价格。请检查网络连接后重试。"),
        "zh-hant": .init(errorTitle: "發生問題", ok: "好", nothingToRestore: "此 Apple 帳號沒有可回復的購買項目。", restored: "已回復你的購買項目。", pending: "你的購買正在等待核准。", gateTitle: "請大人幫忙", gateQuestion: "%d × %d 等於多少？", cancel: "取消", close: "關閉", retry: "重試", unavailable: "此頁面暫時無法顯示。", pricesUnavailable: "無法載入價格。請檢查網路連線後再試一次。"),
        "ar": .init(errorTitle: "حدث خطأ ما", ok: "حسنًا", nothingToRestore: "لا توجد مشتريات لاستعادتها على حساب Apple هذا.", restored: "تمت استعادة مشترياتك.", pending: "عملية الشراء بانتظار الموافقة.", gateTitle: "اطلب من شخص بالغ", gateQuestion: "كم يساوي %d × %d؟", cancel: "إلغاء", close: "إغلاق", retry: "أعد المحاولة", unavailable: "لا يمكن عرض هذه الصفحة الآن.", pricesUnavailable: "تعذّر تحميل الأسعار. تحقّق من اتصالك وأعد المحاولة."),
    ]
}
