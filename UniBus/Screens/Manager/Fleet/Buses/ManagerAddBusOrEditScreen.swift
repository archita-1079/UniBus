//
//  ManagerAddBusOrEditScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
//

import SwiftUI

struct ManagerAddBusOrEditScreen: View
{
    @Environment(\.dismiss)
    private var dismiss;
    
    let type: AddOrEditType;

    @State
    private var number = "";
    @State
    private var registration = "";
    @State
    private var model = "";
    @State
    private var driver: Driver?;
    @State
    private var pickupSpot: PickupSpot?;

    var body: some View
    {
        let drivers = MockData.drivers.filter { $0.universityId == MockData.geuID && $0.isActive };
        let pickupSpots = MockData.pickupSpots.filter { $0.universityId == MockData.geuID && $0.isActive };

        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text((.add == self.type ? "Add" : "Edit") + " Bus")
                .screenTitle();

            ScrollView
            {
                VStack(alignment: .leading, spacing: Spacing.lg)
                {
                    CTextField(title: "Bus number*", placeholder: "24", isSecure: false, text: self.$number, keyboardType: .numberPad, icon: "bus");
                    CTextField(title: "Registration number*", placeholder: "UK07 JK 7788", isSecure: false, text: self.$registration, keyboardType: .asciiCapable);
                    CTextField(title: "Model", placeholder: "Tata Starbus", isSecure: false, text: self.$model);

                    Text("Driver")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);

                    Menu
                    {
                        Picker("Driver", selection: self.$driver)
                        {
                            Text("No driver").tag(Driver?.none);
                            ForEach(drivers)
                            { driver in
                                Text(driver.name).tag(Driver?.some(driver));
                            }
                        }
                    } label: {
                        HStack(spacing: Spacing.md)
                        {
                            Image(systemName: "person")
                                .foregroundStyle(AppColor.primary);
                            Text(self.driver?.name ?? "Select driver")
                                .foregroundStyle(self.driver == nil ? AppColor.textSecondary : AppColor.textPrimary);
                            Spacer();
                            Image(systemName: "chevron.down")
                                .foregroundStyle(AppColor.textSecondary);
                        }
                        .font(AppFont.body)
                        .padding(Spacing.lg)
                        .background(AppColor.background, in: RoundedRectangle(cornerRadius: Radius.lg));
                    }

                    Text("PICKUP SPOT · OPTIONAL")
                        .font(AppFont.captionStrong)
                        .foregroundStyle(AppColor.textSecondary);

                    ScrollView(.horizontal)
                    {
                        ChoicePills(options: pickupSpots, title: { $0.name }, selection: self.$pickupSpot);
                    }
                    .scrollIndicators(.hidden);
                }
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively);

            CButton(text: "Save bus", type: .primary, action: { () -> Void in self.dismiss() })
                .disabled(Int(self.number) == nil || self.registration.trimmingCharacters(in: .whitespaces).isEmpty);
        }
        .padding(Spacing.lg)
        .background(AppColor.surface.ignoresSafeArea())
        .navigationBarBackButtonHidden(true);
    }
}

#Preview {
    ManagerAddBusOrEditScreen(type: .add)
}
