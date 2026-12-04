
//
//  busDetailScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
import SwiftUI

struct BusBoardingDetailScreen: View
{
    struct StopRow: Identifiable, Hashable
    {
        let id: String;
        let name: String;
        let timeText: String;
        let isBoarding: Bool;
        let isYourStop: Bool;
    }

    let busNumber: String;
    let leavesAtText: String;
    let pickupSpot: String;
    let stops: [StopRow];
    let seatsReportedAt: Date?;
    let destinationQuestion: String?;
    let agreeCount: Int;
    let now: Date;

    var onReportSeats: (Capacity) -> Void;
    var onAnswerDestination: (Bool) -> Void;
    var onOpenPickup: () -> Void;

    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var seats: Capacity?;
    @State
    private var hasAnswered = false;

    init(
        busNumber: String,
        leavesAtText: String,
        pickupSpot: String,
        stops: [StopRow],
        seats: Capacity?,
        seatsReportedAt: Date?,
        destinationQuestion: String?,
        agreeCount: Int,
        now: Date = Date(),
        onReportSeats: @escaping (Capacity) -> Void = { _ in },
        onAnswerDestination: @escaping (Bool) -> Void = { _ in },
        onOpenPickup: @escaping () -> Void = {}
    )
    {
        self.busNumber = busNumber;
        self.leavesAtText = leavesAtText;
        self.pickupSpot = pickupSpot;
        self.stops = stops;
        self._seats = State(initialValue: seats);
        self.seatsReportedAt = seatsReportedAt;
        self.destinationQuestion = destinationQuestion;
        self.agreeCount = agreeCount;
        self.now = now;
        self.onReportSeats = onReportSeats;
        self.onAnswerDestination = onAnswerDestination;
        self.onOpenPickup = onOpenPickup;
    }

    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            self.header;

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    self.boardingCard;
                    self.pickupRow;
                    self.stopList;
                    self.seatsSection;

                    if let destination = self.destinationQuestion, !self.hasAnswered
                    {
                        self.destinationCard(destination)
                            .transition(.opacity);
                    }
                }
                .padding(.bottom, Spacing.lg);
            }
            .scrollIndicators(.hidden);
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.sm)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .animation(.easeInOut(duration: 0.2), value: self.hasAnswered);
    }

    private var header: some View
    {
        ZStack
        {
            Text("Bus \(self.busNumber)")
                .font(AppFont.title)
                .foregroundStyle(AppColor.textPrimary);

            HStack
            {
                Spacer();

                ShareLink(item: "Bus \(self.busNumber) leaves \(self.pickupSpot) about \(self.leavesAtText)")
                {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColor.navy)
                        .frame(width: 36, height: 36)
                        .background(AppColor.background)
                        .clipShape(Circle());
                }
                .accessibilityLabel("Share");
            }
        }
    }
    private var boardingCard: some View
    {
        VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text("Boarding now")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.navy.opacity(0.7));

            Text("Leaves about \(self.leavesAtText)")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColor.navy)
                .minimumScaleFactor(0.8)
                .lineLimit(1);
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.accent.opacity(0.35))
        .cornerRadius(Radius.xl);
    }


    private var pickupRow: some View
    {
        Button
        {
            self.onOpenPickup();
        } label: {
            HStack(spacing: Spacing.md)
            {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColor.navy)
                    .frame(width: 44, height: 44)
                    .background(AppColor.accent)
                    .clipShape(Circle());

                Text("Pickup spot · \(self.pickupSpot)")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.textPrimary);

                Spacer();

                Image(systemName: "figure.walk")
                    .foregroundStyle(AppColor.primary);
            }
            .padding(Spacing.md)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(AppColor.border, lineWidth: 1)
            );
        }
        .buttonStyle(.plain);
    }

    private var stopList: some View
    {
        VStack(spacing: Spacing.md)
        {
            ForEach(self.stops)
            { stop in
                HStack(spacing: Spacing.md)
                {
                    self.dot(for: stop)
                        .frame(width: 18);

                    Text(stop.isBoarding ? "Board here · \(stop.name)" : stop.name)
                        .font(stop.isBoarding || stop.isYourStop ? AppFont.bodyStrong : AppFont.body)
                        .foregroundStyle(AppColor.textPrimary);

                    Spacer();

                    if stop.isYourStop
                    {
                        Text("Your stop")
                            .font(AppFont.captionStrong)
                            .foregroundStyle(AppColor.surface)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xs)
                            .background(AppColor.primary)
                            .clipShape(Capsule());
                    }

                    Text(stop.isBoarding ? stop.timeText : "~\(stop.timeText)")
                        .font(AppFont.body)
                        .foregroundStyle(AppColor.textSecondary)
                        .monospacedDigit();
                }
            }
        }
    }

    @ViewBuilder
    private func dot(for stop: StopRow) -> some View
    {
        if stop.isBoarding
        {
            Circle()
                .fill(AppColor.accent)
                .overlay(Circle().stroke(AppColor.navy, lineWidth: 2))
                .frame(width: 16, height: 16);
        }
        else if stop.isYourStop
        {
            Circle()
                .fill(AppColor.primary)
                .frame(width: 16, height: 16);
        }
        else
        {
            Circle()
                .stroke(AppColor.textSecondary, lineWidth: 1.5)
                .frame(width: 10, height: 10);
        }
    }


    private var seatsSection: some View
    {
        VStack(alignment: .leading, spacing: Spacing.sm)
        {
            HStack
            {
                Text("Seats")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary);

                Spacer();

                if let date = self.seatsReportedAt
                {
                    Text(Self.relativeText(for: date, now: self.now))
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
            }

            ChoicePills(
                options: Capacity.allCases,
                title: { $0.label },
                selection: self.$seats,
                onSelect: { capacity in self.onReportSeats(capacity); }
            );
        }
    }
    private func destinationCard(_ destination: String) -> some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Heading to \(destination)?")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary);

                Text(self.agreeCount == 1 ? "1 student agrees" : "\(self.agreeCount) students agree")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }

            HStack(spacing: Spacing.sm)
            {
                CButton(
                    text: "Yes",
                    type: .primary,
                    action: { () -> Void in self.answer(true) }
                );

                Button
                {
                    self.answer(false);
                } label: {
                    Text("No, elsewhere")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                        .padding(Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(AppColor.surface)
                        .cornerRadius(Radius.lg)
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.lg)
                                .stroke(AppColor.border, lineWidth: 1)
                        );
                }
                .buttonStyle(.plain);
            }
        }
        .padding(Spacing.lg)
        .background(AppColor.accent.opacity(0.12))
        .cornerRadius(Radius.xl)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.xl)
                .stroke(AppColor.accent.opacity(0.5), lineWidth: 1)
        );
    }

    private func answer(_ isYes: Bool) -> Void
    {
        self.hasAnswered = true;
        self.onAnswerDestination(isYes);
    }

    private static func relativeText(for date: Date, now: Date) -> String
    {
        if now.timeIntervalSince(date) < 60 { return "Just now"; }
        let formatter = RelativeDateTimeFormatter();
        formatter.unitsStyle = .short;
        return formatter.localizedString(for: date, relativeTo: now);
    }
}

extension BusBoardingDetailScreen
{
    init(
        trip: Trip,
        student: User? = MockData.sampleStudent,
        onReportSeats: @escaping (Capacity) -> Void = { _ in },
        onAnswerDestination: @escaping (Bool) -> Void = { _ in },
        onOpenPickup: @escaping () -> Void = {}
    )
    {
        let bus = MockData.busById[trip.busId];
        let route = trip.routeId.flatMap { MockData.routeById[$0] };
        let destination = route?.destinationStopId.flatMap { MockData.stopById[$0] };

        var homeStopId: Stop.ID? = nil;
        if let student = student, case .student(let profile) = student.profile
        {
            homeStopId = profile.homeStopID;
        }
        let orderedStops = (route?.stops ?? []).sorted { $0.sequence < $1.sequence };
        let rows = orderedStops.enumerated().map { (index, routeStop) -> StopRow in
            let time = trip.scheduledDeparture.addingTimeInterval(Double(routeStop.offsetMinutes) * 60);
            return StopRow(
                id: routeStop.stopId.description,
                name: MockData.stopById[routeStop.stopId]?.name ?? "Unknown stop",
                timeText: Self.timeText(time),
                isBoarding: index == 0,
                isYourStop: routeStop.stopId == homeStopId
            );
        };
        let agree = MockData.reports.filter { report in
            guard report.tripId == trip.id, report.status != .expired, report.status != .disputed else { return false }
            switch(report.pyload)
            {
            case .destination(let stopId):
                return stopId == destination?.id;
            case .confirmDestination(let agrees):
                return agrees;
            case .confirmRoute(_, let agrees):
                return agrees;
            case .seats:
                return false;
            }
        }.count;

        self.init(
            busNumber: String(format: "%02d", bus?.number ?? 0),
            leavesAtText: Self.timeText(trip.scheduledDeparture),
            pickupSpot: MockData.pickupSpots.first(where: { $0.id == trip.pickupSpotId })?.name ?? "Not set",
            stops: rows,
            seats: trip.seatLevel.map { Self.capacity($0) },
            seatsReportedAt: trip.seatLevelUpdatedAt,
            destinationQuestion: destination?.name,
            agreeCount: agree,
            now: MockClock.now,
            onReportSeats: onReportSeats,
            onAnswerDestination: onAnswerDestination,
            onOpenPickup: onOpenPickup
        );
    }
    private static func timeText(_ date: Date) -> String
    {
        let formatter = DateFormatter();
        formatter.calendar = MockClock.calendar;
        formatter.timeZone = MockClock.calendar.timeZone;
        formatter.dateFormat = "h:mm a";
        return formatter.string(from: date);
    }

    private static func capacity(_ level: SeatLevel) -> Capacity
    {
        switch(level)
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
    static var sampleBoardingTrips: [Trip]
    {
        return MockData.todayTrips.filter {
            $0.universityId == MockData.geuID && $0.phase == .boarding && $0.routeId != nil
        };
    }
}

#Preview("Sample values")
{
    let stops: [BusBoardingDetailScreen.StopRow] = [
        .init(id: "1", name: "Ground", timeText: "4:20 PM", isBoarding: true, isYourStop: false),
        .init(id: "2", name: "ISBT", timeText: "4:38 PM", isBoarding: false, isYourStop: false),
        .init(id: "3", name: "Rispana", timeText: "4:50 PM", isBoarding: false, isYourStop: false),
        .init(id: "4", name: "Rajpur Road", timeText: "4:58 PM", isBoarding: false, isYourStop: true),
        .init(id: "5", name: "Dharampur", timeText: "5:05 PM", isBoarding: false, isYourStop: false)
    ];

    return NavigationStack
    {
        BusBoardingDetailScreen(
            busNumber: "18",
            leavesAtText: "4:20 PM",
            pickupSpot: "Ground",
            stops: stops,
            seats: .some,
            seatsReportedAt: Date().addingTimeInterval(-180),
            destinationQuestion: "Dharampur",
            agreeCount: 4
        );
    }
}

#Preview("MockData · first boarding bus")
{
    NavigationStack
    {
        if let trip = BusBoardingDetailScreen.sampleBoardingTrips.first
        {
            BusBoardingDetailScreen(
                trip: trip,
                onReportSeats: { capacity in print("Seats:", capacity.label); },
                onAnswerDestination: { agrees in print("Agrees:", agrees); }
            );
        }
        else
        {
            Text("No boarding trips in MockData");
        }
    }
}

#Preview("MockData · Bus 22 (crowd reported)")
{

    NavigationStack
    {
        if let trip = MockData.crowdReportedTrips.first(where: { $0.busId == MockData.bus(22).id && $0.day == MockClock.today })
        {
            BusBoardingDetailScreen(trip: trip);
        }
    }
}
