//
//  PickupSpotsScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//
//  Manager settings: the campus pickup spots shown to students.
//  Starts from MockData's PickupSpot list; "Used by N buses" counts buses whose pickupSpotId is that spot.
//

import SwiftUI

struct PickupSpotsScreen: View
{
    var onBack: () -> Void
    /// Called with the full list whenever a spot is added or removed
    var onChange: (_ spots: [PickupSpot]) -> Void

    /// The university new spots belong to
    let universityId: University.ID
    /// Buses used for "Used by N buses" (defaults: MockData buses)
    let buses: [Bus]

    @State private var newSpotName = ""
    @State private var spots: [PickupSpot]

    init(
        spots: [PickupSpot] = PickupSpotsScreen.mockSpots,
        buses: [Bus] = MockData.buses,
        universityId: University.ID = MockData.geuID,
        onBack: @escaping () -> Void = {},
        onChange: @escaping (_ spots: [PickupSpot]) -> Void = { _ in }
    )
    {
        self._spots = State(initialValue: spots)
        self.buses = buses
        self.universityId = universityId
        self.onBack = onBack
        self.onChange = onChange
    }

    /// MockData: Graphic Era's active spots (Ground, Gate 2, Hill University, Silver Jublee, Deemed)
    static var mockSpots: [PickupSpot]
    {
        return MockData.pickupSpots.filter { $0.universityId == MockData.geuID && $0.isActive }
    }

    /// How many buses use a spot as their pickup spot
    private func busCount(_ spot: PickupSpot) -> Int
    {
        return self.buses.filter { $0.pickupSpotId == spot.id }.count
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            // Top Back Button & Title
            HStack(spacing: Spacing.md)
            {
                Button(action: onBack)
                {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppColor.navy)
                        .frame(width: 40, height: 40)
                        .background(AppColor.primaryTint, in: Circle())
                }

                Text("Pickup spots")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.navy)
            }

            // Subtitle
            Text("Shown to students so they know where to board.")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary)

            // Input Field + Circular Add Button
            HStack(alignment: .bottom, spacing: Spacing.md)
            {
                CTextField(
                    title: "",
                    placeholder: "Add a pickup spot",
                    isSecure: false,
                    text: $newSpotName,
                    icon: "location.fill"
                )
                .submitLabel(.done)
                .onSubmit
                {
                    addSpot()
                }

                Button(action: addSpot)
                {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(AppColor.primary, in: Circle())
                }
                .padding(.bottom, 2)
            }

            // Pickup Spot Cards
            ScrollView(showsIndicators: false)
            {
                VStack(spacing: Spacing.md)
                {
                    ForEach(spots)
                    { spot in
                        PickupSpotInfoCard(
                            name: spot.name,
                            usage: usageText(for: spot),
                            canDelete: busCount(spot) == 0,
                            onDelete: {
                                withAnimation
                                {
                                    spots.removeAll { $0.id == spot.id }
                                }
                            }
                        )
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.md)
        .padding(.bottom, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.surface.ignoresSafeArea())
        .onChange(of: spots)
        { _, newValue in
            onChange(newValue)
        }
    }


    private func usageText(for spot: PickupSpot) -> String
    {
        let count = busCount(spot)
        if count == 0 { return "Not used yet" }
        return count == 1 ? "Used by 1 bus" : "Used by \(count) buses"
    }

    private func addSpot()
    {
        let trimmed = newSpotName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        /// Skip a spot that is already in the list ("ground" = "Ground")
        guard !spots.contains(where: { $0.name.lowercased() == trimmed.lowercased() }) else
        {
            newSpotName = ""
            return
        }

        withAnimation
        {
            spots.append(PickupSpot(
                id: PickupSpot.ID(),
                universityId: universityId,
                name: trimmed,
                location: nil,
                isActive: true
            ))
            newSpotName = ""
        }
    }
}

private struct PickupSpotInfoCard: View
{
    let name: String
    let usage: String
    let canDelete: Bool
    let onDelete: () -> Void

    private let badgeFill = Color(red: 0.98, green: 0.92, blue: 0.67)
    private let badgeIconColor = Color(red: 0.68, green: 0.50, blue: 0.05)

    var body: some View
    {
        HStack(spacing: Spacing.md)
        {
            ZStack
            {
                Circle()
                    .fill(badgeFill)
                    .frame(width: 44, height: 44)

                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(badgeIconColor)
            }

            VStack(alignment: .leading, spacing: 2)
            {
                Text(name)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.navy)

                Text(usage)
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }

            Spacer()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .contextMenu
        {
            Button("Delete", role: .destructive, action: onDelete)
                .disabled(!canDelete)
        }
    }
}
<<<<<<< HEAD:UniBus/Screens/Manager/Profile/PickupSpotsScreen.swift
=======

#Preview
{
    /// Graphic Era's 5 MockData spots with real "Used by N buses" counts
    PickupSpotsScreen(onChange: { spots in
        print("Spots:", spots.map(\.name))
    })
}
>>>>>>> main:UniBus/Screens/Manager/PickupSpotsScreen.swift
