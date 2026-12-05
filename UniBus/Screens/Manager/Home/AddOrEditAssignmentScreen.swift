//
//  AddAssignmentScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

enum AddOrEditAssignmentType
{
    case add;
    case edit;
}

struct AddOrEditAssignmentScreen: View
{
    let type: AddOrEditAssignmentType;
    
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
