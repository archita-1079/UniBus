//
//  ManagerRouteAddNewOrEditScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerRouteAddNewOrEditScreen: View
{
    let type: AddOrEditType;
    
    var body: some View
    {
        VStack
        {
            Text((.add == self.type ? "Add" : "Edit") + " Route")
                .screenTitle();
            
            Spacer();
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}

#Preview {
    ManagerRouteAddNewOrEditScreen(type: .edit);
}
