import Foundation

// MARK: - Settings

enum Lang: String, Codable, CaseIterable, Sendable {
    case sv, en
}

enum DistUnit: String, Codable, CaseIterable, Sendable {
    case paces, meters, feet
}

struct Club: Codable, Identifiable, Hashable, Sendable {
    /// "5i" for irons, "pw", or the loft for wedges ("50", "52" ...).
    var key: String
    /// The number used in the rule: roll per part of carry = 12 - number.
    var number: Double
    var inBag: Bool

    var id: String { key }

    /// The number rounded to one decimal, so a 0.1 stepper doesn't build up drift.
    var numberStep: Double {
        get { number }
        set { number = (newValue * 10).rounded() / 10 }
    }

    func name(_ lang: Lang) -> String {
        if key.count == 2, key.hasSuffix("i"), let n = key.first {
            return lang == .sv ? "Järn-\(n)" : "\(n)-iron"
        }
        if Int(key) != nil {
            return key + "°"
        }
        return key.uppercased()
    }

    static let defaults: [Club] = {
        let list: [(String, Double, Bool)] = [
            ("3i", 3, false), ("4i", 4, false), ("5i", 5, true), ("6i", 6, true),
            ("7i", 7, true), ("8i", 8, true), ("9i", 9, true), ("pw", 10, true),
            ("50", 10.4, true), ("52", 10.6, true), ("54", 10.8, true),
            ("56", 11, true), ("60", 11.4, true),
        ]
        return list.map { Club(key: $0.0, number: $0.1, inBag: $0.2) }
    }()
}

/// All distances are stored in metres; the unit only changes how they are shown and edited.
struct ChipSettings: Codable, Equatable, Sendable {
    var lang: Lang = .sv
    var unit: DistUnit = .paces
    var paceLength: Double = 0.9     // metres per pace
    var toEdge: Double = 3.6         // ball to edge of green
    var edgeToPin: Double = 12.6     // edge of green to pin
    var landOnto: Double = 0.9       // how far onto the green to land
    var stimp: Double = 10
    var refStimp: Double = 10        // green speed the rule is calibrated for
    var slope: Double = 0            // percent, positive is uphill
    var clubs: [Club] = Club.defaults

    init() {}

    // Missing keys fall back to the defaults, so settings saved by an older
    // version still load after a field is added.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = ChipSettings()
        lang = try c.decodeIfPresent(Lang.self, forKey: .lang) ?? d.lang
        unit = try c.decodeIfPresent(DistUnit.self, forKey: .unit) ?? d.unit
        paceLength = try c.decodeIfPresent(Double.self, forKey: .paceLength) ?? d.paceLength
        toEdge = try c.decodeIfPresent(Double.self, forKey: .toEdge) ?? d.toEdge
        edgeToPin = try c.decodeIfPresent(Double.self, forKey: .edgeToPin) ?? d.edgeToPin
        landOnto = try c.decodeIfPresent(Double.self, forKey: .landOnto) ?? d.landOnto
        stimp = try c.decodeIfPresent(Double.self, forKey: .stimp) ?? d.stimp
        refStimp = try c.decodeIfPresent(Double.self, forKey: .refStimp) ?? d.refStimp
        slope = try c.decodeIfPresent(Double.self, forKey: .slope) ?? d.slope
        clubs = try c.decodeIfPresent([Club].self, forKey: .clubs) ?? d.clubs
    }

    var metersPerUnit: Double {
        switch unit {
        case .paces: return paceLength
        case .meters: return 1
        case .feet: return 0.3048
        }
    }

    var unitStep: Double { unit == .feet ? 1 : 0.5 }

    private func snap(_ v: Double) -> Double {
        max(0, (v / unitStep).rounded() * unitStep)
    }

    // Distances in the chosen unit, snapped to the unit's step. Used as crown bindings.
    var toEdgeU: Double {
        get { toEdge / metersPerUnit }
        set { toEdge = snap(newValue) * metersPerUnit }
    }
    var edgeToPinU: Double {
        get { edgeToPin / metersPerUnit }
        set { edgeToPin = snap(newValue) * metersPerUnit }
    }
    var landOntoU: Double {
        get { landOnto / metersPerUnit }
        set { landOnto = snap(newValue) * metersPerUnit }
    }

    /// Pace length in cm. When distances are entered in paces, changing it keeps the pace counts.
    var paceCm: Double {
        get { (paceLength * 100).rounded() }
        set {
            let np = min(max(newValue, 40), 150) / 100
            if unit == .paces {
                let k = np / paceLength
                toEdge *= k
                edgeToPin *= k
                landOnto *= k
            }
            paceLength = np
        }
    }

    /// Upper bound for a crown control, given a distance in metres.
    func maxU(_ meters: Double) -> Double {
        (meters / metersPerUnit).rounded(.up)
    }
}

// MARK: - The rule

enum ShotStatus: Sendable {
    case ok, nearEdge, short
}

struct ClubShot: Identifiable, Sendable {
    let club: Club
    let ruleRatio: Double   // 12 - number
    let ratio: Double       // adjusted for green speed and slope
    let carry: Double       // metres from the ball to the landing spot
    let roll: Double
    let status: ShotStatus
    var id: String { club.key }
}

struct ChipResult: Sendable {
    let total: Double
    let plannedCarry: Double
    let factor: Double
    let neededRatio: Double
    let baseRatio: Double
    let neededNumber: Double
    let shots: [ClubShot]          // clubs in the bag only
    let recommended: ClubShot?
    let shown: ClubShot?           // the picked club, or the recommended one
    let pinTooClose: Bool
    let slopeCapped: Bool

    var isPicked: Bool {
        guard let shown else { return false }
        return shown.id != recommended?.id
    }

    func warning(_ f: Fmt) -> String? {
        let t = f.t
        if pinTooClose { return t.wPitch }
        guard let shown else { return t.wEmpty }
        var parts: [String] = []
        let numbers = shots.map { $0.club.number }
        let d = shown.carry - plannedCarry
        let big = abs(d) >= 0.3
        if !isPicked, let hi = numbers.max(), neededNumber > hi, big {
            parts.append(t.wHigh(shown.club.name(f.s.lang), f.dist(-d)) + (shown.status == .short ? t.wShortPitch : ""))
        } else if !isPicked, let lo = numbers.min(), neededNumber < lo, big {
            parts.append(t.wLow(shown.club.name(f.s.lang), f.dist(d)))
        } else if shown.status == .short {
            parts.append(t.wShort)
        }
        if slopeCapped { parts.append(t.wCap) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}

enum Rule12 {
    /// Ball speed off the Stimpmeter ramp, m/s.
    static let v0 = 1.83
    static let g = 9.81

    static func compute(_ s: ChipSettings, picked: String?) -> ChipResult {
        let total = s.toEdge + s.edgeToPin
        let planned = max(s.toEdge + s.landOnto, 0.01)

        // Roll scales with how hard the green slows the ball:
        // a = v0^2 / (2 * stimp) + g * slope. The factor compares it to a flat green at the reference stimp.
        let ft = 0.3048
        let aRef = v0 * v0 / (2 * s.refStimp * ft)
        var a = v0 * v0 / (2 * s.stimp * ft) + g * s.slope / 100
        let capped = a < aRef * 0.2
        if capped { a = aRef * 0.2 }
        let factor = aRef / a

        let needed = max(total - planned, 0) / planned
        let base = needed / factor
        let nReq = 12 - base

        let shots: [ClubShot] = s.clubs.filter { $0.inBag }.map { c in
            let r = max(12 - c.number, 0)
            let re = r * factor
            let carry = total / (1 + re)
            let status: ShotStatus
            if carry < s.toEdge - 1e-6 {
                status = .short
            } else if carry < s.toEdge + s.landOnto * 0.5 {
                status = .nearEdge
            } else {
                status = .ok
            }
            return ClubShot(club: c, ruleRatio: r, ratio: re, carry: carry, roll: total - carry, status: status)
        }

        var pool = shots.filter { $0.status != .short }
        if pool.isEmpty { pool = shots }
        let rec = pool.min { abs($0.club.number - nReq) < abs($1.club.number - nReq) }
        let pickedShot = picked.flatMap { p in shots.first { $0.id == p } }

        return ChipResult(
            total: total, plannedCarry: planned, factor: factor,
            neededRatio: needed, baseRatio: base, neededNumber: nReq,
            shots: shots, recommended: rec, shown: pickedShot ?? rec,
            pinTooClose: s.landOnto >= s.edgeToPin, slopeCapped: capped
        )
    }
}

// MARK: - Formatting and text

struct Fmt {
    let s: ChipSettings
    var t: Strings { Strings(lang: s.lang) }

    func num(_ v: Double, _ digits: Int = 1) -> String {
        let locale = Locale(identifier: s.lang == .sv ? "sv_SE" : "en_GB")
        return v.formatted(.number.precision(.fractionLength(0...digits)).locale(locale))
    }

    /// A value already in the display unit.
    func unitValue(_ v: Double) -> String {
        num(v, s.unit == .feet ? 0 : 1)
    }

    /// A distance in metres, shown in the display unit with its label.
    func dist(_ meters: Double) -> String {
        unitValue(meters / s.metersPerUnit) + "\u{00a0}" + t.unitLabel(s.unit)
    }

    func slope(_ v: Double) -> String {
        if v == 0 { return t.flat }
        return (v > 0 ? "+" : "−") + num(abs(v)) + "\u{00a0}%"
    }
}

struct Strings {
    let lang: Lang

    private func t(_ sv: String, _ en: String) -> String { lang == .sv ? sv : en }

    var toEdge: String { t("Till kant", "To edge") }
    var toPin: String { t("Till flagga", "To pin") }
    var land: String { t("Landa", "Land") }
    var roll: String { t("rull", "roll") }
    var picked: String { t("valt", "chosen") }
    var ratio: String { t("Kvot", "Ratio") }
    var lie: String { t("Läget", "The lie") }
    var landOnto: String { t("Landa in", "Land onto") }
    var stimp: String { "Stimp" }
    var slope: String { t("Lutning", "Slope") }
    var slopeHint: String { t("Plus är uppför. Vrid kronan på markerad rad.", "Plus is uphill. Turn the crown on the selected row.") }
    var flat: String { t("plant", "flat") }
    var clubs: String { t("Klubbor", "Clubs") }
    var clubsHeader: String { t("Landa · rull", "Land · roll") }
    var short: String { t("kort", "short") }
    var near: String { t("nära kant", "near edge") }
    var settings: String { t("Inställningar", "Settings") }
    var language: String { t("Språk", "Language") }
    var unitTitle: String { t("Enhet", "Units") }
    var pace: String { t("Steglängd", "Pace length") }
    var refStimp: String { t("Regelns stimp", "Rule’s stimp") }
    var bag: String { t("Min bag", "My bag") }
    var clubNumbers: String { t("Klubbnummer", "Club numbers") }
    var clubNumbersHint: String { t("12 − nummer = rull per del flyg. PW = 10, 56° = 11.", "12 − number = roll per part of carry. PW = 10, 56° = 11.") }
    var reset: String { t("Återställ allt", "Reset everything") }

    // iPhone
    var distances: String { t("Avstånd", "Distances") }
    var toEdgeLong: String { t("Boll till greenkant", "Ball to edge of green") }
    var toPinLong: String { t("Greenkant till flagga", "Edge of green to pin") }
    var landOntoLong: String { t("Landa in på greenen", "Land onto the green") }
    var done: String { t("Klar", "Done") }
    var clubsInBag: String { t("Klubborna i bagen", "Clubs in the bag") }
    var clubsFooter: String { t("Tryck på en klubba för att visa den. Grönt är rekommendationen.", "Tap a club to show it. Green is the recommendation.") }
    var bagAndNumbers: String { t("Min bag och klubbnummer", "My bag and club numbers") }
    var settingsFooter: String { t("Inställningarna synkas med klockan.", "Settings sync with the watch.") }
    var ruleTitle: String { t("Regeln", "The rule") }
    var ruleText: String {
        t("Ta 12 minus klubbans nummer. Svaret är antalet delar rull för varje del flyg. Med järn-8 blir det 12 − 8 = 4: en del flyg, fyra delar rull. Stimp och lutning justerar rullen: snabbare green eller nedförslut ger längre rull.",
          "Take 12 minus the club number. The answer is the parts of roll for each part of carry. With an 8-iron it is 12 − 8 = 4: one part carry, four parts roll. Stimp and slope adjust the roll: faster greens or a downhill slope give more roll.")
    }

    func unitName(_ u: DistUnit) -> String {
        switch u {
        case .paces: return t("Steg", "Paces")
        case .meters: return t("Meter", "Metres")
        case .feet: return t("Fot", "Feet")
        }
    }

    func unitLabel(_ u: DistUnit) -> String {
        switch u {
        case .paces: return t("steg", "paces")
        case .meters: return "m"
        case .feet: return "ft"
        }
    }

    var wPitch: String { t("Flaggan står före landningspunkten. Pitcha eller lobba.", "The pin is short of the landing spot. Pitch or lob it.") }
    var wEmpty: String { t("Bagen är tom. Lägg i klubbor under Inställningar.", "Your bag is empty. Add clubs in Settings.") }
    func wHigh(_ c: String, _ d: String) -> String {
        t("Ingen klubba i bagen stannar så snabbt. \(c) landar \(d) kortare.", "No club in your bag stops that quickly. The \(c) lands \(d) shorter.")
    }
    func wLow(_ c: String, _ d: String) -> String {
        t("Ingen klubba i bagen rullar så långt. \(c) landar \(d) längre in.", "No club in your bag rolls that far. The \(c) lands \(d) further on.")
    }
    var wShortPitch: String { t(" Den landar före greenen; pitcha.", " It lands short of the green; pitch it.") }
    var wShort: String { t("Landar före greenen med den här klubban.", "Lands short of the green with this club.") }
    var wCap: String { t("Nedförslutet är brantare än modellen hanterar.", "The downslope is steeper than the model handles.") }
}
