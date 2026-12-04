//
//  AddBusInfoScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct AddBusInfoScreen: View
{
    var onSend: (_ seats: Report, _ destination: Report) -> Void;

    @Environment(AppState.self)
    private var appState;
    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var busId: Bus.ID?;
    @State
    private var destinationId: Stop.ID?;
    @State
    private var capacity: Capacity?;
    @State
    private var leavesIn: LeavesIn?;

    init(
        selectedBusId: Bus.ID? = nil,
        destinationId: Stop.ID? = nil,
        onSend: @escaping (_ seats: Report, _ destination: Report) -> Void = { _, _ in }
    )
    {
        self.onSend = onSend;
        self._busId = State(initialValue: selectedBusId);
        self._destinationId = State(initialValue: destinationId);
    }

    private var student: User
    {
        return self.appState.user ?? MockData.sampleStudent;
    }

    private var universityId: University.ID
    {
        return self.student.university;
    }

    private var isBlocked: Bool
    {
        if case .student(let profile) = self.student.profile
        {
            return profile.reporting == .blocked;
        }
        return false;
    }

    private var buses: [Bus]
    {
        return MockData.buses
            .filter { $0.universityId == self.universityId && $0.status == .active }
            .sorted { (self.rank($0), $0.number) < (self.rank($1), $1.number) };
    }

    private var destinations: [Stop]
    {
        return MockData.stops
            .filter { $0.universityId == self.universityId }
            .sorted { (self.kindRank($0), $0.name) < (self.kindRank($1), $1.name) };
    }

    private var selectedBus: Bus?
    {
        return self.buses.first(where: { $0.id == self.busId });
    }

    private var selectedDestination: Stop?
    {
        return self.destinations.first(where: { $0.id == self.destinationId });
    }

    private var canSend: Bool
    {
        return !self.isBlocked
            && self.busId != nil
            && self.destinationId != nil
            && self.capacity != nil
            && self.leavesIn != nil;
    }

    private func busName(_ bus: Bus) -> String
    {
        return "Bus \(String(format: "%02d", bus.number))";
    }

    private func kindRank(_ stop: Stop) -> Int
    {
        return stop.kind == .campus ? 0 : 1;
    }

    private func rank(_ bus: Bus) -> Int
    {
        switch(MockData.busLiveStates[bus.id] ?? .idle)
        {
        case .onTheWay:
            return 0;
        case .departs:
            return 1;
        case .idle, .inService:
            return 2;
        }
    }

    private func timeText(_ time: TimeOfDay) -> String
    {
        let formatter = DateFormatter();
        formatter.calendar = MockClock.calendar;
        formatter.timeZone = MockClock.calendar.timeZone;
        formatter.dateFormat = "h:mm a";
        return formatter.string(from: MockClock.date(MockClock.today, time));
    }
    private func menuTitle(_ bus: Bus) -> String
    {
        switch(MockData.busLiveStates[bus.id] ?? .idle)
        {
        case .onTheWay:
            return "\(self.busName(bus)) · On the way";
        case .departs(let time):
            return "\(self.busName(bus)) · Leaves \(self.timeText(time))";
        case .idle, .inService:
            return self.busName(bus);
        }
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Add Bus Info")
                .font(AppFont.largeTitle);

            if self.isBlocked
            {
                Text("Your reporting rights are paused because of earlier reports that were wrong. Contact the transport office.")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.danger)
                    .cardStyle(background: AppColor.dangerTint, border: .clear);
            }

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    self.menuField(
                        label: "Bus*",
                        icon: "bus.fill",
                        value: self.selectedBus.map { self.busName($0) },
                        placeholder: "Choose a bus"
                    )
                    {
                        ForEach(self.buses)
                        { bus in
                            Button(self.menuTitle(bus)) { self.busId = bus.id; };
                        }
                    };

                    self.menuField(
                        label: "Going to*",
                        icon: "mappin.circle",
                        value: self.selectedDestination?.name,
                        placeholder: "Choose a destination"
                    )
                    {
                        ForEach(self.destinations)
                        { stop in
                            Button(stop.name) { self.destinationId = stop.id; };
                        }
                    };

                    self.section(title: "Capacity")
                    {
                        ChoicePills(
                            options: Capacity.allCases,
                            title: { $0.label },
                            selection: self.$capacity
                        );
                    };

                    self.section(title: "Leaves in")
                    {
                        ChoicePills(
                            options: LeavesIn.allCases,
                            title: { $0.label },
                            selection: self.$leavesIn
                        );
                    };
                }
            }
            .scrollIndicators(.hidden);

            CButton(
                text: "Send report",
                type: .primary,
                action: { () -> Void in self.send() }
            )
            .disabled(!self.canSend)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar);
    }


    private func menuField<Items: View>(
        label: String,
        icon: String,
        value: String?,
        placeholder: String,
        @ViewBuilder items: () -> Items
    ) -> some View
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

                    Text(value ?? placeholder)
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(value == nil ? AppColor.textSecondary : AppColor.textPrimary);

                    Spacer();

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColor.textSecondary);
                }
                .padding(Spacing.lg)
                .background(AppColor.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(value == nil ? AppColor.border : AppColor.primary, lineWidth: value == nil ? 1 : 1.5)
                );
            }
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View
    {
        VStack(alignment: .leading, spacing: Spacing.sm)
        {
            Text(title)
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary);

            content();
        }
    }
    private func seatLevel(_ capacity: Capacity) -> SeatLevel
    {
        switch(capacity)
        {
        case .empty:
            return .empty;
        case .some:
            return .some;
        case .almostFull:
            return .almostFull;
        case .full:
            return .full;
        }
    }

    private func tripId(for busId: Bus.ID) -> Trip.ID
    {
        let mine = MockData.todayTrips.filter { $0.busId == busId && $0.phase != .cancelled };

        if let live = mine.first(where: { $0.phase == .onTheWay || $0.phase == .boarding })
        {
            return live.id;
        }
        if let next = mine
            .filter({ $0.phase == .schedules })
            .min(by: { $0.scheduledDeparture < $1.scheduledDeparture })
        {
            return next.id;
        }
        return Trip.ID();
    }

    private func makeReport(busId: Bus.ID, payload: ReportPayload) -> Report
    {
        let rules = MockData.universities.first(where: { $0.id == self.universityId })?.rules ?? OperatingRules();
        let minutes: Int;
        if case .seats = payload
        {
            minutes = rules.seatReportExpiryMinutes;
        }
        else
        {
            minutes = rules.destinationReportExpiryMinutes;
        }

        let now = MockClock.now;

        return Report(
            id: Report.ID(),
            universityId: self.universityId,
            reporterId: self.student.id,
            busId: busId,
            tripId: self.tripId(for: busId),
            pyload: payload,
            reportedAtStopId: nil,
            createdAt: now,
            expiredAt: now.addingTimeInterval(Double(minutes) * 60),
            status: .pending
        );
    }

    private func send() -> Void
    {
        guard
            self.canSend,
            let busId = self.busId,
            let destinationId = self.destinationId,
            let capacity = self.capacity
        else { return; }
        let seats = self.makeReport(busId: busId, payload: .seats(self.seatLevel(capacity)));
        let destination = self.makeReport(busId: busId, payload: .destination(destinationId));

        self.onSend(seats, destination);
    }
}

#Preview
{
    NavigationStack
    {
        AddBusInfoScreen(
            selectedBusId: MockData.bus(7).id,
            destinationId: MockData.stopNamed("Campus").id,
            onSend: { seats, destination in
                print("Seats report:", seats.pyload);
                print("Destination report:", destination.pyload);
            }
        );
    }
    .environment(AppState());
}
