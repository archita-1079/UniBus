//
//  AddBusInfoScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct AddBusInfoScreen: View
{
    var body: some View
    {
        VStack
        {
            Text("Add Bus Info");
        }
    }
    
//    @Environment(AppState.self)
//    private var appState;
//    @Environment(\.dismiss)
//    private var dismiss;
//
//    @State
//    private var bus: Bus?;
//    @State
//    private var destination: Stop?;
//    @State
//    private var capacity: Capacity?;
//    @State
//    private var leavesIn: LeavesIn?;
//    @State
//    private var isSent = false;
//
//    init(bus: Bus? = nil, destination: Stop? = nil)
//    {
//        self._bus = State(initialValue: bus);
//        self._destination = State(initialValue: destination);
//    }
//
//    private var student: User
//    {
//        return self.appState.user ?? MockData.sampleStudent;
//    }
//
//    private var profile: StudentProfile?
//    {
//        switch self.student.profile
//        {
//        case .student(let p):
//            return p
//        default:
//            return nil
//        }
//    }
//
//    var body: some View
//    {
//        VStack(alignment: .leading, spacing: Spacing.lg)
//        {
//            Text("Add Bus Info")
//                .screenTitle();
//
//            self.dropdown(label: "Bus*", icon: "bus.fill", value: self.bus.map { "Bus \($0.number)" })
//            {
//                ForEach(MockData.buses.filter { $0.universityId == self.student.university && $0.status == .active })
//                { bus in
//                    Button("Bus \(bus.number)") { self.bus = bus; };
//                }
//            };
//
//            self.dropdown(label: "Going to*", icon: "mappin.circle", value: self.destination?.name)
//            {
//                ForEach(MockData.stops.filter { $0.universityId == self.student.university })
//                { stop in
//                    Button(stop.name) { self.destination = stop; };
//                }
//            };
//
//            Text("Capacity")
//                .font(AppFont.headline);
//            ChoicePills(options: Capacity.allCases, title: { $0.label }, selection: self.$capacity);
//
//            Text("Leaves in")
//                .font(AppFont.headline);
//            ChoicePills(options: LeavesIn.allCases, title: { $0.label }, selection: self.$leavesIn);
//
//            Spacer();
//
//            CButton(text: "Send report", type: .primary, action: { () -> Void in self.isSent = true });
//        }
//        .padding(Spacing.lg)
//        .background(AppColor.surface.ignoresSafeArea())
//        .navigationBarBackButtonHidden(true)
//        .toolbar(.hidden, for: .navigationBar)
//        .navigationDestination(isPresented: self.$isSent)
//        {
//            self.reportDestinationView
//        }
//        .onAppear {
//            // Pre-fill sample data so the screen works out of the box
//            if self.bus == nil {
//                // pick the first active bus for the student's university
//                self.bus = MockData.buses.first { $0.universityId == self.student.university && $0.status == .active }
//                    ?? MockData.buses.first
//            }
//            if self.destination == nil {
//                // pick a known stop name or the first stop for the student's university
//                self.destination = MockData.stops.first { $0.universityId == self.student.university }
//                    ?? MockData.stops.first
//            }
//            if self.capacity == nil { self.capacity = .some }
//            if self.leavesIn == nil { self.leavesIn = .fiveMin }
//        };
//    }
//
//    @ViewBuilder
//    private var reportDestinationView: some View
//    {
//        if let bus = self.bus, let destination = self.destination
//        {
//            // Find the current trip for this bus
//            let trip = MockData.todayTrips.first { t in
//                let isSameBus = (t.busId == bus.id)
//                let isActivePhase = (t.phase == .onTheWay || t.phase == .boarding)
//                return isSameBus && isActivePhase
//            }
//
//            // Derive origin stop name ("from") in smaller steps to help the type checker
//            let routeId: UUID? = trip?.routeId
//            let originStopId: UUID? = routeId.flatMap { rid in
//                return MockData.routeById[rid]?.originStopId
//            }
//            let from: String? = originStopId.flatMap { sid in
//                return MockData.stopById[sid]?.name
//            }
//
//            // Count agreeing reports for this trip
//            let tripId: UUID? = trip?.id
//            let agree: Int = {
//                guard let tid = tripId else { return 0 }
//                let reports = MockData.reports.filter { r in
//                    let matchesTrip = (r.tripId == tid)
//                    let matchesPayload = (r.pyload == .destination(destination.id)) || (r.pyload == .confirmDestination(agrees: true))
//                    return matchesTrip && matchesPayload
//                }
//                return reports.count
//            }()
//
//            ReportSentScreen(
//                busNumber: String(bus.number),
//                destination: destination.name,
//                routeText: from.map { "\($0) → \(destination.name)" } ?? destination.name,
//                agreeCount: agree + 1,
//                waitingStop: self.profile?.homeStopID.flatMap { MockData.stopById[$0]?.name },
//                onDone: { self.dismiss() },
//                onUndo: { self.isSent = false }
//            )
//        }
//        else
//        {
//            // Fallback when required data is missing
//            VStack(spacing: Spacing.md)
//            {
//                Text("Missing info")
//                    .font(AppFont.title)
//                Text("Please select a bus and destination before sending.")
//                    .font(AppFont.body)
//                    .foregroundStyle(AppColor.textSecondary)
//                CButton(text: "Back", type: .primary, action: { self.isSent = false })
//            }
//            .padding(Spacing.lg)
//        }
//    }
//
//    private func dropdown<Items: View>(label: String, icon: String, value: String?, @ViewBuilder items: () -> Items) -> some View
//    {
//        VStack(alignment: .leading, spacing: Spacing.xs)
//        {
//            Text(label)
//                .font(AppFont.caption)
//                .foregroundStyle(AppColor.textSecondary);
//
//            Menu
//            {
//                items();
//            } label: {
//                HStack(spacing: Spacing.md)
//                {
//                    Image(systemName: icon)
//                        .foregroundStyle(AppColor.primary);
//
//                    Text(value ?? "Choose")
//                        .font(AppFont.bodyStrong)
//                        .foregroundStyle(value == nil ? AppColor.textSecondary : AppColor.textPrimary);
//
//                    Spacer();
//
//                    Image(systemName: "chevron.down")
//                        .foregroundStyle(AppColor.textSecondary);
//                }
//                .padding(Spacing.lg)
//                .overlay(
//                    RoundedRectangle(cornerRadius: Radius.lg)
//                        .stroke(value == nil ? AppColor.border : AppColor.primary, lineWidth: 1.5)
//                );
//            }
//        }
//    }
}
