//
//  ManagerRouteDetailScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerRouteDetailScreen: View
{
    var body: some View
    {
        VStack
        {
            Text("Gate 2 -> Dharampur")
                .screenTitle();
            
            Spacer();
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}

#Preview {
    ManagerRouteDetailScreen();
}
