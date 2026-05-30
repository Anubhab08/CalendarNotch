import SwiftUI

struct EventEditorView: View {
    @State var event: CalendarEvent
    let onSave: (CalendarEvent) -> Void
    let onDelete: (CalendarEvent) -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(alignment: .leading, spacing: 20) {
                Text("NEW EVENT")
                    .font(DesignTokens.mono(12))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .tracking(3)

                formField("TITLE", text: $event.title)
                formDateField("DATE", date: $event.startDate)
                formTimeRange
                formField("LOCATION", text: $event.location)
                formField("NOTES", text: $event.notes, multiline: true)
                recurrencePicker

                HStack {
                    if !event.title.isEmpty {
                        Button("[ DELETE ]") { onDelete(event) }
                            .buttonStyle(TechnicalButtonStyle())
                    }
                    Spacer()
                    Button("[ CANCEL ]") { onCancel() }
                        .buttonStyle(TechnicalButtonStyle())
                    Button("[ SAVE ]") { onSave(event) }
                        .buttonStyle(TechnicalButtonStyle(accent: true))
                }
            }
            .padding(32)
            .frame(width: 420)
            .background(DesignTokens.surface)
            .overlay(Rectangle().stroke(DesignTokens.border, lineWidth: 1))
        }
    }

    private var formTimeRange: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("START")
                    .font(DesignTokens.mono(9))
                    .foregroundStyle(DesignTokens.textSecondary)
                DatePicker("", selection: $event.startDate, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .datePickerStyle(.field)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("END")
                    .font(DesignTokens.mono(9))
                    .foregroundStyle(DesignTokens.textSecondary)
                DatePicker("", selection: $event.endDate, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .datePickerStyle(.field)
            }
        }
    }

    private var recurrencePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("RECURRING")
                .font(DesignTokens.mono(9))
                .foregroundStyle(DesignTokens.textSecondary)
            Picker("", selection: $event.recurrence.frequency) {
                ForEach(RecurrenceFrequency.allCases) { freq in
                    Text(freq.label.uppercased()).tag(freq)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
    }

    private func formField(_ label: String, text: Binding<String>, multiline: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(DesignTokens.mono(9))
                .foregroundStyle(DesignTokens.textSecondary)
            if multiline {
                TextEditor(text: text)
                    .font(DesignTokens.mono(12))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(height: 80)
                    .padding(8)
                    .background(DesignTokens.background)
                    .overlay(Rectangle().stroke(DesignTokens.border, lineWidth: 1))
            } else {
                TextField("", text: text)
                    .textFieldStyle(.plain)
                    .font(DesignTokens.mono(12))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .padding(8)
                    .background(DesignTokens.background)
                    .overlay(Rectangle().stroke(DesignTokens.border, lineWidth: 1))
            }
        }
    }

    private func formDateField(_ label: String, date: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(DesignTokens.mono(9))
                .foregroundStyle(DesignTokens.textSecondary)
            DatePicker("", selection: date, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(.field)
        }
    }
}
