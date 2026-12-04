//
//  PickupSpotsSetupScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

/// Manager setup, step 2 of 3: places on campus where students board.
struct PickupSpotsSetupScreen: View
{
    @Environment(Router<AuthRoute>.self) private var router;

    /// The university new spots belong to
    let universityId: University.ID;
    /// Called with the spots when "Continue" is tapped (same shape as MockData.pickupSpots)
    var onContinue: ([PickupSpot]) -> Void;

    @State private var newSpotName = ""
    @State private var spots: [PickupSpot]

    private let totalSteps = 3
    private let currentStep = 2

    init(
        spots: [PickupSpot] = PickupSpotsSetupScreen.mockSpots,
        universityId: University.ID = MockData.geuID,
        onContinue: @escaping ([PickupSpot]) -> Void = { _ in }
    )
    {
        self._spots = State(initialValue: spots);
        self.universityId = universityId;
        self.onContinue = onContinue;
    }

    /// MockData: Graphic Era's active spots (Ground, Gate 2, Hill University, Silver Jublee, Deemed)
    static var mockSpots: [PickupSpot]
    {
        return MockData.pickupSpots.filter { $0.universityId == MockData.geuID && $0.isActive };
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            // Progress Bar & Step Label
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                HStack(spacing: Spacing.xs)
                {
                    ForEach(0..<totalSteps, id: \.self)
                    { index in
                        Capsule()
                            .fill(index < currentStep ? AppColor.primary : AppColor.border)
                            .frame(height: 5)
                    }
                }

                Text("Setup • Step \(currentStep) of \(totalSteps)")
                    .foregroundStyle(AppColor.textSecondary)
            }

            // Header Title & Subtitle
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                Text("Add pickup spots")
                    .font(AppFont.largeTitle)
                    .foregroundStyle(AppColor.navy)

                Text("Places on campus where students board.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)
            }

            // Input Field + Circular Add Button
            HStack(spacing: Spacing.md)
            {
                HStack(spacing: Spacing.sm)
                {
                    Image(systemName: "location.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(AppColor.textSecondary)

                    TextField("Add a spot, e.g. Ground", text: $newSpotName)
                        .font(AppFont.body)
                        .foregroundStyle(AppColor.navy)
                        .submitLabel(.done)
                        .onSubmit
                        {
                            addSpot()
                        }
                }
                .padding(.horizontal, Spacing.lg)
                .frame(height: 54)
                .background(AppColor.primaryTint.opacity(0.60), in: RoundedRectangle(cornerRadius: Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(AppColor.border, lineWidth: 1)
                )

                Button(action: addSpot)
                {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(AppColor.primary, in: Circle())
                }
            }

            Text("YOUR SPOTS • \(spots.count)")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary)

            // Pickup Spot Cards
            ScrollView(showsIndicators: false)
            {
                VStack(spacing: Spacing.md)
                {
                    ForEach(spots)
                    { spot in
                        PickupSpotRowCard(
                            name: spot.name,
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

            CButton(
                text: "Continue",
                type: .primary,
                action: {
                    /// Hand the spots back, then go to step 3
                    self.onContinue(self.spots);
                    self.router.push(.uploadsheets);
                }
            )
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.md)
        .padding(.bottom, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.surface.ignoresSafeArea())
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
            ));
            newSpotName = ""
        }
    }
}

private struct PickupSpotRowCard: View
{
    let name: String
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

            Text(name)
                .font(AppFont.headline)
                .foregroundStyle(AppColor.navy)

            Spacer()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(AppColor.border, lineWidth: 1)
        )
        /// Long-press to remove (keeps the card looking the same)
        .contextMenu
        {
            Button("Remove", systemImage: "trash", role: .destructive, action: onDelete)
        }
    }
}

#Preview
{
    /// Starts with Graphic Era's 5 MockData spots
    PickupSpotsSetupScreen(onContinue: { spots in
        print("Spots:", spots.map(\.name));
    })
    .environment(Router<AuthRoute>());
}
