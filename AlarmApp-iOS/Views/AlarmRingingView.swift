import SwiftUI
import SwiftData
import AlarmAppCore

struct AlarmRingingView: View {
    let session: RingingSession
    var onFinished: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showsMore = false
    @State private var isBusy = false
    @State private var errorMessage: String?
    @State private var confirmPulse = false
    @State private var ringingPlayer = ContinuousRingingPlayer()

    var body: some View {
        NavigationStack {
            ZStack {
                AlarmColors.ringingBackground.ignoresSafeArea()

                VStack(spacing: 28) {
                    Spacer(minLength: 24)

                    VStack(spacing: 8) {
                        AlarmTimeText(session.timeText, style: .ringing)
                            .foregroundStyle(AlarmColors.ringingForeground)
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)

                        Text(session.title)
                            .font(.title3.weight(.medium))
                            .foregroundStyle(AlarmColors.ringingForeground.opacity(0.85))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)

                    Spacer()

                    if showsMore {
                        moreActions
                            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    } else {
                        primaryActions
                            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    }

                    Button("action.cancel") {
                        ringingPlayer.stop()
                        onFinished()
                    }
                    .font(.body.weight(.medium))
                    .foregroundStyle(AlarmColors.ringingForeground.opacity(0.7))
                    .disabled(isBusy)
                    .padding(.bottom, 12)
                }
                .padding(.horizontal, 24)
                .animation(
                    reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.32, dampingFraction: 1),
                    value: showsMore
                )
            }
            .toolbar {
                if showsMore {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("ringing.back") {
                            showsMore = false
                        }
                        .foregroundStyle(AlarmColors.warn)
                        .disabled(isBusy)
                    }
                }
            }
            .alert("error.generic_title", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("action.done", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .sensoryFeedback(.success, trigger: confirmPulse)
            .interactiveDismissDisabled(isBusy)
        }
        .onAppear {
            ringingPlayer.start(soundId: session.soundId, volume: session.soundVolume)
        }
        .onDisappear {
            ringingPlayer.stop()
        }
    }

    private var primaryActions: some View {
        VStack(spacing: 12) {
            ringingButton(
                titleKey: "ringing.dismiss",
                systemImage: "stop.circle.fill",
                tint: AlarmColors.ringingForeground,
                foreground: AlarmColors.ringingBackground
            ) {
                await perform(.dismiss)
            }

            if session.snoozeEnabled {
                ringingButton(
                    titleKey: "ringing.snooze",
                    systemImage: "zzz",
                    tint: AlarmColors.warn,
                    foreground: AlarmColors.ringingForeground
                ) {
                    await perform(.snooze)
                }
            }

            ringingButton(
                titleKey: "ringing.more",
                systemImage: "ellipsis.circle.fill",
                tint: AlarmColors.ringingSecondaryFill,
                foreground: AlarmColors.ringingForeground
            ) {
                showsMore = true
            }
        }
    }

    private var moreActions: some View {
        VStack(spacing: 12) {
            if session.groupId != nil {
                ringingButton(
                    titleKey: "ringing.group_today",
                    systemImage: "rectangle.3.group.fill",
                    tint: AlarmColors.ringingSecondaryFill,
                    foreground: AlarmColors.ringingForeground
                ) {
                    await performBulk(.groupToday)
                }
            }

            ringingButton(
                titleKey: "ringing.next_three_hours",
                systemImage: "clock.badge.xmark",
                tint: AlarmColors.ringingSecondaryFill,
                foreground: AlarmColors.ringingForeground
            ) {
                await performBulk(.nextThreeHours)
            }

            ringingButton(
                titleKey: "ringing.all_today",
                systemImage: "calendar.badge.minus",
                tint: AlarmColors.ringingSecondaryFill,
                foreground: AlarmColors.ringingForeground
            ) {
                await performBulk(.allToday)
            }
        }
    }

    private func ringingButton(
        titleKey: LocalizedStringKey,
        systemImage: String,
        tint: Color,
        foreground: Color,
        action: @escaping () async -> Void
    ) -> some View {
        Button {
            Task { await action() }
        } label: {
            Label(titleKey, systemImage: systemImage)
                .font(.headline)
        }
        .buttonStyle(.pill(tint: tint, foreground: foreground))
        .disabled(isBusy)
        .opacity(isBusy ? 0.55 : 1)
    }

    private func perform(_ action: RingingPrimaryAction) async {
        switch action {
        case .more:
            showsMore = true
        case .dismiss:
            await runConfirmed {
                try await actions.dismiss(
                    alarmId: session.alarmId,
                    instanceId: session.instanceId
                )
            }
        case .snooze:
            await runConfirmed {
                try await actions.snooze(
                    alarmId: session.alarmId,
                    instanceId: session.instanceId,
                    title: session.title
                )
            }
        }
    }

    private var actions: AlarmActions {
        AlarmActions(container: modelContext.container)
    }

    private func performBulk(_ action: RingingBulkAction) async {
        await runConfirmed {
            let scope: BulkCancelScope
            let reason: CancelReason
            switch action {
            case .groupToday:
                guard let groupId = session.groupId else { return }
                scope = .groupToday(groupId)
                reason = .manualToday
            case .nextThreeHours:
                scope = .allNextHours(3)
                reason = .nextHoursWindow
            case .allToday:
                scope = .allToday
                reason = .manualToday
            }
            try await actions.cancel(scope: scope, reason: reason)
        }
    }

    private func runConfirmed(_ work: () async throws -> Void) async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            try await work()
            ringingPlayer.stop()
            confirmPulse.toggle()
            onFinished()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    AlarmRingingView(
        session: RingingSession(
            alarmId: UUID(),
            instanceId: UUID(),
            groupId: UUID(),
            title: "Sabah",
            timeText: "06:30",
            snoozeEnabled: true,
            soundId: "default",
            soundVolume: 1.0
        ),
        onFinished: {}
    )
    .modelContainer(ModelContainerFactory.makePreview())
}
