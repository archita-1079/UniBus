//
//  choicepill.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
//

import SwiftUI

/// A row of pills where one can be selected. Used for Capacity, Seats and Leaves in.
struct ChoicePills<Option: Hashable>: View
{
    let options: [Option];
    let title: (Option) -> String;
    @Binding
    var selection: Option?;

    /// Called after the user taps a pill.
    var onSelect: (Option) -> Void = { _ in };

    var body: some View
    {
        HStack(spacing: Spacing.sm)
        {
            ForEach(self.options, id: \.self)
            { option in
                let isSelected = option == self.selection;

                Button
                {
                    self.selection = option;
                    self.onSelect(option);
                } label: {
                    Text(self.title(option))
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
        }
        .animation(.easeInOut(duration: 0.15), value: self.selection);
    }
}

#Preview
{
    @Previewable @State var selection: Capacity? = .almostFull;

    ChoicePills(
        options: Capacity.allCases,
        title: { $0.label },
        selection: $selection
    )
    .padding();
}
