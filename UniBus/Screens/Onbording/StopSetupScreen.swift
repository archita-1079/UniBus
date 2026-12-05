//
//  StopSetupScreen.swift
//  UniBus
//
//  Student onboarding: home stop + "same every day" times.
//  Stops come from MockData; the choice is saved into the student's profile
//  (StudentProfile.homeStopID and StudentProfile.commute).
//



import SwiftUI


enum CommuteTimes {
    /// Times offered in the Morning pickup / Evening return menus
    static let morning: [TimeOfDay] = [
        TimeOfDay(hour: 7), TimeOfDay(hour: 7, minute: 30), TimeOfDay(hour: 8),
        TimeOfDay(hour: 8, minute: 30), TimeOfDay(hour: 9), TimeOfDay(hour: 11)
    ]
    static let evening: [TimeOfDay] = [
        TimeOfDay(hour: 13), TimeOfDay(hour: 16), TimeOfDay(hour: 16, minute: 30),
        TimeOfDay(hour: 17), TimeOfDay(hour: 18), TimeOfDay(hour: 19)
    ]

    /// 8:00 → "8:00 AM", 16:30 → "4:30 PM"
    static func text(_ time: TimeOfDay) -> String
    {
        let hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12
        return "\(hour12):\(String(format: "%02d", time.minute)) \(time.hour < 12 ? "AM" : "PM")"
    }
}

struct StopSetupScreen: View {

    @Environment(Router<AuthRoute>.self) private var router;
    @Environment(AppState.self) private var appState;

    enum TimingMode {
        case same
        case different
    }


    @State private var stop = "Rajpur Road"
    @State private var mode: TimingMode = .same
    @State private var morning = "8:00 AM"
    @State private var evening = "6:00 PM"

    // MARK: - Data from MockData

    /// The signed-in student; the sample student (Aarav) when nobody is signed in (previews)
    private var student: User
    {
        return self.appState.user ?? MockData.sampleStudent
    }

    /// City stops of the student's university, A–Z (campus stops are not home stops)
    private var stops: [Stop]
    {
        return MockData.stops
            .filter { $0.universityId == self.student.university && $0.kind == .stop }
            .sorted { $0.name < $1.name }
    }

    private func time(named text: String, in options: [TimeOfDay]) -> TimeOfDay?
    {
        return options.first { CommuteTimes.text($0) == text }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {

            // Title
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Your bus stop")
                    .font(AppFont.largeTitle)
                    .foregroundStyle(AppColor.navy)

                Text("Pick the stop where you usually get on or off.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)
            }

            // Stop picker
            VStack(alignment: .leading, spacing: 6) {
                Text("Pick-up / drop stop")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)

                DropdownField(
                    icon: "mappin.and.ellipse",
                    options: self.stops.map(\.name),
                    selection: $stop,
                    isHighlighted: true
                )
            }

            // Timing mode
            Text("WHEN DO YOU TRAVEL?")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary)
                .padding(.top, Spacing.xs)

            ModeCard(
                title: "Same every day",
                subtitle: nil,
                isSelected: mode == .same
            ) { mode = .same }

            ModeCard(
                title: "Different each day",
                subtitle: "Set Monday, Tuesday… separately",
                isSelected: mode == .different
            ) { mode = .different }

            // Morning / evening times
            if mode == .same {
                HStack(alignment: .top, spacing: Spacing.md) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Morning pickup")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        DropdownField(
                            icon: "sun.max",
                            options: CommuteTimes.morning.map(CommuteTimes.text),
                            selection: $morning
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Evening return")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        DropdownField(
                            icon: "moon",
                            options: CommuteTimes.evening.map(CommuteTimes.text),
                            selection: $evening
                        )
                    }
                }
                .transition(.opacity)
            }

            Spacer()

            // Buttons
            VStack(spacing: Spacing.xs) {
                CButton(
                    text: "Continue",
                    type: .primary,
                    action: {
                        self.continueTapped();
                    }
                );

                CButton(
                    text: "Skip Setup",
                    type: .text,
                    action: {
                        self.onFinish();
                    }
                );
            }
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .padding(.bottom, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.surface.ignoresSafeArea())
        .onAppear { self.loadFromProfile() }
    }

    // MARK: - Actions

    /// Starts from what the student already saved (MockData profile), if anything
    private func loadFromProfile() -> Void
    {
        guard case .student(let profile) = self.student.profile else { return }

        if let id = profile.homeStopID, let saved = MockData.stopById[id], self.stops.contains(where: { $0.id == id })
        {
            self.stop = saved.name
        }

        self.mode = profile.commute.isSameEveryDay ? .same : .different

        if let day = profile.commute.days.first(where: { $0.isEnabled })
        {
            if let time = day.morning, CommuteTimes.morning.contains(time) { self.morning = CommuteTimes.text(time) }
            if let time = day.evening, CommuteTimes.evening.contains(time) { self.evening = CommuteTimes.text(time) }
        }
    }

    /// Writes the stop (and, for "Same every day", the times) into the student's profile.
    /// Returns the updated student (the sample student when nobody is signed in).
    @discardableResult
    private func saveToProfile() -> User
    {
        var user = self.student
        guard case .student(var profile) = user.profile else { return user }

        profile.homeStopID = self.stops.first(where: { $0.name == self.stop })?.id

        if self.mode == .same,
           let morning = self.time(named: self.morning, in: CommuteTimes.morning),
           let evening = self.time(named: self.evening, in: CommuteTimes.evening)
        {
            /// Mon–Fri on, Sat/Sun off (same rule as MockData.commuteSame)
            profile.commute = MockData.commuteSame(morning, evening)
        }
        else
        {
            profile.commute.isSameEveryDay = false
        }

        user.profile = .student(profile)
        self.appState.beginSession(for: user)
        return user
    }

    /// Skip Setup: finish with the student as they are now
    private func onFinish() -> Void
    {
        self.finish(as: self.student);
    }

    private func finish(as user: User) -> Void
    {
        self.appState.beginSession(for: user);
        self.router.popToRoot();
        self.appState.completeOnboarding(for: user);
    }

    private func continueTapped() {
        let user = self.saveToProfile()

        switch mode {
        case .same:
            self.finish(as: user);
        case .different:
            self.router.push(.timings);
        }
    }
}

struct DropdownField: View {

    let icon: String
    let options: [String]
    @Binding var selection: String
    var isHighlighted: Bool = false

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { selection = option }
            }
        } label: {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .foregroundStyle(AppColor.primary)

                Text(selection)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.navy)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColor.textSecondary)
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(isHighlighted ? AppColor.primary : AppColor.border,
                            lineWidth: isHighlighted ? 2 : 1)
            )
        }
    }
}

private struct ModeCard: View {

    let title: String
    let subtitle: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.navy)

                    if let subtitle {
                        Text(subtitle)
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }

                Spacer()

                if isSelected {
                    Circle()
                        .fill(AppColor.primary)
                        .frame(width: 25, height: 25)
                } else {
                    Circle()
                        .stroke(AppColor.border, lineWidth: 2)
                        .frame(width: 25, height: 25)
                }
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? AppColor.primaryTint : AppColor.surface,
                in: RoundedRectangle(cornerRadius: Radius.lg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(isSelected ? AppColor.primary : AppColor.border,
                            lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview
{
    /// Signed in as the MockData sample student (Aarav · home stop Rajpur Road)
    let appState = AppState()
    appState.beginSession(for: MockData.sampleStudent)

    return StopSetupScreen()
        .environment(Router<AuthRoute>())
        .environment(appState)
}
