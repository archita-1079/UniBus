//
//  ManagerRouteDetailScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerRouteDetailScreen: View
{
    let data: Route;
    
    var body: some View
    {
        VStack
        {
            Text(self.data.name)
                .screenTitle();
            
            Spacer();
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}

#Preview {
    ManagerRouteDetailScreen(data: MockData.route("R3"));
}
