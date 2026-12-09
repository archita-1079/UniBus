
import SwiftUI

struct AddBusInfoScreen: View {

    @Environment(AppState.self)
    private var appState

    @Environment(\.dismiss)
    private var dismiss

    @State
    private var bus: Bus?

    @State
    private var destination: Stop?

    @State
    private var capacity: Capacity?

    @State
    private var leavesIn: LeavesIn?

    @State
    private var isSent = false

    init(bus: Bus? = nil, destination: Stop? = nil) {
        self._bus = State(initialValue: bus)
        self._destination = State(initialValue: destination)
    }

    // MARK: - Student

    private var student: User {
        appState.user ?? MockData.sampleStudent
    }

    private var profile: StudentProfile? {
        switch student.profile {
        case .student(let p):
            return p
        default:
            return nil
        }
    }

    // MARK: - Trip Information

    private var currentTrip: Trip? {

        guard let bus else {
            return nil
        }

        return MockData.todayTrips.first { trip in
            trip.busId == bus.id &&
            (trip.phase == .onTheWay || trip.phase == .boarding)
        }
    }

    private var originStopName: String? {

        guard let routeId = currentTrip?.routeId else {
            return nil
        }

        guard let route = MockData.routeById[routeId] else {
            return nil
        }

        guard let stop = MockData.stopById[route.originStopId!] else {
            return nil
        }

        return stop.name
    }

    private var agreeCount: Int {

        guard let tripId = currentTrip?.id,
              let destination else {
            return 0
        }

        return MockData.reports.filter { report in
            let matchesTrip = report.tripId == tripId

            let matchesPayload =
                report.payload == .destination(destination.id) ||
                report.payload == .confirmDestination(agrees: true)

            return matchesTrip && matchesPayload
        }.count

    }

    private var waitingStop: String? {

        guard let homeStopID = profile?.homeStopID else {
            return nil
        }

        return MockData.stopById[homeStopID]?.name
    }

    private var routeText: String {

        guard let destination else {
            return ""
        }

        guard let originStopName else {
            return destination.name
        }

        return "\(originStopName) → \(destination.name)"
    }

    // MARK: - Body

    var body: some View {

        VStack(alignment: .leading, spacing: Spacing.lg) {

            Text("Add Bus Info")
                .screenTitle()

            dropdown(
                label: "Bus*",
                icon: "bus.fill",
                value: bus.map { "Bus \($0.number)" }
            ) {

                ForEach(
                    MockData.buses.filter {
                        $0.universityId == student.university &&
                        $0.status == .active
                    }
                ) { selectedBus in

                    Button("Bus \(selectedBus.number)") {
                        bus = selectedBus
                    }
                }
            }

            dropdown(
                label: "Going to*",
                icon: "mappin.circle",
                value: destination?.name
            ) {

                ForEach(
                    MockData.stops.filter {
                        $0.universityId == student.university
                    }
                ) { stop in

                    Button(stop.name) {
                        destination = stop
                    }
                }
            }

            Text("Capacity")
                .font(AppFont.headline)

            ChoicePills(
                options: Capacity.allCases,
                title: { $0.label },
                selection: $capacity
            )

            Text("Leaves in")
                .font(AppFont.headline)

            ChoicePills(
                options: LeavesIn.allCases,
                title: { $0.label },
                selection: $leavesIn
            )

            Spacer()

            CButton(
                text: "Send report",
                type: .primary,
                action: {
                    isSent = true
                }
            )
        }
        .padding(Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationDestination(isPresented: $isSent) {
            reportDestinationView
        }
        .onAppear {

            // Pre-fill bus

            if bus == nil {

                bus = MockData.buses.first {
                    $0.universityId == student.university &&
                    $0.status == .active
                } ?? MockData.buses.first
            }

            // Pre-fill destination

            if destination == nil {

                destination = MockData.stops.first {
                    $0.universityId == student.university
                } ?? MockData.stops.first
            }

            // Default capacity

            if capacity == nil {
                capacity = .some
            }

            // Default departure time

            if leavesIn == nil {
                leavesIn = .fiveMin
            }
        }
    }

    // MARK: - Report Destination

    @ViewBuilder
    private var reportDestinationView: some View {

        if let bus, let destination {

            ReportSentScreen(
                busNumber: String(bus.number),
                destination: destination.name,
                routeText: routeText,
                agreeCount: agreeCount + 1,
                waitingStop: waitingStop,
                onDone: {
                    dismiss()
                },
                onUndo: {
                    isSent = false
                }
            )

        } else {

            VStack(spacing: Spacing.md) {

                Text("Missing info")
                    .font(AppFont.title)

                Text("Please select a bus and destination before sending.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)

                CButton(
                    text: "Back",
                    type: .primary,
                    action: {
                        isSent = false
                    }
                )
            }
            .padding(Spacing.lg)
        }
    }

    // MARK: - Dropdown

    private func dropdown<Items: View>(
        label: String,
        icon: String,
        value: String?,
        @ViewBuilder items: () -> Items
    ) -> some View {

        VStack(alignment: .leading, spacing: Spacing.xs) {

            Text(label)
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary)

            Menu {

                items()

            } label: {

                HStack(spacing: Spacing.md) {

                    Image(systemName: icon)
                        .foregroundStyle(AppColor.primary)

                    Text(value ?? "Choose")
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(
                            value == nil
                            ? AppColor.textSecondary
                            : AppColor.textPrimary
                        )

                    Spacer()

                    Image(systemName: "chevron.down")
                        .foregroundStyle(AppColor.textSecondary)
                }
                .padding(Spacing.lg)
                .overlay {

                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(
                            value == nil
                            ? AppColor.border
                            : AppColor.primary,
                            lineWidth: 1.5
                        )
                }
            }
        }
    }
}
