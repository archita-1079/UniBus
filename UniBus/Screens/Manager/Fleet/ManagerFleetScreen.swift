//
//  ManagerBusScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerFleetScreen: View
{
    @Environment(Router<ManagerRoute>.self) private var router;
    
    var body: some View
    {
        VStack
        {
            HStack
            {
                Text("Fleet")
                    .screenTitle();
                
                Spacer();
                
                CButton(
                    text: "",
                    type: .accent,
                    action: {
                        self.router.push(.addoreditbus(type: .add));
                    },
                    icon: "plus",
                    fullWidth: false
                );
            }
        }
        .padding(Spacing.lg);
    }
}

#Preview {
    ManagerFleetScreen()
        .environment(Router<ManagerRoute>());
}
