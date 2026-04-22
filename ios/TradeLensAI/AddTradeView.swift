import SwiftUI

struct AddTradeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: TradeListViewModel

    @State private var ticker = ""
    @State private var entryPrice = ""
    @State private var exitPrice = ""
    @State private var quantity = ""
    @State private var enteredAt = Date()
    @State private var exitedAt = Date()
    @State private var notes = ""
    @State private var setupTag = ""
    @State private var confidence = 5
    @State private var includeConfidence = false
    @State private var selectedEmotion: TradeEmotion?

    var body: some View {
        NavigationView {
            Form {
                Section("Execution") {
                    TextField("Ticker (e.g. AAPL)", text: $ticker)
                        .textInputAutocapitalization(.characters)
                    TextField("Entry Price", text: $entryPrice)
                        .keyboardType(.decimalPad)
                    TextField("Exit Price", text: $exitPrice)
                        .keyboardType(.decimalPad)
                    TextField("Quantity", text: $quantity)
                        .keyboardType(.numberPad)
                    DatePicker("Entered At", selection: $enteredAt)
                    DatePicker("Exited At", selection: $exitedAt)
                }

                Section("Context") {
                    TextField("Setup Tag", text: $setupTag)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)

                    Toggle("Include Confidence", isOn: $includeConfidence)
                    if includeConfidence {
                        Stepper("Confidence: \(confidence)", value: $confidence, in: 1...10)
                    }

                    Picker("Emotion", selection: $selectedEmotion) {
                        Text("None").tag(nil as TradeEmotion?)
                        ForEach(TradeEmotion.allCases) { emotion in
                            Text(emotion.rawValue.capitalized).tag(Optional(emotion))
                        }
                    }
                }
            }
            .navigationTitle("New Trade")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.isSubmitting ? "Saving..." : "Save") {
                        Task { await saveTrade() }
                    }
                    .disabled(viewModel.isSubmitting || !isValid)
                }
            }
        }
    }

    private var isValid: Bool {
        !ticker.trimmingCharacters(in: .whitespaces).isEmpty
            && Double(entryPrice) != nil
            && Double(exitPrice) != nil
            && Int(quantity) != nil
            && exitedAt > enteredAt
    }

    private func saveTrade() async {
        guard
            let entry = Double(entryPrice),
            let exit = Double(exitPrice),
            let qty = Int(quantity)
        else { return }

        let success = await viewModel.createTrade(
            ticker: ticker.trimmingCharacters(in: .whitespacesAndNewlines),
            entryPrice: entry,
            exitPrice: exit,
            quantity: qty,
            enteredAt: enteredAt,
            exitedAt: exitedAt,
            notes: notes,
            setupTag: setupTag,
            confidence: includeConfidence ? confidence : nil,
            emotion: selectedEmotion
        )

        if success {
            dismiss()
        }
    }
}
