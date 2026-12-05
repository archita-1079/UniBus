//
//  AddAssignmentScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

enum AddOrEditType
{
    case add;
    case edit;
}

struct AddOrEditAssignmentScreen: View
{
    let type: AddOrEditType;
    
    var body: some View
    {
        VStack
        {
            Text((.add == self.type ? "Add" : "Edit") + " Assignment")
                .screenTitle();
        }
    }
}

#Preview
{
    AddOrEditAssignmentScreen(type: .add);
}
