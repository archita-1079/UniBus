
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
    private var capacity: Capacity? = .some;
    @State
    private var leavesIn: LeavesIn? = .fiveMin;
    @State
    private var isSent = false;

    var body: some View
    {
        let university = (self.appState.user ?? MockData.sampleStudent).university;
        let buses = MockData.buses.filter { $0.universityId == university && $0.status == .active };
        let stops = MockData.stops.filter { $0.universityId == university };

        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Add Bus Info")
                .screenTitle();

            Text("Bus*")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);

            Menu
            {
                Picker("Bus", selection: self.$bus)
                {
                    ForEach(buses)
                    { bus in
                        Text("Bus \(bus.number)").tag(Bus?.some(bus));
                    }
                }
            } label: {
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: "bus.fill")
                        .foregroundStyle(AppColor.primary);
                    Text(self.bus.map { "Bus \($0.number)" } ?? "Choose")
                        .foregroundStyle(self.bus == nil ? AppColor.textSecondary : AppColor.textPrimary);
                    Spacer();
                    Image(systemName: "chevron.down")
                        .foregroundStyle(AppColor.textSecondary);
                }
                .font(AppFont.bodyStrong)
                .padding(Spacing.lg)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(AppColor.border));
            }

            Text("Going to*")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);

            Menu
            {
                Picker("Destination", selection: self.$destination)
                {
                    ForEach(stops)
                    { stop in
                        Text(stop.name).tag(Stop?.some(stop));
                    }
                }
            } label: {
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: "mappin.circle")
                        .foregroundStyle(AppColor.primary);
                    Text(self.destination?.name ?? "Choose")
                        .foregroundStyle(self.destination == nil ? AppColor.textSecondary : AppColor.textPrimary);
                    Spacer();
                    Image(systemName: "chevron.down")
                        .foregroundStyle(AppColor.textSecondary);
                }
                .font(AppFont.bodyStrong)
                .padding(Spacing.lg)
                .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(AppColor.border));
            }

            Text("Capacity")
                .font(AppFont.headline);

            ChoicePills(options: Capacity.allCases, title: { $0.label }, selection: self.$capacity);

            Text("Leaves in")
                .font(AppFont.headline);

            ChoicePills(options: LeavesIn.allCases, title: { $0.label }, selection: self.$leavesIn);

            Spacer();

            CButton(text: "Send report", type: .primary, action: { () -> Void in self.isSent = true })
                .disabled(self.bus == nil || self.destination == nil);
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationDestination(isPresented: self.$isSent)
        {
            if let bus = self.bus, let destination = self.destination
            {
                ReportSentScreen(
                    busNumber: String(bus.number),
                    destination: destination.name,
                    routeText: destination.name,
                    agreeCount: 1,
                    waitingStop: nil,
                    onDone: { () -> Void in self.dismiss() },
                    onUndo: { () -> Void in self.isSent = false }
                );
            }
        }
    }
}

#Preview
{
    NavigationStack
    {
        AddBusInfoScreen()
    }
    .environment(AppState());
}
