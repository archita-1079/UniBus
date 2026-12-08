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
    
    private enum Tab: String, CaseIterable
    {
        case bus = "Buses";
        case driver = "Drivers";
    }
    
    @State
    private var showTab: Tab = .bus;
    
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
            
            Picker("Mode", selection: self.$showTab)
            {
                ForEach(Tab.allCases, id: \.self)
                { tab in
                    Text(tab.rawValue)
                        .tag(tab);
                }
            }
            .pickerStyle(.segmented);
            
            VStack
            {
                switch (self.showTab)
                {
                case .bus:
                    BusesView();
                case .driver:
                    DriversView();
                }
            }
            
            Spacer();
        }
        .padding(Spacing.lg);
    }
}

#Preview {
    ManagerFleetScreen()
        .environment(Router<ManagerRoute>());
}
