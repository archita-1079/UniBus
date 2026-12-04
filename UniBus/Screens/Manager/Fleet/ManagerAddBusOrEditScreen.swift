//
//  AddBusScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

<<<<<<< HEAD:UniBus/Screens/Manager/Fleet/ManagerAddBusOrEditScreen.swift
/// Manager: add a new bus to the fleet.
struct ManagerAddBusScreen: View
=======
import SwiftUI
struct AddBusScreen: View
>>>>>>> main:UniBus/Screens/Manager/AddBusScreen.swift
{
    
    let drivers: [Driver];
   
    let pickupSpots: [PickupSpot];
    
    let universityId: University.ID;
    
    var onSave: (Bus) -> Void;

    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var number = "";
    @State
    private var registration = "";
    @State
    private var model = "";
    @State
    private var driverId: Driver.ID?;
    @State
    private var selectedSpots: Set<PickupSpot.ID> = [];

    init(
        drivers: [Driver] = MockData.drivers.filter { $0.universityId == MockData.geuID && $0.isActive },
        pickupSpots: [PickupSpot] = MockData.pickupSpots.filter { $0.universityId == MockData.geuID && $0.isActive },
        universityId: University.ID = MockData.geuID,
        onSave: @escaping (Bus) -> Void = { _ in }
    )
    {
        self.drivers = drivers;
        self.pickupSpots = pickupSpots;
        self.universityId = universityId;
        self.onSave = onSave;
    }

    private var selectedDriver: Driver?
    {
        return self.drivers.first(where: { $0.id == self.driverId });
    }
    private var busNumber: Int?
    {
        return Int(self.trimmed(self.number).filter(\.isNumber));
    }

    private var canSave: Bool
    {
        return self.busNumber != nil && !self.trimmed(self.registration).isEmpty;
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Add Bus")
                .font(AppFont.largeTitle);

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    CTextField(
                        title: "Bus number*",
                        placeholder: "Bus 31",
                        isSecure: false,
                        text: self.$number,
                        keyboardType: .default,
                        icon: "bus"
                    );

                    CTextField(
                        title: "Registration number*",
                        placeholder: "UK07 JK 7788",
                        isSecure: false,
                        text: self.$registration,
                        keyboardType: .asciiCapable
                    );

                    CTextField(
                        title: "Model",
                        placeholder: "Tata Starbus",
                        isSecure: false,
                        text: self.$model,
                        keyboardType: .default
                    );

                    self.driverMenu;

                    self.pickupSection;
                }
                .padding(.bottom, Spacing.lg);
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively);

            CButton(
                text: "Save bus",
                type: .primary,
                action: { () -> Void in self.save() }
            )
            .disabled(!self.canSave);
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar);
    }
    private var driverMenu: some View
    {
        VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text("Driver")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);

            Menu
            {
                Button("No driver") { self.driverId = nil; };

                ForEach(self.drivers)
                { driver in
                    Button(driver.name) { self.driverId = driver.id; };
                }
            } label: {
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: "person")
                        .foregroundStyle(AppColor.primary);

                    Text(self.selectedDriver?.name ?? "Select driver")
                        .font(AppFont.body)
                        .foregroundStyle(self.selectedDriver == nil ? AppColor.textSecondary : AppColor.textPrimary);

                    Spacer();

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColor.textSecondary);
                }
                .padding(Spacing.lg)
                .background(AppColor.background)
                .cornerRadius(Radius.lg);
            }
        }
    }
    private var pickupSection: some View
    {
        VStack(alignment: .leading, spacing: Spacing.sm)
        {
            Text("PICKUP SPOTS · OPTIONAL")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);

            ScrollView(.horizontal)
            {
                HStack(spacing: Spacing.sm)
                {
                    ForEach(self.pickupSpots)
                    { spot in
                        self.spotPill(spot);
                    }
                }
            }
            .scrollIndicators(.hidden);
        }
    }

    private func spotPill(_ spot: PickupSpot) -> some View
    {
        let isSelected = self.selectedSpots.contains(spot.id);

        return Button
        {
            if isSelected
            {
                self.selectedSpots.remove(spot.id);
            }
            else
            {
                self.selectedSpots.insert(spot.id);
            }
        } label: {
            Text(spot.name)
                .font(isSelected ? AppFont.bodyStrong : AppFont.body)
                .lineLimit(1)
                .foregroundStyle(isSelected ? AppColor.surface : AppColor.textPrimary)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(isSelected ? AppColor.primary : AppColor.surface)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : AppColor.border, lineWidth: 1)
                );
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : []);
    }

    private func trimmed(_ text: String) -> String
    {
        return text.trimmingCharacters(in: .whitespaces);
    }

    private func save() -> Void
    {
        guard let number = self.busNumber else { return }

        let modelText = self.trimmed(self.model);
        let spotId = self.pickupSpots.first(where: { self.selectedSpots.contains($0.id) })?.id;

        self.onSave(Bus(
            id: Bus.ID(),
            universityId: self.universityId,
            number: number,
            plateNumber: self.trimmed(self.registration).uppercased(),
            model: modelText.isEmpty ? nil : modelText,
            defaultDriverId: self.driverId,
            pickupSpotId: spotId,
            status: .active
        ));
    }
}

#Preview
{
    NavigationStack
    {
<<<<<<< HEAD:UniBus/Screens/Manager/Fleet/ManagerAddBusOrEditScreen.swift
        ManagerAddBusScreen(
            drivers: [
                .init(id: UUID(), name: "Ramesh Kumar"),
                .init(id: UUID(), name: "Suresh Negi")
            ],
            pickupSpots: ["Gate 2", "Ground", "Hill University", "Deemed"]
        );
=======
    
        AddBusScreen(onSave: { bus in
            print("New bus:", bus.number, bus.plateNumber, bus.model ?? "-");
        });
>>>>>>> main:UniBus/Screens/Manager/AddBusScreen.swift
    }
}
