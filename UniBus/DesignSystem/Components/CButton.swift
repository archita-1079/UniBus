//
//  CButton.swift
//  UniBus
//
//  Created by Super Charge 1 on 25/11/26.
//

import SwiftUI

enum CButtonType
{
    case primary;
    case secondary;
    case danger;
    case accent;
    case text;
}

struct CButton: View
{
    let text: String;
    let icon: String?;
    let type: CButtonType;
    let verticalPadding: CGFloat;
    
    @State
    private var isLoading: Bool = false;
    
    let action: () -> Void;
    
    private var fullWidth: Bool;
    
    init(
        text: String,
        type: CButtonType,
        action: @escaping() -> Void,
        icon: String? = nil,
        fullWidth: Bool = true,
        verticalPadding: CGFloat = Spacing.lg
    ) {
        self.text = text;
        self.type = type;
        self.action = action;
        self.icon = icon;
        self.fullWidth = fullWidth;
        self.verticalPadding = verticalPadding;
    }
    
    private var backgroundColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.primary;
        case .secondary:
            return AppColor.primaryTint;
        case .danger:
            return AppColor.dangerTint;
        case .accent:
            return AppColor.accent;
        case .text:
            return Color.clear;
        }
    }
    
    private var foregroundColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.surface;
        case .secondary:
            return AppColor.primary;
        case .danger:
            return AppColor.danger;
        case .accent:
            return AppColor.navy;
        case .text:
            return AppColor.primary;
        }
    }
    
    var body: some View
    {
        Button
        {
            self.isLoading = true;
            
            /// Perform the Button action
            self.action();
            
            self.isLoading = false;
        } label: {
            HStack
            {
                if self.isLoading
                {
                    ProgressView();
                }
                else
                {
                    if let icon = self.icon
                    {
                        Image(systemName: icon)
                            .bold();
                    }
                    if !self.text.isEmpty
                    {
                        Text(self.text)
                            .font(AppFont.headline);
                    }
                }
            }
            .disabled(self.isLoading)
            .tint(AppColor.surface)
            .padding(.vertical, self.verticalPadding)
            .padding(.horizontal, Spacing.lg)
            .frame(maxWidth: self.fullWidth ? .infinity : nil)
            .foregroundStyle(self.foregroundColor)
            .background(self.backgroundColor)
            .cornerRadius(self.text.isEmpty ? 99 : Radius.lg);
        }
    }
}
