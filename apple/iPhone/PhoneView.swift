import SwiftUI
import UIKit

/// One scrolling screen: the result on top, then distances, the lie,
/// the clubs in the bag and settings.
struct PhoneView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let s = store.s
        let r = store.result
        let f = store.fmt
        let t = f.t
        let digits = s.unit == .feet ? 0 : 1

        NavigationStack {
            Form {
                Section {
                    ResultCard()
                }

                Section(t.distances) {
                    NumberRow(title: t.toEdgeLong, value: $store.s.toEdgeU,
                              range: 0...s.maxU(30), step: s.unitStep,
                              unit: t.unitLabel(s.unit), digits: digits)
                    NumberRow(title: t.toPinLong, value: $store.s.edgeToPinU,
                              range: 0...s.maxU(50), step: s.unitStep,
                              unit: t.unitLabel(s.unit), digits: digits)
                    NumberRow(title: t.landOntoLong, value: $store.s.landOntoU,
                              range: 0...s.maxU(10), step: s.unitStep,
                              unit: t.unitLabel(s.unit), digits: digits)
                }

                Section(t.lie) {
                    SliderRow(title: t.stimp, value: $store.s.stimp, range: 6...14, step: 0.5,
                              text: f.num(s.stimp))
                    SliderRow(title: t.slope, value: $store.s.slope, range: -3...3, step: 0.5,
                              text: f.slope(s.slope))
                }

                Section {
                    ForEach(r.shots) { shot in
                        ClubRow(shot: shot,
                                isRec: shot.id == r.recommended?.id,
                                isShown: shot.id == r.shown?.id)
                    }
                } header: {
                    Text(t.clubsInBag)
                } footer: {
                    Text(t.clubsFooter)
                }

                Section {
                    Picker(t.language, selection: $store.s.lang) {
                        Text("Svenska").tag(Lang.sv)
                        Text("English").tag(Lang.en)
                    }
                    Picker(t.unitTitle, selection: $store.s.unit) {
                        ForEach(DistUnit.allCases, id: \.self) { u in
                            Text(t.unitName(u)).tag(u)
                        }
                    }
                    if s.unit == .paces {
                        Stepper(value: $store.s.paceCm, in: 40...150, step: 1) {
                            LabeledContent(t.pace, value: f.num(s.paceCm, 0) + "\u{00a0}cm")
                        }
                    }
                    Stepper(value: $store.s.refStimp, in: 7...12, step: 0.5) {
                        LabeledContent(t.refStimp, value: f.num(s.refStimp))
                    }
                    NavigationLink(t.bagAndNumbers) {
                        BagView()
                    }
                } header: {
                    Text(t.settings)
                } footer: {
                    Text(t.settingsFooter)
                }

                Section(t.ruleTitle) {
                    Text(t.ruleText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button(t.reset, role: .destructive) {
                        store.reset()
                    }
                }
            }
            .navigationTitle("Rule of 12")
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(t.done) {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                        to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }
}

// MARK: - Result

struct ResultCard: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let s = store.s
        let r = store.result
        let f = store.fmt
        let t = f.t

        VStack(alignment: .leading, spacing: 10) {
            if r.pinTooClose {
                Text("Pitch")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
            } else if let shot = r.shown {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(shot.club.name(s.lang))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    if r.isPicked {
                        Text(t.picked)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 8)
                    Text(verbatim: "1 : \(f.num(shot.ratio))")
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                }
                Text(verbatim: "\(t.land) \(f.dist(shot.carry)) · \(t.roll) \(f.dist(shot.roll))")
                    .font(.headline)
                ProfileBar(total: r.total, edge: s.toEdge, carry: shot.carry, height: 22)
            } else {
                Text("–")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
            }

            if let w = r.warning(f) {
                Label(w, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Rows

/// A distance: type it, or nudge it with the stepper.
struct NumberRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String
    let digits: Int

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            TextField("0", value: $value, format: .number.precision(.fractionLength(0...digits)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 56)
            Text(unit)
                .foregroundStyle(.secondary)
                .frame(minWidth: 34, alignment: .leading)
            Stepper("", value: $value, in: range, step: step)
                .labelsHidden()
        }
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            LabeledContent(title, value: text)
            Slider(value: $value, in: range, step: step)
        }
    }
}

struct ClubRow: View {
    @EnvironmentObject var store: Store
    let shot: ClubShot
    let isRec: Bool
    let isShown: Bool

    var body: some View {
        let f = store.fmt
        let t = f.t

        Button {
            store.togglePick(shot.id)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(shot.club.name(store.s.lang))
                        .font(.headline)
                    HStack(spacing: 6) {
                        Text(verbatim: "1 : \(f.num(shot.ratio))")
                            .foregroundStyle(.secondary)
                        if shot.status != .ok {
                            Text(shot.status == .short ? t.short : t.near)
                                .foregroundStyle(.orange)
                        }
                    }
                    .font(.caption)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(verbatim: "\(t.land) \(f.dist(shot.carry))")
                    Text(verbatim: "\(t.roll) \(f.dist(shot.roll))")
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
                .monospacedDigit()
                if isShown && !isRec {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(isRec ? Color.green.opacity(0.18) : nil)
    }
}

// MARK: - Bag

struct BagView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let f = store.fmt
        let t = f.t

        Form {
            Section {
                ForEach($store.s.clubs) { $club in
                    HStack {
                        Toggle(isOn: $club.inBag) {
                            Text(club.name(store.s.lang))
                        }
                        .labelsHidden()
                        Text(club.name(store.s.lang))
                            .foregroundStyle(club.inBag ? .primary : .secondary)
                        Spacer()
                        Stepper(value: $club.numberStep, in: 1...11.9, step: 0.1) {
                            Text(f.num(club.number))
                                .monospacedDigit()
                        }
                        .fixedSize()
                    }
                }
            } footer: {
                Text(t.clubNumbersHint)
            }
        }
        .navigationTitle(t.bag)
    }
}

#Preview {
    PhoneView()
        .environmentObject(Store())
}
