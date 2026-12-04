//
//  DepartureTimesScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

/// Manager setup, step 1 of 3: when do buses leave campus, and on which days.
struct DepartureTimesSetupScreen: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    
    /// Called with the departure times (sorted) and the days the buses run.
    /// Same shape as University.departureTimes and University.operatingDays.
    var onContinue: ([TimeOfDay], Set<Weekday>) -> Void;
    @State
    private var departures: [TimeOfDay];
    @State
    private var runsOn: Set<Weekday>;
    @State
    private var editingIndex: Int? = nil;
    @State
    private var editingDate = Date();
    
    
    /// The university the defaults come from (Graphic Era in MockData)
    static var mockUniversity: University?
    {
        return MockData.universities.first(where: { $0.id == MockData.geuID });
    }

    /// MockData: 8:00 AM, 11:00 AM, 4:30 PM, 6:00 PM
    static var defaultDepartures: [TimeOfDay]
    {
        return (self.mockUniversity?.departureTimes ?? []).sorted();
    }
    
    /// MockData: Monday – Saturday
    static var defaultRunsOn: Set<Weekday>
    {
        return self.mockUniversity?.operatingDays ?? [];
    }
    
    init(
        departures: [TimeOfDay] = DepartureTimesSetupScreen.defaultDepartures,
        runsOn: Set<Weekday> = DepartureTimesSetupScreen.defaultRunsOn,
        onContinue: @escaping ([TimeOfDay], Set<Weekday>) -> Void = { _, _ in }
    )
    {
        self._departures = State(initialValue: departures);
        self._runsOn = State(initialValue: runsOn);
        self.onContinue = onContinue;
    }
    
    private var canContinue: Bool
    {
        return !self.departures.isEmpty && !self.runsOn.isEmpty;
    }
    
    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            self.header;
            
            ScrollView
            {
                VStack(spacing: Spacing.md)
                {
                    ForEach(self.departures.indices, id: \.self)
                    { index in
                        self.departureRow(index: index);
                    }
                    
                    self.addButton;
                    
                    self.daysSection;
                }
            }
            
            CButton(
                text: "Continue",
                type: .primary,
                action: {
                    /// Hand the times and days back (University.departureTimes / operatingDays), then go to step 2
                    self.onContinue(self.departures.sorted(), self.runsOn);
                    self.router.push(.pickupstops);
                }
            )
            .disabled(!self.canContinue)
            .opacity(self.canContinue ? 1 : 0.5);
        }
        .padding(Spacing.lg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: Binding<Bool>(
            get: { return self.editingIndex != nil; },
            set: { newValue in
                if !newValue { self.editingIndex = nil; }
            }
        ))
        {
            self.editor;
        }
    }
  
    private var header: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            
            // Progress: step 1 of 3
            HStack(spacing: Spacing.sm)
            {
                Capsule().fill(AppColor.primary).frame(height: 4);
                Capsule().fill(AppColor.border).frame(height: 4);
                Capsule().fill(AppColor.border).frame(height: 4);
            }
            
            Text("Setup · Step 1 of 3")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);
            
            Text("When do buses leave campus?")
                .font(AppFont.largeTitle)
                .foregroundStyle(AppColor.textPrimary);
            
            Text("Students only see these departure times. You can change them anytime in Settings.")
                .font(AppFont.body)
                .foregroundStyle(AppColor.textSecondary);
        }
        .frame(maxWidth: .infinity, alignment: .leading);
    }

    
    private func departureRow(index: Int) -> some View
    {
        HStack(spacing: Spacing.md)
        {
            Image(systemName: "clock")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColor.primary)
                .frame(width: 44, height: 44)
                .background(AppColor.primaryTint)
                .clipShape(Circle());
            
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Departure \(index + 1)")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                Text(self.text(for: self.departures[index]))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AppColor.navy);
            }
            
            Spacer();
            
            Button {
                self.startEditing(at: index);
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColor.navy)
                    .frame(width: 36, height: 36)
                    .background(AppColor.background)
                    .clipShape(Circle());
            }
            .accessibilityLabel("Edit departure \(index + 1)");
        }
        .padding(Spacing.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(AppColor.border, lineWidth: 1)
        );
    }
    
    private var addButton: some View
    {
        Button {
            self.addDeparture();
        } label: {
            HStack(spacing: Spacing.sm)
            {
                Image(systemName: "plus");
                Text("Add departure time")
                    .font(AppFont.headline);
            }
            .foregroundStyle(AppColor.primary)
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(AppColor.primary, style: StrokeStyle(lineWidth: 1, dash: [6]))
            );
        }
    }
    
    private var daysSection: some View
    {
        VStack(alignment: .leading, spacing: Spacing.sm)
        {
            Text("Runs on")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);
            
            HStack(spacing: Spacing.xs)
            {
                ForEach(Weekday.allCases, id: \.self)   // CHANGED
                { day in
                    let isOn = self.runsOn.contains(day);   // ADDED
                    
                    Button {
                        if isOn { self.runsOn.remove(day); } else { self.runsOn.insert(day); }   // CHANGED
                    } label: {
                        Text(self.shortName(for: day))   // CHANGED
                            .font(AppFont.captionStrong)
                            .foregroundStyle(isOn ? AppColor.surface : AppColor.textSecondary)   // CHANGED
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(isOn ? AppColor.primary : AppColor.background)   // CHANGED
                            .cornerRadius(Radius.md);
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Spacing.xs);
    }
   
    @ViewBuilder
    private var editor: some View
    {
        if let index = self.editingIndex
        {
            VStack(spacing: Spacing.md)
            {
                Text("Departure \(index + 1)")
                    .font(AppFont.title)
                    .foregroundStyle(AppColor.textPrimary);
                
                DatePicker("Time", selection: self.$editingDate, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden();
                
                CButton(
                    text: "Save",
                    type: .primary,
                    action: { () -> Void in self.saveEdit(at: index) }
                );
                
                if self.departures.count > 1
                {
                    CButton(
                        text: "Remove",
                        type: .danger,
                        action: { () -> Void in self.removeDeparture(at: index) }
                    );
                }
            }
            .padding(Spacing.lg)
            .presentationDetents([.medium]);
        }
    }
   
    private func startEditing(at index: Int) -> Void
    {
        self.editingDate = self.date(from: self.departures[index]);
        self.editingIndex = index;
    }
    
    private func addDeparture() -> Void
    {
        let last = self.departures.last ?? TimeOfDay(hour: 8, minute: 0);   // CHANGED
        self.departures.append(TimeOfDay(hour: min(last.hour + 1, 23), minute: last.minute));   // CHANGED
        self.startEditing(at: self.departures.count - 1);
    }
    
    private func saveEdit(at index: Int) -> Void
    {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: self.editingDate);
        self.departures[index] = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0);   // CHANGED
        self.departures.sort();   // CHANGED (TimeOfDay is Comparable)
        self.editingIndex = nil;
    }
    
    private func removeDeparture(at index: Int) -> Void
    {
        self.departures.remove(at: index);
        self.editingIndex = nil;
    }
    
  private func date(from time: TimeOfDay) -> Date   // CHANGED
    {
        return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date();
    }
  
    private func text(for time: TimeOfDay) -> String   // CHANGED
    {
        let hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
        let minute = String(format: "%02d", time.minute);
        return "\(hour12):\(minute) \(time.hour < 12 ? "AM" : "PM")";
    }
    
    /// monday -> "Mon"
    private func shortName(for day: Weekday) -> String   // ADDED
    {
        return String(day.rawValue.prefix(3)).capitalized;
    }
}

#Preview {
    let router = Router<AuthRoute>();

    /// Starts with Graphic Era's MockData times and days
    DepartureTimesSetupScreen(onContinue: { times, days in
        print("Departures:", times.map { String(format: "%02d:%02d", $0.hour, $0.minute) });
        print("Runs on:", Weekday.allCases.filter { days.contains($0) }.map(\.rawValue));
    })
    .environment(router);
}

#Preview {
    let router = Router<AuthRoute>();
    DepartureTimesSetupScreen()
        .environment(router);
}
