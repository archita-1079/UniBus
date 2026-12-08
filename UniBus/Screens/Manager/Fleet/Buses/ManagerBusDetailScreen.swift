//
//  ManagerBusDetailScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerBusDetailScreen: View
{
    let data: Bus;
    
    var body: some View
    {
        VStack
        {
            Text("Bus \(self.data.number)")
                .screenTitle();
        }
        .screenStyle();
    }
}
