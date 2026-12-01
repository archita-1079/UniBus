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
    /// Called with the departure times (sorted) and the days the buses run.
    /// runsOn has 7 entries, index 0 = Monday ... index 6 = Sunday.
    var onContinue: ([Time], [Bool]) -> Void;
    
    @Environment(\.dismiss)
    private var dismiss;
    
    @State
    private var departures: [Time];
    @State
    private var runsOn: [Bool];
    @State
    private var editingIndex: Int? = nil;
    @State
    private var editingDate = Date();
    
    private let dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    
    static var defaultDepartures: [Time]
    {
        return [
            Time(hour: 8, minute: 0),
            Time(hour: 11, minute: 0),
            Time(hour: 16, minute: 0),
            Time(hour: 18, minute: 0)
        ];
    }
    
    static var defaultRunsOn: [Bool]
    {
        return [true, true, true, true, true, true, false];
    }
    
    init(
        departures: [Time] = DepartureTimesSetupScreen.defaultDepartures,
        runsOn: [Bool] = DepartureTimesSetupScreen.defaultRunsOn,
        onContinue: @escaping ([Time], [Bool]) -> Void = { _, _ in }
    )
    {
        self._departures = State(initialValue: departures);
        self._runsOn = State(initialValue: runsOn);
        self.onContinue = onContinue;
    }
    
    private var canContinue: Bool
    {
        return !self.departures.isEmpty && self.runsOn.contains(true);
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
                action: { () -> Void in self.onContinue(self.departures, self.runsOn) }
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
            Button {
                self.dismiss();
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColor.navy)
                    .frame(width: 36, height: 36)
                    .background(AppColor.background)
                    .clipShape(Circle());
            }
            .accessibilityLabel("Back");
            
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
                ForEach(self.dayNames.indices, id: \.self)
                { day in
                    Button {
                        self.runsOn[day].toggle();
                    } label: {
                        Text(self.dayNames[day])
                            .font(AppFont.captionStrong)
                            .foregroundStyle(self.runsOn[day] ? AppColor.surface : AppColor.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(self.runsOn[day] ? AppColor.primary : AppColor.background)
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
        let last = self.departures.last ?? Time(hour: 8, minute: 0);
        self.departures.append(Time(hour: min(last.hour + 1, 23), minute: last.minute));
        self.startEditing(at: self.departures.count - 1);
    }
    
    private func saveEdit(at index: Int) -> Void
    {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: self.editingDate);
        self.departures[index] = Time(hour: parts.hour ?? 0, minute: parts.minute ?? 0);
        self.departures.sort { ($0.hour * 60 + $0.minute) < ($1.hour * 60 + $1.minute) };
        self.editingIndex = nil;
    }
    
    private func removeDeparture(at index: Int) -> Void
    {
        self.departures.remove(at: index);
        self.editingIndex = nil;
    }
    
  private func date(from time: Time) -> Date
    {
        return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date();
    }
  
    private func text(for time: Time) -> String
    {
        let hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
        let minute = String(format: "%02d", time.minute);
        return "\(hour12):\(minute) \(time.hour < 12 ? "AM" : "PM")";
    }
}

#Preview
{
    NavigationStack
    {
        DepartureTimesSetupScreen();
    }
}
