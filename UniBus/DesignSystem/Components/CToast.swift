//
//  CToast.swift
//  UniBus
//
//  Created by Archita Babbar on 29/11/26.
//

import SwiftUI

enum CToastType
{
    case primary;
    case success;
    case danger;
    case warning;
}

struct CToast: View
{
    let icon: String?
    let text: String
    let subText: String?
    let type: CToastType
    
    let action: () -> Void
    
    init(text: String, subText: String? = nil,type: CToastType, action: @escaping() -> Void, icon: String? = nil )
    {
        self.text = text
        self.subText = subText
        self.type = type
        self.action = action
        self.icon = icon
    }
    
    private var backgroundColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.primary;
        case .success:
            return AppColor.success;
        case .danger:
            return AppColor.danger;
        case .warning:
            return AppColor.accent;
        }
    }
    
    private var foregroundColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.surface;
        case .success:
            return AppColor.surface;
        case .danger:
            return AppColor.surface;
        case .warning:
            return AppColor.textPrimary;
        }
    }
    
    //icon and undo action
    private var actionColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.accent;
        case .success:
            return AppColor.warningTint;
        case .danger:
            return AppColor.dangerTint;
        case .warning:
            return AppColor.textPrimary;
        }
    }
    private var iconColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.textPrimary;
        case .success:
            return AppColor.textPrimary;
        case .danger:
            return AppColor.textPrimary;
        case .warning:
            return AppColor.surface;
        }
    }
    
    var body: some View
    {
        
        HStack(spacing: Spacing.md)
        {
            if let icon = self.icon
            {
                Circle()
                    .frame(width: 36)
                    .foregroundColor(actionColor)
                    .overlay
                    {
                        Image(systemName: icon)
                            .foregroundColor(iconColor)
                    }
            }
            
            VStack(alignment: .leading)
            {
                Text(self.text)
                    .font(.system(size: 15, weight: .bold))
                
                if let subText = self.subText
                {
                    Text(subText)
                        .font(AppFont.caption)
                }
            }
            .frame(maxWidth: .infinity,alignment: .leading)
            .foregroundColor(self.foregroundColor)
            
            Button
            {
                self.action()
            }label:{
                Text("Undo")
                    .font(AppFont.bodyStrong)
            }
            .foregroundColor(actionColor)
        }
        .tint(AppColor.surface)
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(self.backgroundColor)
        .cornerRadius(Radius.lg)
    }
}

#Preview
{
    CToast(text: "Toast", subText: "Info", type: .primary,  action: { () -> Void in },icon: "questionmark")
}
