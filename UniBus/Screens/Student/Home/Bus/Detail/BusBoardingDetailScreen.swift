//
//  BusBoardingDetailScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct BusBoardingDetailScreen: View
{
    let trip: Trip;

    @Environment(AppState.self)
    private var appState;
    @State
    private var seats: Capacity?;
    @State
    private var hasAnswered = false;

    init(trip: Trip)
    {
        self.trip = trip;
        self._seats = State(initialValue: Capacity.allCases.first { "\($0)" == trip.seatLevel?.rawValue });
    }

    var body: some View
    {
        let bus = MockData.busById[self.trip.busId]?.number ?? 0;
        let route = self.trip.routeId.flatMap { MockData.routeById[$0] };
        let stops = (route?.stops ?? []).sorted { $0.sequence < $1.sequence };
        let destination = route?.destinationStopId.flatMap { MockData.stopById[$0] };
        let pickup = MockData.pickupSpots.first { $0.id == self.trip.pickupSpotId }?.name ?? "Not set";
        let myStopId: Stop.ID? = if case .student(let profile) = (self.appState.user ?? MockData.sampleStudent).profile { profile.homeStopID } else { nil };
        let leavesAt = self.trip.scheduledDeparture.formatted(date: .omitted, time: .shortened);

        VStack(spacing: Spacing.md)
        {
            ZStack
            {
                Text("Bus \(bus)")
                    .font(AppFont.title);

                HStack
                {
                    BackButton();
                    Spacer();
                    ShareLink(item: "Bus \(bus) leaves \(pickup) about \(leavesAt)")
                    {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppColor.navy)
                            .frame(width: 36, height: 36)
                            .background(AppColor.background, in: Circle());
                    }
                }
            }

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    VStack(alignment: .leading, spacing: Spacing.xs)
                    {
                        Text("Boarding now")
                            .font(AppFont.captionStrong)
                            .opacity(0.7);
                        Text("Leaves about \(leavesAt)")
                            .font(.system(size: 28, weight: .bold))
                            .minimumScaleFactor(0.8)
                            .lineLimit(1);
                    }
                    .foregroundStyle(AppColor.navy)
                    .padding(Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppColor.accent.opacity(0.35), in: RoundedRectangle(cornerRadius: Radius.xl));

                    HStack(spacing: Spacing.md)
                    {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColor.navy)
                            .frame(width: 44, height: 44)
                            .background(AppColor.accent, in: Circle());
                        Text("Pickup spot · \(pickup)")
                            .font(AppFont.bodyStrong);
                        Spacer();
                        Image(systemName: "figure.walk")
                            .foregroundStyle(AppColor.primary);
                    }
                    .padding(Spacing.md)
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(AppColor.border));

                    VStack(spacing: Spacing.md)
                    {
                        ForEach(Array(stops.enumerated()), id: \.element.stopId)
                        { index, stop in
                            let isBoarding = index == 0;
                            let isMine = stop.stopId == myStopId;
                            let name = MockData.stopById[stop.stopId]?.name ?? "Unknown stop";
                            let time = self.trip.scheduledDeparture.addingTimeInterval(Double(stop.offsetMinutes) * 60).formatted(date: .omitted, time: .shortened);

                            HStack(spacing: Spacing.md)
                            {
                                Circle()
                                    .fill(isBoarding ? AppColor.accent : (isMine ? AppColor.primary : .clear))
                                    .overlay(Circle().stroke(isBoarding ? AppColor.navy : (isMine ? .clear : AppColor.textSecondary), lineWidth: isBoarding ? 2 : 1.5))
                                    .frame(width: isBoarding || isMine ? 16 : 10, height: isBoarding || isMine ? 16 : 10)
                                    .frame(width: 18);
                                Text(isBoarding ? "Board here · \(name)" : name)
                                    .font(isBoarding || isMine ? AppFont.bodyStrong : AppFont.body);
                                Spacer();
                                if isMine
                                {
                                    Text("Your stop")
                                        .font(AppFont.captionStrong)
                                        .foregroundStyle(AppColor.surface)
                                        .padding(.horizontal, Spacing.sm)
                                        .padding(.vertical, Spacing.xs)
                                        .background(AppColor.primary, in: Capsule());
                                }
                                Text(isBoarding ? time : "~\(time)")
                                    .font(AppFont.body)
                                    .foregroundStyle(AppColor.textSecondary)
                                    .monospacedDigit();
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: Spacing.sm)
                    {
                        HStack
                        {
                            Text("Seats")
                                .font(AppFont.headline);
                            Spacer();
                            if let date = self.trip.seatLevelUpdatedAt
                            {
                                Text(RelativeDateTimeFormatter().localizedString(for: date, relativeTo: MockClock.now))
                                    .font(AppFont.caption)
                                    .foregroundStyle(AppColor.textSecondary);
                            }
                        }
                        ChoicePills(options: Capacity.allCases, title: { $0.label }, selection: self.$seats);
                    }

                    if let destination, !self.hasAnswered
                    {
                        let agreeCount = MockData.reports.filter {
                            $0.tripId == self.trip.id && ($0.pyload == .destination(destination.id) || $0.pyload == .confirmDestination(agrees: true))
                        }.count;

                        VStack(alignment: .leading, spacing: Spacing.md)
                        {
                            VStack(alignment: .leading, spacing: 2)
                            {
                                Text("Heading to \(destination.name)?")
                                    .font(AppFont.headline);
                                Text("\(agreeCount) students agree")
                                    .font(AppFont.caption)
                                    .foregroundStyle(AppColor.textSecondary);
                            }

                            HStack(spacing: Spacing.sm)
                            {
                                CButton(text: "Yes", type: .primary, action: { () -> Void in self.hasAnswered = true });
                                Button("No, elsewhere") { self.hasAnswered = true; }
                                    .font(AppFont.headline)
                                    .padding(Spacing.lg)
                                    .frame(maxWidth: .infinity)
                                    .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
                                    .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(AppColor.border))
                                    .buttonStyle(.plain);
                            }
                        }
                        .padding(Spacing.lg)
                        .background(AppColor.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.xl))
                        .overlay(RoundedRectangle(cornerRadius: Radius.xl).stroke(AppColor.accent.opacity(0.5)));
                    }
                }
            }
            .scrollIndicators(.hidden);
        }
        .foregroundStyle(AppColor.textPrimary)
        .padding(.horizontal, Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .animation(.easeInOut(duration: 0.2), value: self.hasAnswered);
    }
}

#Preview
{
    NavigationStack
    {
        if let trip = MockData.todayTrips.first(where: { $0.phase == .boarding && $0.routeId != nil })
        {
            BusBoardingDetailScreen(trip: trip);
        }
    }
    .environment(AppState());
}
