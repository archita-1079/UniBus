//
//  DepartureTimesScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import SwiftUI

/// One row: the time now, and the saved time it started from (nil for a new row)
struct DepartureItem: Identifiable
{
    let id = UUID();
    var time: TimeOfDay;
    
    let original: TimeOfDay?;
}

extension DepartureItem
{
    init(saved time: TimeOfDay)
    {
        self.init(time: time, original: time);
    }
}

struct DepartureTimingsScreen: View
{
    /// Called with the new times (same shape as University.departureTimes) and "Notify students"
    var onSave: ([TimeOfDay], Bool) -> Void;
    
    @Environment(\.dismiss)
    private var dismiss;
    
    @State
    private var departures: [DepartureItem];
    @State
    private var notifyStudents = true;
    @State
    private var editingIndex: Int? = nil;
    @State
    private var editingDate = Date();
    
    /// MockData: Graphic Era's saved times — 8:00 AM, 11:00 AM, 4:30 PM, 6:00 PM
    static var defaultDepartures: [DepartureItem]
    {
        let saved = MockData.universities.first(where: { $0.id == MockData.geuID })?.departureTimes ?? [];
        return saved.sorted().map { DepartureItem(saved: $0) };
    }
    
    init(
        departures: [DepartureItem] = DepartureTimingsScreen.defaultDepartures,
        studentCount: Int = 42,
        onSave: @escaping ([TimeOfDay], Bool) -> Void = { _, _ in }
    )
    {
        self._departures = State(initialValue: departures);
        self.onSave = onSave;
    }
    
    private var canSave: Bool
    {
        return !self.departures.isEmpty;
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
                    
                    self.notifyCard;
                    
                    if self.notifyStudents
                    {
                        self.previewCard;
                    }
                }
            }
            .scrollIndicators(.hidden);
            
            CButton(
                text: self.notifyStudents ? "Save and notify students" : "Save",
                type: .primary,
                action: { () -> Void in self.save() }
            )
            .disabled(!self.canSave)
            .opacity(self.canSave ? 1 : 0.5);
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
            HStack(spacing: Spacing.md)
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
                
                Text("Departure timings")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.navy);
                
                Spacer();
                
                Button {
                    self.save();
                } label: {
                    Text("Save")
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(AppColor.primary);
                }
                .disabled(!self.canSave);
            }
            
            Text("Only these times are shown to students.")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);
        }
        .frame(maxWidth: .infinity, alignment: .leading);
    }
    
    private func departureRow(index: Int) -> some View
    {
        let was = self.wasText(for: self.departures[index]);
        
        return HStack(spacing: Spacing.md)
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Departure \(index + 1)")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                Text(self.text(for: self.departures[index].time))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppColor.navy);
            }
            
            Spacer();
            
            if let was = was
            {
                Text(was)
                    .font(AppFont.captionStrong)
                    .foregroundStyle(AppColor.warning)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(AppColor.accent.opacity(0.35))
                    .clipShape(Capsule());
            }
            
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
        .background(was == nil ? AppColor.surface : AppColor.warningTint)
        .cornerRadius(Radius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(was == nil ? AppColor.border : AppColor.warning.opacity(0.4), lineWidth: 1)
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
    
    private var notifyCard: some View
    {
        HStack
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Notify students")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.navy);
        
            }
            
            Spacer();
            
            Toggle("", isOn: self.$notifyStudents)
                .labelsHidden()
                .tint(AppColor.primary);
        }
        .padding(Spacing.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(AppColor.border, lineWidth: 1)
        );
    }
    
    private var previewCard: some View
    {
        VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text("PREVIEW · UniBus now")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);
            
            Text("Departure times updated")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.navy);
            
            Text("Buses now leave campus at \(self.timesSentence()).")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.background)
        .cornerRadius(Radius.lg);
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
                    text: "Done",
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
    
    private func save() -> Void
    {
        self.onSave(self.departures.map { $0.time }.sorted(), self.notifyStudents);
        self.dismiss();
    }
    
    private func startEditing(at index: Int) -> Void
    {
        self.editingDate = self.date(from: self.departures[index].time);
        self.editingIndex = index;
    }
    
    private func addDeparture() -> Void
    {
        let last = self.departures.last?.time ?? TimeOfDay(hour: 8, minute: 0);
        self.departures.append(DepartureItem(time: TimeOfDay(hour: min(last.hour + 1, 23), minute: last.minute), original: nil));
        self.startEditing(at: self.departures.count - 1);
    }
    
    private func saveEdit(at index: Int) -> Void
    {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: self.editingDate);
        self.departures[index].time = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0);
        self.departures.sort { $0.time < $1.time };   // TimeOfDay is Comparable
        self.editingIndex = nil;
    }
    
    private func removeDeparture(at index: Int) -> Void
    {
        self.departures.remove(at: index);
        self.editingIndex = nil;
    }
    
    private func date(from time: TimeOfDay) -> Date
    {
        return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date();
    }
    
    /// 8:00 AM, 4:30 PM
    private func text(for time: TimeOfDay) -> String
    {
        let hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
        let minute = String(format: "%02d", time.minute);
        return "\(hour12):\(minute) \(time.hour < 12 ? "AM" : "PM")";
    }
    
    /// "Was 4:00 PM" when the time was changed, otherwise nil.
    private func wasText(for item: DepartureItem) -> String?
    {
        guard let original = item.original, original != item.time else { return nil; }
        return "Was \(self.text(for: original))";
    }
    
    /// "8:00 AM, 11:00 AM, 4:30 PM and 6:00 PM"
    private func timesSentence() -> String
    {
        let texts = self.departures.map { self.text(for: $0.time) };
        guard let last = texts.last else { return ""; }
        if texts.count == 1 { return last; }
        return texts.dropLast().joined(separator: ", ") + " and " + last;
    }
}

#Preview
{
    /// Starts with Graphic Era's MockData times; edit one to see the "Was …" chip
    NavigationStack
    {
        DepartureTimingsScreen(onSave: { times, notify in
            print("Saved:", times.map { String(format: "%02d:%02d", $0.hour, $0.minute) }, "notify:", notify);
        });
    }
}
