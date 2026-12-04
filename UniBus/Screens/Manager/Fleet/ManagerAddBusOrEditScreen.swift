//
//  AddBusScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
import SwiftUI

/// Manager: add a new bus to the fleet.
struct ManagerAddBusScreen: View
{
    /// One choice in the Driver menu. Build these from your Driver list.
    struct DriverOption: Identifiable, Hashable
    {
        let id: UUID;
        let name: String;
    }

    /// What "Save bus" sends back. Turn this into your Fleet model.
    struct NewBus
    {
        let number: String;
        let registration: String;
        let model: String?;
        let driverId: UUID?;
        let pickupSpots: [String];
    }

    let drivers: [DriverOption];
    let pickupSpots: [String];
    var onSave: (NewBus) -> Void = { _ in };

    @Environment(\.dismiss)
    private var dismiss;

    @State
    private var number = "";
    @State
    private var registration = "";
    @State
    private var model = "";
    @State
    private var driverId: UUID?;
    @State
    private var selectedSpots: Set<String> = [];

    private enum Field { case number, registration, model }

    @FocusState
    private var focused: Field?;

    private var selectedDriver: DriverOption?
    {
        return self.drivers.first(where: { $0.id == self.driverId });
    }

    private var canSave: Bool
    {
        return !self.trimmed(self.number).isEmpty && !self.trimmed(self.registration).isEmpty;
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
                    self.textField(
                        label: "Bus number*",
                        placeholder: "Bus 31",
                        icon: "bus",
                        text: self.$number,
                        field: .number,
                        keyboard: .default
                    );

                    self.textField(
                        label: "Registration number*",
                        placeholder: "UK07 JK 7788",
                        icon: nil,
                        text: self.$registration,
                        field: .registration,
                        keyboard: .asciiCapable
                    )
                    .textInputAutocapitalization(.characters);

                    self.textField(
                        label: "Model",
                        placeholder: "Tata Starbus",
                        icon: nil,
                        text: self.$model,
                        field: .model,
                        keyboard: .default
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

    // MARK: - Text field

    private func textField(
        label: String,
        placeholder: String,
        icon: String?,
        text: Binding<String>,
        field: Field,
        keyboard: UIKeyboardType
    ) -> some View
    {
        let isFocused = self.focused == field;

        return VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text(label)
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary);

            HStack(spacing: Spacing.md)
            {
                if let icon = icon
                {
                    Image(systemName: icon)
                        .foregroundStyle(AppColor.textSecondary);
                }

                TextField(placeholder, text: text)
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textPrimary)
                    .keyboardType(keyboard)
                    .autocorrectionDisabled()
                    .focused(self.$focused, equals: field)
                    .submitLabel(.next);
            }
            .padding(Spacing.lg)
            .background(isFocused ? AppColor.surface : AppColor.background)
            .cornerRadius(Radius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(isFocused ? AppColor.primary : Color.clear, lineWidth: 1.5)
            );
        }
    }

    // MARK: - Driver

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

    // MARK: - Pickup spots (pick any number)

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
                    ForEach(self.pickupSpots, id: \.self)
                    { spot in
                        self.spotPill(spot);
                    }
                }
            }
            .scrollIndicators(.hidden);
        }
    }

    private func spotPill(_ spot: String) -> some View
    {
        let isSelected = self.selectedSpots.contains(spot);

        return Button
        {
            if isSelected
            {
                self.selectedSpots.remove(spot);
            }
            else
            {
                self.selectedSpots.insert(spot);
            }
        } label: {
            Text(spot)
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

    // MARK: - Actions

    private func trimmed(_ text: String) -> String
    {
        return text.trimmingCharacters(in: .whitespaces);
    }

    private func save() -> Void
    {
        let modelText = self.trimmed(self.model);

        self.onSave(NewBus(
            number: self.trimmed(self.number),
            registration: self.trimmed(self.registration).uppercased(),
            model: modelText.isEmpty ? nil : modelText,
            driverId: self.driverId,
            pickupSpots: self.pickupSpots.filter { self.selectedSpots.contains($0) }
        ));
    }
}

#Preview
{
    NavigationStack
    {
        ManagerAddBusScreen(
            drivers: [
                .init(id: UUID(), name: "Ramesh Kumar"),
                .init(id: UUID(), name: "Suresh Negi")
            ],
            pickupSpots: ["Gate 2", "Ground", "Hill University", "Deemed"]
        );
    }
}

