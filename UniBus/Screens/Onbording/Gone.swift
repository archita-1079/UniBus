//
//  Gone.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import SwiftUI

struct NextBusItem: Identifiable
{
    let bus: Bus;
    let state: BusLiveState;
    var routeText: String? = nil;
    var pickupSpot: PickupSpot? = nil;
    
    var id: Bus.ID { return self.bus.id; }
}

extension NextBusItem
{
    init(bus: Bus, trip: Trip?, routeText: String? = nil, pickupSpot: PickupSpot? = nil)
    {
        let state: BusLiveState;
        
        if bus.status == .service
        {
            state = .inService;
        }
        else if let trip = trip
        {
            switch(trip.phase)
            {
            case .onTheWay:
                state = .onTheWay;
            case .schedules, .boarding:
                let parts = Calendar.current.dateComponents([.hour, .minute], from: trip.scheduledDeparture);
                state = .departs(TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0));
            case .completed, .cancelled:
                state = .idle;
            }
        }
        else
        {
            state = .idle;
        }
        
        self.init(bus: bus, state: state, routeText: routeText, pickupSpot: pickupSpot);
    }
    
    var cardStatus: Status?
    {
        switch(self.state)
        {
        case .onTheWay:
            return .ontheway;
        case .departs:
            return .boarding;
        case .idle, .inService:
            return nil;
        }
    }
    
    var departureTime: TimeOfDay?
    {
        if case .departs(let time) = self.state { return time; }
        return nil;
    }
}

struct TripFinishedScreen: View
{
    let bus: Bus;
    let trip: Trip;
    let destination: Stop?;
    let nextBuses: [NextBusItem];
    
    var onTrack: (NextBusItem) -> Void;
    
    var onReminderChange: (Bool) -> Void;
    
    @State
    private var remindMe: Bool;
    
    init(
        bus: Bus,
        trip: Trip,
        destination: Stop? = nil,
        nextBuses: [NextBusItem] = [],
        departureReminders: Bool = true,
        onTrack: @escaping (NextBusItem) -> Void = { _ in },
        onReminderChange: @escaping (Bool) -> Void = { _ in }
    )
    {
        self.bus = bus;
        self.trip = trip;
        self.destination = destination;
        self.nextBuses = nextBuses;
        self.onTrack = onTrack;
        self.onReminderChange = onReminderChange;
        self._remindMe = State(initialValue: departureReminders);
    }
    
    private var upcomingBuses: [NextBusItem]
    {
        return self.nextBuses.filter { $0.cardStatus != nil };
    }
    
    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            self.header;
            
            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.md)
                {
                    self.statusCard;
                    
                    Text(self.sectionTitle)
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(AppColor.textSecondary);
                    
                    if self.upcomingBuses.isEmpty
                    {
                        Text("No upcoming buses right now.")
                            .font(AppFont.body)
                            .foregroundStyle(AppColor.textSecondary);
                    }
                    
                    ForEach(self.upcomingBuses)
                    { item in
                        self.busRow(item);
                    }
                    
                    self.reminderCard;
                }
            }
            .scrollIndicators(.hidden);
        }
        .padding(Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: self.remindMe)
        { _, newValue in
            self.onReminderChange(newValue);
        }
    }
   
    private var header: some View
    {
        ZStack
        {
            Text(self.busTitle(self.bus))
                .font(AppFont.headline)
                .foregroundStyle(AppColor.navy);
            
            HStack
            {
                Spacer();
                
                ShareLink(item: self.shareText)
                {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppColor.navy)
                        .frame(width: 40, height: 40)
                        .background(AppColor.background)
                        .clipShape(Circle());
                }
            }
        }
    }
    
    private var statusCard: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            Image(systemName: self.trip.phase == .cancelled ? "xmark" : "checkmark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppColor.textSecondary)
                .frame(width: 50, height: 50)
                .background(AppColor.border)
                .clipShape(Circle());
            
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                Text(self.statusTitle)
                    .font(AppFont.title)
                    .foregroundStyle(AppColor.navy);
                
                if !self.tripSummary.isEmpty
                {
                    Text(self.tripSummary)
                        .font(AppFont.body)
                        .foregroundStyle(AppColor.textSecondary);
                }
            }
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.background)
        .cornerRadius(Radius.xl);
    }
    
    private func busRow(_ item: NextBusItem) -> some View
    {
        Button {
            self.onTrack(item);
        } label: {
            BusCard(
                busNumber: item.bus.number,
                busStatus: item.cardStatus ?? .gone,
                time: item.departureTime,
                pickUp: item.pickupSpot?.name,
                route: item.routeText ?? ""
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Track \(self.busTitle(item.bus))");
    }
    
    // next bus reminder --> toggle
    private var reminderCard: some View
    {
        HStack
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Remind me before the next bus")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.navy);
                
                Text("Based on your saved timings")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            Spacer();
            
            Toggle("", isOn: self.$remindMe)
                .labelsHidden()
                .tint(AppColor.primary);
        }
        .padding(Spacing.lg)
        .background(AppColor.primaryTint)
        .cornerRadius(Radius.lg);
    }
    
    // for bus name on next bus list
    private func busTitle(_ bus: Bus) -> String
    {
        return String(format: "Bus %02d", bus.number);
    }
    
    private var statusTitle: String
    {
        switch(self.trip.phase)
        {
        case .cancelled:
            return "This trip was cancelled";
        default:
            return "This trip has finished";
        }
    }
    
    // for trip summary
    private var tripSummary: String
    {
        var parts: [String] = [];
        
        if let left = self.trip.actualDeparture
        {
            parts.append("Left \(self.timeText(left))");
        }
        
        if let arrived = self.trip.actualArrival
        {
            let place = self.destination.map { " \($0.name)" } ?? "";
            parts.append("Reached\(place) \(self.timeText(arrived))");
        }
        
        return parts.joined(separator: " · ");
    }
    
    private var sectionTitle: String
    {
        return self.trip.direction == .toCampus ? "Next buses to Campus" : "Next buses from Campus";
    }
    
    private var shareText: String
    {
        return "\(self.busTitle(self.bus)): \(self.statusTitle). \(self.tripSummary)";
    }
    
    private func timeText(_ date: Date) -> String
    {
        return date.formatted(date: .omitted, time: .shortened);
    }
    

}


private struct TripFinishedSample
{
    let bus: Bus;
    let trip: Trip;
    let destination: Stop;
    let nextBuses: [NextBusItem];
    
    init()
    {
        let university = EntityID<University>();
        
        func time(_ hour: Int, _ minute: Int) -> Date
        {
            return Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date();
        }
        
        let bus = Bus(id: EntityID(), universityId: university, number: 7, plateNumber: "UK07 AB 3456", status: .active);
        let bus12 = Bus(id: EntityID(), universityId: university, number: 12, plateNumber: "UK07 CD 1122", status: .active);
        let bus18 = Bus(id: EntityID(), universityId: university, number: 18, plateNumber: "UK07 EF 2233", status: .active);
        let hill = PickupSpot(id: EntityID(), universityId: university, name: "Hill University", isActive: true);
        
        self.bus = bus;
        self.destination = Stop(id: EntityID(), universityId: university, name: "Dharampur", kind: .stop);
        self.trip = Trip(
            id: EntityID(),
            universityId: university,
            day: CalendarDay(),
            busId: bus.id,
            direction: .fromCampus,
            source: .official,
            scheduledDeparture: time(11, 0),
            actualDeparture: time(11, 0),
            actualArrival: time(11, 52),
            phase: .completed,
            reportCount: 0
        );
        self.nextBuses = [
            NextBusItem(bus: bus12, state: .onTheWay, routeText: "Campus → Dharampur"),
            NextBusItem(bus: bus18, state: .departs(TimeOfDay(hour: 7, minute: 30)), pickupSpot: hill)
        ];
    }
}

#Preview
{
    let sample = TripFinishedSample();
    
    TripFinishedScreen(
        bus: sample.bus,
        trip: sample.trip,
        destination: sample.destination,
        nextBuses: sample.nextBuses
    )
}
