
//
//  WeeklyTimingScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

struct WeeklyTimingScreen: View
{
   
    @State
    private var timings: [[Time?]];
    @State
    private var sendAlerts = true;
    
    /// Called with the chosen timings and the alerts setting.
    var onSave: ([[Time?]], Bool) -> Void;
    
    private let dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    
    /// Mon-Fri 8:00 AM / 6:00 PM, Sat and Sun off.
    static var defaultTimings: [[Time?]]
    {
        let weekday: [Time?] = [Time(hour: 8, minute: 0), Time(hour: 18, minute: 0)];
        let weekend: [Time?] = [nil, nil];
        return Array(repeating: weekday, count: 5) + Array(repeating: weekend, count: 2);
    }
    
    init(
        timings: [[Time?]] = WeeklyTimingScreen.defaultTimings,
        onSave: @escaping ([[Time?]], Bool) -> Void = { _, _ in }
    )
    {
        self._timings = State(initialValue: timings);
        self.onSave = onSave;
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
                    ForEach(self.dayNames.indices, id: \.self)
                    { day in
                        let isOn = self.isOnBinding(day: day);
                        
                        HStack(spacing: Spacing.sm)
                        {
                            Text(self.dayNames[day])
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
                                    DatePicker("Morning", selection: self.timeBinding(day: day, slot: 0), displayedComponents: .hourAndMinute)
                                        .labelsHidden();
                                }
                                
                                HStack(spacing: Spacing.xs)
                                {
                                    Image(systemName: "moon")
                                        .font(AppFont.caption)
                                        .foregroundStyle(AppColor.primary);
                                    DatePicker("Evening", selection: self.timeBinding(day: day, slot: 1), displayedComponents: .hourAndMinute)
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
                action: { () -> Void in self.onSave(self.timings, self.sendAlerts) }
            );
        }
        .padding(Spacing.lg);
    }
    
 
    private func isOnBinding(day: Int) -> Binding<Bool>
    {
        return Binding<Bool>(
            get:
            {
                return self.timings[day][0] != nil || self.timings[day][1] != nil;
            },
            set:
            { newValue in
                if newValue
                {
                    self.timings[day] = [Time(hour: 8, minute: 0), Time(hour: 18, minute: 0)];
                }
                else
                {
                    self.timings[day] = [nil, nil];
                }
            }
        );
    }
    
    /// Lets a DatePicker edit a Time. slot 0 = morning, slot 1 = evening.
    private func timeBinding(day: Int, slot: Int) -> Binding<Date>
    {
        return Binding<Date>(
            get:
            {
                let time = self.timings[day][slot] ?? Time(hour: 8, minute: 0);
                return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date();
            },
            set:
            { newDate in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: newDate);
                self.timings[day][slot] = Time(hour: parts.hour ?? 0, minute: parts.minute ?? 0);
            }
        );
    }
}

#Preview
{
    NavigationStack
    {
        WeeklyTimingScreen();
    }
}
