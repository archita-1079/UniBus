//
//  CToggle.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct CToggle: View
{
    private let title: String
    private let subTitle: String?
    private var isOn: Binding<Bool>
    
    init(isOn: Binding<Bool>, title: String, subTitle: String? = nil)
    {
        self.isOn = isOn
        self.title = title
        self.subTitle = subTitle
    }
    
    var body: some View
    {
        Toggle(isOn: isOn)
        {
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                Text(title)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.textPrimary)
                
                if let subTitle = self.subTitle
                {
                    Text(subTitle)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
            }
        }
        .tint(AppColor.primary)
        .cardStyle()
    }
    
    
}

#Preview {
    CToggle(
        isOn: .constant(false), 
        title: "Welcome please toggle me ",
        subTitle: "on and off again"
    )
}
