import Foundation

/// A country the user can pick, mapped to the Apple Music storefront used to search it.
struct MusicCountry: Identifiable, Hashable {
    let name: String
    let storefront: String

    var id: String { storefront }

    /// Flag emoji built from the two-letter country code (regional indicator symbols).
    var flag: String {
        storefront.uppercased().unicodeScalars
            .compactMap { UnicodeScalar(127397 + $0.value) }
            .map { String($0) }
            .joined()
    }

    var label: String { "\(flag) \(name)" }

    /// Apple Music storefronts, sorted by country name.
    static let all: [MusicCountry] = [
        ("Albania", "al"), ("Algeria", "dz"), ("Angola", "ao"), ("Argentina", "ar"),
        ("Armenia", "am"), ("Australia", "au"), ("Austria", "at"), ("Azerbaijan", "az"),
        ("Bahrain", "bh"), ("Bangladesh", "bd"), ("Barbados", "bb"), ("Belarus", "by"),
        ("Belgium", "be"), ("Belize", "bz"), ("Benin", "bj"), ("Bolivia", "bo"),
        ("Bosnia and Herzegovina", "ba"), ("Botswana", "bw"), ("Brazil", "br"),
        ("Brunei", "bn"), ("Bulgaria", "bg"), ("Burkina Faso", "bf"), ("Cambodia", "kh"),
        ("Cameroon", "cm"), ("Canada", "ca"), ("Cape Verde", "cv"), ("Chad", "td"),
        ("Chile", "cl"), ("China", "cn"), ("Colombia", "co"), ("Costa Rica", "cr"),
        ("Croatia", "hr"), ("Cyprus", "cy"), ("Czech Republic", "cz"), ("Denmark", "dk"),
        ("Dominican Republic", "do"), ("Ecuador", "ec"), ("Egypt", "eg"),
        ("El Salvador", "sv"), ("Estonia", "ee"), ("Eswatini", "sz"), ("Fiji", "fj"),
        ("Finland", "fi"), ("France", "fr"), ("Gabon", "ga"), ("Gambia", "gm"),
        ("Georgia", "ge"), ("Germany", "de"), ("Ghana", "gh"), ("Greece", "gr"),
        ("Guatemala", "gt"), ("Guinea-Bissau", "gw"), ("Guyana", "gy"),
        ("Honduras", "hn"), ("Hong Kong", "hk"), ("Hungary", "hu"), ("Iceland", "is"),
        ("India", "in"), ("Indonesia", "id"), ("Iraq", "iq"), ("Ireland", "ie"),
        ("Israel", "il"), ("Italy", "it"), ("Jamaica", "jm"), ("Japan", "jp"),
        ("Jordan", "jo"), ("Kazakhstan", "kz"), ("Kenya", "ke"), ("Kuwait", "kw"),
        ("Kyrgyzstan", "kg"), ("Laos", "la"), ("Latvia", "lv"), ("Lebanon", "lb"),
        ("Liberia", "lr"), ("Libya", "ly"), ("Lithuania", "lt"), ("Luxembourg", "lu"),
        ("Macao", "mo"), ("Madagascar", "mg"), ("Malawi", "mw"), ("Malaysia", "my"),
        ("Maldives", "mv"), ("Mali", "ml"), ("Malta", "mt"), ("Mauritania", "mr"),
        ("Mauritius", "mu"), ("Mexico", "mx"), ("Moldova", "md"), ("Mongolia", "mn"),
        ("Montenegro", "me"), ("Morocco", "ma"), ("Mozambique", "mz"), ("Myanmar", "mm"),
        ("Namibia", "na"), ("Nepal", "np"), ("Netherlands", "nl"), ("New Zealand", "nz"),
        ("Nicaragua", "ni"), ("Niger", "ne"), ("Nigeria", "ng"), ("North Macedonia", "mk"),
        ("Norway", "no"), ("Oman", "om"), ("Pakistan", "pk"), ("Panama", "pa"),
        ("Papua New Guinea", "pg"), ("Paraguay", "py"), ("Peru", "pe"),
        ("Philippines", "ph"), ("Poland", "pl"), ("Portugal", "pt"), ("Qatar", "qa"),
        ("Romania", "ro"), ("Russia", "ru"), ("Rwanda", "rw"), ("Saudi Arabia", "sa"),
        ("Senegal", "sn"), ("Serbia", "rs"), ("Seychelles", "sc"), ("Sierra Leone", "sl"),
        ("Singapore", "sg"), ("Slovakia", "sk"), ("Slovenia", "si"), ("South Africa", "za"),
        ("South Korea", "kr"), ("Spain", "es"), ("Sri Lanka", "lk"), ("Suriname", "sr"),
        ("Sweden", "se"), ("Switzerland", "ch"), ("Taiwan", "tw"), ("Tajikistan", "tj"),
        ("Tanzania", "tz"), ("Thailand", "th"), ("Trinidad and Tobago", "tt"),
        ("Tunisia", "tn"), ("Turkey", "tr"), ("Turkmenistan", "tm"), ("Uganda", "ug"),
        ("Ukraine", "ua"), ("United Arab Emirates", "ae"), ("United Kingdom", "gb"),
        ("United States", "us"), ("Uruguay", "uy"), ("Uzbekistan", "uz"),
        ("Venezuela", "ve"), ("Vietnam", "vn"), ("Yemen", "ye"), ("Zambia", "zm"),
        ("Zimbabwe", "zw")
    ].map { MusicCountry(name: $0.0, storefront: $0.1) }
}
