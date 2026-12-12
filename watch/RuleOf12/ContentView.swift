import SwiftUI

/// Four pages, swiped vertically or paged with the Digital Crown:
/// the shot, the lie, the club list and settings.
struct ContentView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            TabView(selection: $store.page) {
                ShotPage().tag(0)
                LiePage().tag(1)
                ClubsPage().tag(2)
                SettingsPage().tag(3)
            }
            .tabViewStyle(.verticalPage)
        }
        .tint(.green)
    }
}

// MARK: - Shot

struct ShotPage: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let s = store.s
        let r = store.result
        let f = store.fmt
        let t = f.t

        VStack(spacing: 5) {
            if r.pinTooClose {
                Text("Pitch")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
            } else if let shot = r.shown {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(shot.club.name(s.lang))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    if r.isPicked {
                        Text(t.picked)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Text(verbatim: "\(t.land) \(f.dist(shot.carry)) · \(t.roll) \(f.dist(shot.roll))")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                ProfileBar(total: r.total, edge: s.toEdge, carry: shot.carry)
                    .padding(.horizontal, 4)
            } else {
                Text("–")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
            }

            if let w = r.warning(f) {
                Text(w)
                    .font(.caption2)
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                CrownControl(
                    title: t.toEdge,
                    value: $store.s.toEdgeU,
                    range: 0...s.maxU(30),
                    step: s.unitStep,
                    text: { f.unitValue($0) },
                    unit: t.unitLabel(s.unit)
                )
                CrownControl(
                    title: t.toPin,
                    value: $store.s.edgeToPinU,
                    range: 0...s.maxU(50),
                    step: s.unitStep,
                    text: { f.unitValue($0) },
                    unit: t.unitLabel(s.unit)
                )
            }
        }
        .navigationTitle("Rule of 12")
    }
}

/// The shot seen from above as a strip: fringe, green, landing ring and flag.
struct ProfileBar: View {
    let total: Double
    let edge: Double
    let carry: Double

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let span = max(total, 0.01)
            let edgeX = CGFloat(min(max(edge / span, 0), 1)) * w
            let landX = CGFloat(min(max(carry / span, 0), 1)) * w

            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color(red: 0.18, green: 0.42, blue: 0.2))
                        .frame(width: edgeX)
                    Rectangle()
                        .fill(Color(red: 0.37, green: 0.70, blue: 0.35))
                }
                .clipShape(Capsule())

                Circle()
                    .strokeBorder(Color.red, lineWidth: 2)
                    .frame(width: 10, height: 10)
                    .offset(x: landX - 5)

                Rectangle()
                    .fill(Color.white)
                    .frame(width: 2, height: 16)
                    .offset(x: w - 2)
            }
            .frame(height: 16)
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}

// MARK: - Lie

struct LiePage: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let s = store.s
        let f = store.fmt
        let t = f.t

        ScrollView {
        VStack(spacing: 6) {
            CrownControl(
                title: t.landOnto,
                value: $store.s.landOntoU,
                range: 0...s.maxU(10),
                step: s.unitStep,
                text: { f.unitValue($0) + "\u{00a0}" + t.unitLabel(s.unit) },
                tile: false
            )
            CrownControl(
                title: t.stimp,
                value: $store.s.stimp,
                range: 6...14,
                step: 0.5,
                text: { f.num($0) },
                tile: false
            )
            CrownControl(
                title: t.slope,
                value: $store.s.slope,
                range: -3...3,
                step: 0.5,
                text: { f.slope($0) },
                tile: false
            )
            Text(t.slopeHint)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
        }
        }
        .navigationTitle(t.lie)
    }
}

// MARK: - Clubs

struct ClubsPage: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let r = store.result
        let f = store.fmt
        let t = f.t

        List {
            Section(t.clubsHeader) {
                ForEach(r.shots) { shot in
                    let isRec = shot.id == r.recommended?.id
                    let isShown = shot.id == r.shown?.id
                    Button {
                        store.togglePick(shot.id)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(shot.club.name(store.s.lang))
                                    .font(.headline)
                                Text(verbatim: "1 : \(f.num(shot.ratio))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                if shot.status != .ok {
                                    Text(shot.status == .short ? t.short : t.near)
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                }
                            }
                            Spacer(minLength: 4)
                            VStack(alignment: .trailing, spacing: 0) {
                                Text(f.dist(shot.carry))
                                Text(f.dist(shot.roll))
                                    .foregroundStyle(.secondary)
                            }
                            .font(.caption)
                            .monospacedDigit()
                        }
                    }
                    .listRowBackground(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(isRec ? Color.green.opacity(0.35) : Color.white.opacity(isShown ? 0.2 : 0.08))
                    )
                }
            }
        }
        .navigationTitle(t.clubs)
    }
}

// MARK: - Settings

struct SettingsPage: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let s = store.s
        let f = store.fmt
        let t = f.t

        List {
            Picker(t.language, selection: $store.s.lang) {
                Text("Svenska").tag(Lang.sv)
                Text("English").tag(Lang.en)
            }
            .pickerStyle(.navigationLink)

            Picker(t.unitTitle, selection: $store.s.unit) {
                ForEach(DistUnit.allCases, id: \.self) { u in
                    Text(t.unitName(u)).tag(u)
                }
            }
            .pickerStyle(.navigationLink)

            if s.unit == .paces {
                Stepper(value: $store.s.paceCm, in: 40...150, step: 1) {
                    StepperLabel(title: t.pace, value: f.num(s.paceCm, 0) + "\u{00a0}cm")
                }
            }

            Stepper(value: $store.s.refStimp, in: 7...12, step: 0.5) {
                StepperLabel(title: t.refStimp, value: f.num(s.refStimp))
            }

            Section(t.bag) {
                ForEach($store.s.clubs) { $club in
                    Toggle(club.name(s.lang), isOn: $club.inBag)
                }
            }

            NavigationLink(t.clubNumbers) {
                ClubNumbersView()
            }

            Button(t.reset, role: .destructive) {
                store.reset()
            }
        }
        .navigationTitle(t.settings)
    }
}

struct ClubNumbersView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let f = store.fmt
        let t = f.t

        List {
            Text(t.clubNumbersHint)
                .font(.caption2)
                .foregroundStyle(.secondary)
            ForEach($store.s.clubs) { $club in
                Stepper(value: $club.numberStep, in: 1...11.9, step: 0.1) {
                    StepperLabel(title: club.name(store.s.lang), value: f.num(club.number))
                }
            }
        }
        .navigationTitle(t.clubNumbers)
    }
}

struct StepperLabel: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .monospacedDigit()
        }
    }
}

// MARK: - Crown control

/// A value the player selects with a tap and changes with the Digital Crown.
struct CrownControl: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let text: (Double) -> String
    var unit: String? = nil
    /// Tile: title above the value. Row: title left, value right.
    var tile = true

    @FocusState private var focused: Bool

    var body: some View {
        content
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(focused ? 0.16 : 0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(focused ? Color.green : Color.clear, lineWidth: 2)
            )
            .focusable(true)
            .focused($focused)
            .digitalCrownRotation(
                $value,
                from: range.lowerBound,
                through: range.upperBound,
                by: step,
                sensitivity: .low,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .onTapGesture { focused.toggle() }
            .onDisappear { focused = false }
    }

    @ViewBuilder
    private var content: some View {
        if tile {
            VStack(spacing: 0) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(text(value))
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                    if let unit {
                        Text(unit)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
        } else {
            HStack {
                Text(title)
                    .font(.footnote)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Text(text(value))
                    .font(.headline)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(Store())
}
