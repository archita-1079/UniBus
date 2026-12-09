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
    
    @State private var isActive = true;
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.sm)
        {
            Text("Bus \(self.data.number)")
                .screenTitle();
            
            HStack(spacing: Spacing.md)
            {
                Text("\(self.data.number)")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.surface)
                    .frame(width: 52, height: 52)
                    .background(AppColor.primary, in: RoundedRectangle(cornerRadius: Radius.md));
                
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("UK07 AB 1234")
                        .font(AppFont.headline);
                    Text("Driver Ramesh · Tata Starbus")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
                
                Spacer();
                
                Image(systemName: "pencil")
                    .foregroundStyle(AppColor.primary)
                    .frame(width: 40, height: 40)
                    .background(AppColor.surface, in: Circle());
            }
            .padding(Spacing.md)
            .background(AppColor.primaryTint, in: RoundedRectangle(cornerRadius: Radius.lg));
            
            Text("BUS LOCATION")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);
            
            RouteMap(route: MockData.route("R2"), height: 150);
            
            Text("BUS STATUS")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);
            
            Picker("Status", selection: self.$isActive)
            {
                Text("Active").tag(true);
                Text("Service").tag(false);
            }
            .pickerStyle(.segmented);
            
            Text("DRIVER")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary);
            
            HStack(spacing: Spacing.md)
            {
                Text("R")
                    .font(AppFont.headline)
                    .frame(width: 44, height: 44)
                    .background(AppColor.accent, in: Circle());
                
                VStack(alignment: .leading, spacing: 2)
                {
                    Text("Ramesh Kumar")
                        .font(AppFont.bodyStrong);
                    Text("+91 98765 12345")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                    Text("Licence valid till Jun 2029")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
                
                Spacer();
                
                Image(systemName: "phone")
                    .foregroundStyle(AppColor.primary)
                    .frame(width: 40, height: 40)
                    .background(AppColor.primaryTint, in: Circle());
            }
            .cardStyle(padding: Spacing.md);
            ScrollView{
                Text("TODAY")
                    .font(AppFont.captionStrong)
                    .foregroundStyle(AppColor.textSecondary)
                
                ForEach(MockData.todayTrips.filter { $0.busId == data.id }) { trip in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(trip.scheduledDeparture, style: .time)
                                .font(AppFont.caption)
                                .foregroundStyle(AppColor.textSecondary)
                            
                            if let routeId = trip.routeId,
                               let route = MockData.routeById[routeId] {
                                Text(route.name)
                                    .font(AppFont.bodyStrong)
                            }
                            
                            Text(trip.direction == .toCampus ? "To Campus" : "From Campus")
                                .font(AppFont.caption)
                                .foregroundStyle(AppColor.textSecondary)
                        }
                        
                        Spacer()
                        
                        Tag(
                            text: trip.phase == .onTheWay ? "On the way" : "Scheduled",
                            type: .secondary
                        )
                    }
                    .cardStyle(padding: Spacing.md)
                }
            }
                Spacer();
                
                CButton(text: "Save changes", type: .primary, action: { });
            }
            .screenStyle();
        }
    }

#Preview
{
    NavigationStack
    {
        ManagerBusDetailScreen(data: MockData.buses.first { $0.number == 24 } ?? MockData.buses[0])
    }
}
