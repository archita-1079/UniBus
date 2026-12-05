//
//  AddBusInfoScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct AddBusInfoScreen: View
{
    @Environment(AppState.self)
    private var appState;
    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var bus: Bus?;
    @State
    private var destination: Stop?;
    @State
    private var capacity: Capacity?;
    @State
    private var leavesIn: LeavesIn?;
    @State
    private var isSent = false;

    init(bus: Bus? = nil, destination: Stop? = nil)
    {
        self._bus = State(initialValue: bus);
        self._destination = State(initialValue: destination);
    }

    private var student: User
    {
        return self.appState.user ?? MockData.sampleStudent;
    }

    private var profile: StudentProfile?
    {
        if case .student(let profile) = self.student.profile { return profile; }
        return nil;
    }

    var body: some View
    {
        let isBlocked = self.profile?.reporting == .blocked;

        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            HStack(spacing: Spacing.md)
            {
                BackButton();

                Text("Add bus info")
                    .font(AppFont.title);
            }

            if isBlocked
            {
                Text("Your reporting rights are paused. Contact the transport office.")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.danger)
                    .cardStyle(background: AppColor.dangerTint, border: .clear);
            }

            self.dropdown(label: "Bus*", icon: "bus.fill", value: self.bus.map { "Bus \($0.number)" })
            {
                ForEach(MockData.buses.filter { $0.universityId == self.student.university && $0.status == .active })
                { bus in
                    Button("Bus \(bus.number)") { self.bus = bus; };
                }
            };

            self.dropdown(label: "Going to*", icon: "mappin.circle", value: self.destination?.name)
            {
                ForEach(MockData.stops.filter { $0.universityId == self.student.university })
                { stop in
                    Button(stop.name) { self.destination = stop; };
                }
            };

            Text("Capacity")
                .font(AppFont.headline);
            ChoicePills(options: Capacity.allCases, title: { $0.label }, selection: self.$capacity);

            Text("Leaves in")
                .font(AppFont.headline);
            ChoicePills(options: LeavesIn.allCases, title: { $0.label }, selection: self.$leavesIn);

            Spacer();

            CButton(text: "Send report", type: .primary, action: { () -> Void in self.isSent = true })
                .disabled(isBlocked || self.bus == nil || self.destination == nil || self.capacity == nil || self.leavesIn == nil);
        }
        .padding(Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: self.$isSent)
        {
            if let bus = self.bus, let destination = self.destination
            {
                let trip = MockData.todayTrips.first { $0.busId == bus.id && ($0.phase == .onTheWay || $0.phase == .boarding) };
                let from = trip?.routeId.flatMap { MockData.routeById[$0]?.originStopId }.flatMap { MockData.stopById[$0]?.name };
                let agree = MockData.reports.filter {
                    $0.tripId == trip?.id && ($0.pyload == .destination(destination.id) || $0.pyload == .confirmDestination(agrees: true))
                }.count;

                ReportSentScreen(
                    busNumber: String(bus.number),
                    destination: destination.name,
                    routeText: from.map { "\($0) → \(destination.name)" } ?? destination.name,
                    agreeCount: agree + 1,
                    waitingStop: self.profile?.homeStopID.flatMap { MockData.stopById[$0]?.name },
                    onDone: { self.dismiss() },
                    onUndo: { self.isSent = false }
                );
            }
        };
    }

    private func dropdown<Items: View>(label: String, icon: String, value: String?, @ViewBuilder items: () -> Items) -> some View
    {
        VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text(label)
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);

            Menu
            {
                items();
            } label: {
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: icon)
                        .foregroundStyle(AppColor.primary);

                    Text(value ?? "Choose")
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(value == nil ? AppColor.textSecondary : AppColor.textPrimary);

                    Spacer();

                    Image(systemName: "chevron.down")
                        .foregroundStyle(AppColor.textSecondary);
                }
                .padding(Spacing.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(value == nil ? AppColor.border : AppColor.primary, lineWidth: 1.5)
                );
            }
        }
    }
}

#Preview
{
    NavigationStack
    {
        AddBusInfoScreen(bus: MockData.bus(7), destination: MockData.stopNamed("Campus"));
    }
    .environment(AppState());
}
