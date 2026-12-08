//
//  ProfileItem.swift
//  UniBus
//
//  Created by Super Charge 1 on 05/12/26.
//

import SwiftUI

struct ProfileItem: View
{
    enum ProfileItemType
    {
        case primary;
        case danger;
    }
    
    let icon: String;
    let title: String;
    let subTitle: String?;
    let showArrow: Bool;
    let type: ProfileItemType;
    
    init(icon: String, title: String, subTitle: String? = nil, showArrow: Bool = false, type: ProfileItemType = .primary)
    {
        self.icon = icon;
        self.title = title;
        self.subTitle = subTitle;
        self.showArrow = showArrow;
        self.type = type;
    }
    
    var body: some View
    {
        HStack(spacing: Spacing.lg)
        {
            Image(systemName: self.icon)
                .foregroundStyle(.primary == self.type ? AppColor.primary : AppColor.danger)
                .bold()
                .padding(Spacing.sm)
                .background(.primary == self.type ? AppColor.primaryTint : AppColor.dangerTint)
                .cornerRadius(99);
            
            VStack(alignment: .leading)
            {
                Text(self.title)
                    .font(AppFont.headline);
                
                if let subTitle = self.subTitle
                {
                    Text(subTitle)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
            }
            
            Spacer();
            
            if showArrow
            {
                Image(systemName: "chevron.right")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle();
    }
}
