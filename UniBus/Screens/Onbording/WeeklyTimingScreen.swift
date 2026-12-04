//
//  WeeklyTimingScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//
//  Student onboarding, "Different each day": morning / evening time for each weekday.
//  Starts from the student's saved CommuteSchedule (MockData) and saves back into
//  StudentProfile.commute and NotificationPreferences.sendAlerts.
//

import SwiftUI

struct WeeklyTimingScreen: View
{
    @Environment(AppState.self) private var appState;
    @Environment(Router<AuthRoute>.self) private var router;

    /// Monday first, always 7 days (same as CommuteSchedule.days)
    @State
    private var days: [DayCommute];
    @State
    private var sendAlerts = true;

    /// Mon-Fri 8:00 AM / 6:00 PM, Sat and Sun off (same as MockData.commuteSame)
    static var defaultDays: [DayCommute]
    {
        return MockData.commuteSame(TimeOfDay(hour: 8), TimeOfDay(hour: 18)).days;
    }

    init(
        days: [DayCommute] = WeeklyTimingScreen.defaultDays
    )
    {
        self._days = State(initialValue: days);
    }

    /// The signed-in student; the sample student (Aarav) when nobody is signed in (previews)
    private var student: User
    {
        return self.appState.user ?? MockData.sampleStudent;
    }

    /// monday -> "Mon"
    private func shortName(_ day: Weekday) -> String
    {
        return String(day.rawValue.prefix(3)).capitalized;
    }

    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            Text("Timing for each day")
                .font(AppFont.largeTitle)
                .foregroundStyle(AppColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading);

            ScrollView
            {
                VStack(spacing: Spacing.sm)
                {
                    ForEach(self.days.indices, id: \.self)
                    { day in
                        let isOn = self.isOnBinding(day: day);

                        HStack(spacing: Spacing.sm)
                        {
                            Text(self.shortName(self.days[day].weekday))
                                .font(AppFont.bodyStrong)
                                .foregroundStyle(isOn.wrappedValue ? AppColor.textPrimary : AppColor.textSecondary);

                            Spacer();

                            if isOn.wrappedValue
                            {
                                HStack(spacing: Spacing.xs)
                                {
                                    Image(systemName: "sun.max")
                                        .font(AppFont.caption)
                                        .foregroundStyle(AppColor.primary);
                                    DatePicker("Morning", selection: self.timeBinding(day: day, isMorning: true), displayedComponents: .hourAndMinute)
                                        .labelsHidden();
                                }

                                HStack(spacing: Spacing.xs)
                                {
                                    Image(systemName: "moon")
                                        .font(AppFont.caption)
                                        .foregroundStyle(AppColor.primary);
                                    DatePicker("Evening", selection: self.timeBinding(day: day, isMorning: false), displayedComponents: .hourAndMinute)
                                        .labelsHidden();
                                }
                            }
                            else
                            {
                                Text("Off")
                                    .font(AppFont.body)
                                    .foregroundStyle(AppColor.textSecondary);
                            }

                            Toggle("", isOn: isOn)
                                .labelsHidden()
                                .tint(AppColor.primary);
                        }
                        .padding(Spacing.md)
                        .background(isOn.wrappedValue ? AppColor.surface : AppColor.background)
                        .cornerRadius(Radius.lg)
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.lg)
                                .stroke(AppColor.border, lineWidth: 1)
                        );
                    }

                    Text("NOTIFICATION")
                        .font(AppFont.captionStrong)
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, Spacing.md);

                    Toggle("Send me alerts", isOn: self.$sendAlerts)
                        .font(AppFont.bodyStrong)
                        .tint(AppColor.primary)
                        .padding(Spacing.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.lg)
                                .stroke(AppColor.border, lineWidth: 1)
                        );
                }
            }

            CButton(
                text: "Save and continue",
                type: .primary,
                action: {
                    let user = self.saveToProfile();
                    self.router.popToRoot();
                    self.appState.completeOnboarding(for: MockData.sampleStudent);
                }
            );
        }
        .padding(Spacing.lg)
        .onAppear { self.loadFromProfile(); };
    }

    // MARK: - Profile

    /// Starts from the student's saved per-day timings and alert setting
    private func loadFromProfile() -> Void
    {
        guard case .student(let profile) = self.student.profile else { return }

        if profile.commute.days.count == 7
        {
            self.days = profile.commute.days;
        }
        self.sendAlerts = profile.notifications.sendAlerts;
    }

    /// Writes the per-day timings and the alert setting into the student's profile.
    /// Returns the updated student (the sample student when nobody is signed in).
    private func saveToProfile() -> User
    {
        var user = self.student;

        if case .student(var profile) = user.profile
        {
            profile.commute = CommuteSchedule(isSameEveryDay: false, days: self.days);
            profile.notifications.sendAlerts = self.sendAlerts;
            user.profile = .student(profile);
        }

        self.appState.beginSession(for: user);
        return user;
    }

    // MARK: - Bindings

    private func isOnBinding(day: Int) -> Binding<Bool>
    {
        return Binding<Bool>(
            get:
            {
                return self.days[day].isEnabled;
            },
            set:
            { newValue in
                self.days[day].isEnabled = newValue;
                if newValue
                {
                    /// Turning a day on starts it at 8:00 AM / 6:00 PM
                    self.days[day].morning = self.days[day].morning ?? TimeOfDay(hour: 8);
                    self.days[day].evening = self.days[day].evening ?? TimeOfDay(hour: 18);
                }
                else
                {
                    self.days[day].morning = nil;
                    self.days[day].evening = nil;
                }
            }
        );
    }

    /// Lets a DatePicker edit a TimeOfDay
    private func timeBinding(day: Int, isMorning: Bool) -> Binding<Date>
    {
        return Binding<Date>(
            get:
            {
                let fallback = isMorning ? TimeOfDay(hour: 8) : TimeOfDay(hour: 18);
                let time = (isMorning ? self.days[day].morning : self.days[day].evening) ?? fallback;
                return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date();
            },
            set:
            { newDate in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: newDate);
                let time = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0);
                if isMorning
                {
                    self.days[day].morning = time;
                }
                else
                {
                    self.days[day].evening = time;
                }
            }
        );
    }
}

#Preview
{
    /// Signed in as the MockData sample student (Aarav): Mon 8–6, Tue 11–4:30, Wed 8–4:30, Thu 8–6, Fri 11–4:30
    let appState = AppState();
    appState.beginSession(for: MockData.sampleStudent);

    return WeeklyTimingScreen()
        .environment(appState)
        .environment(Router<AuthRoute>());
}
