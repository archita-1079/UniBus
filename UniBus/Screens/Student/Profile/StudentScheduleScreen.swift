//
//  StudentScheduleScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct StudentScheduleScreen: View
{
    
    @Environment(AppState.self) private var appState;
    @Environment(Router<StudentRoute>.self) private var router;
    
    @State
    private var days: [DayCommute];
    @State
    private var sendAlerts = true;
    @State
    private var stop = "Rajpur Road"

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

    private var student: User
    {
        return self.appState.user ?? MockData.sampleStudent;
    }

    
    private func shortName(_ day: Weekday) -> String
    {
        return String(day.rawValue.prefix(3)).capitalized;
    }
    private var stops: [Stop]
    {
        return MockData.stops
            .filter { $0.universityId == self.student.university && $0.kind == .stop }
            .sorted { $0.name < $1.name }
    }

    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            Text("My Schedule")
                .screenTitle();

            ScrollView(showsIndicators: false)
            {
                VStack(spacing: Spacing.sm)
                {
                   
                        Text("PICK-UP / DROP STOP")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        DropdownField(
                            icon: "mappin.and.ellipse",
                            options: self.stops.map(\.name),
                            selection: $stop,
                            isHighlighted: true
                        )
                    
                    Text("EVERYDAY TIMINGS")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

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
                action: {() -> Void in}
            );
        }
        .padding(Spacing.lg)
    }

    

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
    let appState = AppState();
    appState.beginSession(for: MockData.sampleStudent);

    return StudentScheduleScreen()
        .environment(appState)
        .environment(Router<StudentRoute>());
}
