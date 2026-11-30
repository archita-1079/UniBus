//
//  AddBusInfoScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
//


import SwiftUI

/// A student reports which bus is here, where it's going, and how full it is.
struct AddBusInfoScreen: View
{
    /// One choice in the Bus menu. Build these from your Fleet list.
    struct BusOption: Identifiable, Hashable
    {
        let id: UUID;
        let number: String;
    }
    
    let buses: [BusOption];
    let destinations: [String];
    var onSend: (BusReport) -> Void;

    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var busId: UUID?;
    @State
    private var destination: String?;
    @State
    private var capacity: Capacity?;
    @State
    private var leavesIn: LeavesIn?;

    init(
        buses: [BusOption],
        destinations: [String],
        selectedBusId: UUID? = nil,
        destination: String? = nil,
        onSend: @escaping (BusReport) -> Void = { _ in }
    )
    {
        self.buses = buses;
        self.destinations = destinations;
        self.onSend = onSend;
        self._busId = State(initialValue: selectedBusId);
        self._destination = State(initialValue: destination);
    }

    private var selectedBus: BusOption?
    {
        return self.buses.first(where: { $0.id == self.busId });
    }

    private var canSend: Bool
    {
        return self.busId != nil && self.destination != nil && self.capacity != nil && self.leavesIn != nil;
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Add Bus Info")
                .font(AppFont.largeTitle);

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    self.menuField(
                        label: "Bus*",
                        icon: "bus.fill",
                        value: self.selectedBus.map { "Bus \($0.number)" },
                        placeholder: "Choose a bus"
                    )
                    {
                        ForEach(self.buses)
                        { bus in
                            Button("Bus \(bus.number)") { self.busId = bus.id; };
                        }
                    };

                    self.menuField(
                        label: "Going to*",
                        icon: "mappin.circle",
                        value: self.destination,
                        placeholder: "Choose a destination"
                    )
                    {
                        ForEach(self.destinations, id: \.self)
                        { place in
                            Button(place) { self.destination = place; };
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
            .disabled(!self.canSend);
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar);
    }

    // MARK: - Pieces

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

    // MARK: - Actions

    private func send() -> Void
    {
        guard
            let busId = self.busId,
            let destination = self.destination,
            let capacity = self.capacity,
            let leavesIn = self.leavesIn
        else { return; }

        self.onSend(BusReport(
            fleetId: busId,
            destination: destination,
            capacity: capacity,
            leavesIn: leavesIn,
            reportedAt: Date()
        ));
    }
}

#Preview
{
    let buses = ["18", "24", "31"].map { AddBusInfoScreen.BusOption(id: UUID(), number: $0) };
    
    return NavigationStack
    {
        AddBusInfoScreen(
            buses: buses,
            destinations: ["Campus", "Dharampur", "ISBT"],
            selectedBusId: buses[1].id,
            destination: "Campus"
        );
    }
}
