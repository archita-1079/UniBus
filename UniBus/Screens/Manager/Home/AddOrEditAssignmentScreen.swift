//
//  AddAssignmentScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct AddOrEditAssignmentScreen: View
{
    enum ScreenType
    {
        case add;
        case edit;
    }
    
    let type: ScreenType;
    
    var body: some View
    {
        VStack
        {
            
        }
        .navigationTitle(
            .add == self.type ? "Add Assignment" : "Edit Assignment"
        )
        .navigationBarTitleDisplayMode(.large);
    }
}

#Preview
{
    AddOrEditAssignmentScreen(type: .add);
}
