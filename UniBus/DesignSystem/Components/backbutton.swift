//
//  backbutton.swift
//  UniBus
//
//  Created by super  charge1 on 05/12/26.
//


import SwiftUI

struct BackButton: View
{
    @Environment(\.dismiss)
    private var dismiss;

    var body: some View
    {
        Button
        {
            self.dismiss();
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColor.navy)
                .frame(width: 36, height: 36)
                .background(AppColor.background)
                .clipShape(Circle());
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back");
    }
}

#Preview
{
    BackButton();
}
