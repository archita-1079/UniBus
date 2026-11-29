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
    case secondary;
    case danger;
    case accent;
    case text;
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
    
    //icon and undo action
    ///have to change to see which goes better in contrast
    private var actionColor: Color
    {
        switch(self.type)
        {
        case .primary:
            return AppColor.accent;
        case .secondary:
            return AppColor.primary;
        case .danger:
            return AppColor.danger;
        case .accent:
            return AppColor.surface;
        case .text:
            return AppColor.primary;
        }
    }
    
    var body: some View
    {
        
        HStack(spacing: 12)
        {
            if let icon = self.icon
            {
                Circle()
                    .frame(width: 36)
                    .foregroundColor(actionColor)
                    .overlay
                    {
                        Image(systemName: icon)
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
