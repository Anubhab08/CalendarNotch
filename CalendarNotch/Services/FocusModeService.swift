import Combine
import Foundation

@MainActor
final class FocusModeService: ObservableObject {
    static let shared = FocusModeService()

    static let durationOptions = [15, 30, 45]

    @Published private(set) var isEnabled = false
    @Published private(set) var isCompleted = false
    @Published private(set) var selectedDurationMinutes = 30
    @Published private(set) var endDate: Date?
    @Published private(set) var tick = Date()

    private var pollTimer: Timer?
    private var completionDismissTask: DispatchWorkItem?

    private static let completionDismissDelay: TimeInterval = 5

    private enum StorageKey {
        static let isEnabled = "focus.isEnabled"
        static let endDate = "focus.endDate"
        static let durationMinutes = "focus.durationMinutes"
    }

    var isRunning: Bool {
        isEnabled && remainingSeconds > 0
    }

    var remainingSeconds: Int {
        guard let endDate else { return 0 }
        return max(0, Int(ceil(endDate.timeIntervalSince(tick))))
    }

    var remainingMinutes: Int {
        guard remainingSeconds > 0 else { return 0 }
        return Int(ceil(Double(remainingSeconds) / 60.0))
    }

    var formattedCountdown: String {
        let total = remainingSeconds
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private init() {
        restorePersistedState()
    }

    func startMonitoring() {
        refreshTick()
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshTick()
            }
        }
    }

    func stopMonitoring() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    func toggleFocus() {
        if isEnabled {
            stop()
        } else {
            start()
        }
    }

    func setDuration(_ minutes: Int) {
        guard !isRunning, !isCompleted, FocusModeService.durationOptions.contains(minutes) else { return }
        selectedDurationMinutes = minutes
        persistState()
    }

    func start() {
        completionDismissTask?.cancel()
        completionDismissTask = nil
        isCompleted = false
        isEnabled = true
        endDate = Date().addingTimeInterval(TimeInterval(selectedDurationMinutes * 60))
        persistState()
        refreshTick()
    }

    func stop() {
        completionDismissTask?.cancel()
        completionDismissTask = nil
        isCompleted = false
        isEnabled = false
        endDate = nil
        persistState()
        refreshTick()
    }

    private func refreshTick() {
        tick = Date()

        guard isEnabled, !isCompleted, let endDate else { return }

        if endDate <= tick {
            completeSession()
        }
    }

    private func completeSession() {
        guard !isCompleted else { return }

        isCompleted = true
        NotificationService.shared.notifyFocusComplete()

        let task = DispatchWorkItem { [weak self] in
            self?.stop()
        }
        completionDismissTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.completionDismissDelay, execute: task)
    }

    private func restorePersistedState() {
        let defaults = UserDefaults.standard
        selectedDurationMinutes = defaults.integer(forKey: StorageKey.durationMinutes)
        if selectedDurationMinutes == 0 || !FocusModeService.durationOptions.contains(selectedDurationMinutes) {
            selectedDurationMinutes = 30
        }

        guard defaults.bool(forKey: StorageKey.isEnabled),
              let savedEnd = defaults.object(forKey: StorageKey.endDate) as? Date else {
            isEnabled = false
            endDate = nil
            return
        }

        if savedEnd <= Date() {
            defaults.removeObject(forKey: StorageKey.isEnabled)
            defaults.removeObject(forKey: StorageKey.endDate)
            isEnabled = false
            endDate = nil
            return
        }

        isEnabled = true
        endDate = savedEnd
    }

    private func persistState() {
        let defaults = UserDefaults.standard
        defaults.set(isEnabled, forKey: StorageKey.isEnabled)
        defaults.set(selectedDurationMinutes, forKey: StorageKey.durationMinutes)
        if let endDate {
            defaults.set(endDate, forKey: StorageKey.endDate)
        } else {
            defaults.removeObject(forKey: StorageKey.endDate)
        }
    }
}
