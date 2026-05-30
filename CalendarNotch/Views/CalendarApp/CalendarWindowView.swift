import SwiftUI

struct CalendarWindowView: View {
    @ObservedObject var viewModel: CalendarViewModel

    var body: some View {
        ZStack {
            DesignTokens.background.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                divider
                mainContent
            }

            if viewModel.showingEventEditor, let event = viewModel.editingEvent {
                EventEditorView(
                    event: event,
                    onSave: viewModel.saveEvent,
                    onDelete: viewModel.deleteEvent,
                    onCancel: {
                        viewModel.showingEventEditor = false
                        viewModel.editingEvent = nil
                    }
                )
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .background(KeyboardShortcutHandler(viewModel: viewModel))
    }

    private var headerBar: some View {
        HStack {
            Text("CALENDAR")
                .font(DesignTokens.mono(14))
                .foregroundStyle(DesignTokens.textSecondary)
                .tracking(4)

            Spacer()

            HStack(spacing: 16) {
                Button("[ PREV ]") { viewModel.previousPeriod() }
                    .buttonStyle(TechnicalButtonStyle())
                Button("[ TODAY ]") { viewModel.goToToday() }
                    .buttonStyle(TechnicalButtonStyle())
                Button("[ NEXT ]") { viewModel.nextPeriod() }
                    .buttonStyle(TechnicalButtonStyle())
                Button("[ NEW ]") { viewModel.createNewEvent() }
                    .buttonStyle(TechnicalButtonStyle(accent: true))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }

    private var divider: some View {
        Rectangle()
            .fill(DesignTokens.border)
            .frame(height: 1)
    }

    private var mainContent: some View {
        HStack(spacing: 0) {
            CalendarSidebarView(viewModel: viewModel)
                .frame(width: 200)

            Rectangle()
                .fill(DesignTokens.border)
                .frame(width: 1)

            Group {
                switch viewModel.viewMode {
                case .day: DayView(viewModel: viewModel)
                case .week: WeekView(viewModel: viewModel)
                case .month: MonthView(viewModel: viewModel)
                case .year: YearView(viewModel: viewModel)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct TechnicalButtonStyle: ButtonStyle {
    var accent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.mono(11))
            .foregroundStyle(accent ? DesignTokens.accent : DesignTokens.textSecondary)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct KeyboardShortcutHandler: NSViewRepresentable {
    @ObservedObject var viewModel: CalendarViewModel

    func makeNSView(context: Context) -> KeyboardNSView {
        let view = KeyboardNSView()
        view.viewModel = viewModel
        DispatchQueue.main.async {
            view.window?.makeFirstResponder(view)
        }
        return view
    }

    func updateNSView(_ nsView: KeyboardNSView, context: Context) {
        nsView.viewModel = viewModel
    }
}

final class KeyboardNSView: NSView {
    weak var viewModel: CalendarViewModel?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        guard let viewModel else {
            super.keyDown(with: event)
            return
        }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        if event.charactersIgnoringModifiers == "n" && flags.isEmpty {
            viewModel.createNewEvent()
            return
        }

        if flags.contains(.command) {
            switch event.charactersIgnoringModifiers {
            case "1": viewModel.viewMode = .day
            case "2": viewModel.viewMode = .week
            case "3": viewModel.viewMode = .month
            case "4": viewModel.viewMode = .year
            default: break
            }
            return
        }

        if event.keyCode == 49 {
            viewModel.goToToday()
            return
        }

        super.keyDown(with: event)
    }
}
