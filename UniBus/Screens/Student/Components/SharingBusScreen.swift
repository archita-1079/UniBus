//
//  SharingBusScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI
import MapKit

struct SharingBusScreen: View
{
    let busNumber: String;
    
    /// The route line, from where the bus started to the destination.
    let routeCoordinates: [CLLocationCoordinate2D];
    let busCoordinate: CLLocationCoordinate2D;
    let speedKmh: Int;
    
    var onStopSharing: () -> Void = {};
    
    @Environment(\.dismiss)
    private var dismiss;
    
    var body: some View
    {
        ZStack
        {
            self.map;
            
            VStack
            {
                self.topBar;
                
                Spacer();
                
                self.bottomCard;
            }
            .padding(Spacing.lg);
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - Map
    
    private var map: some View
    {
        Map(initialPosition: .automatic)
        {
            MapPolyline(coordinates: self.routeCoordinates)
                .stroke(AppColor.primary, lineWidth: 5);
            
            if let destination = self.routeCoordinates.last
            {
                Annotation("", coordinate: destination)
                {
                    Circle()
                        .fill(AppColor.primary)
                        .frame(width: 16, height: 16)
                        .overlay(Circle().stroke(AppColor.surface, lineWidth: 3));
                }
            }
            
            Annotation("", coordinate: self.busCoordinate)
            {
                Circle()
                    .fill(AppColor.accent)
                    .frame(width: 26, height: 26)
                    .overlay(Circle().stroke(AppColor.navy, lineWidth: 3));
            }
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .ignoresSafeArea();
    }
    
    // MARK: - Top bar
    
    private var topBar: some View
    {
        HStack(spacing: Spacing.md)
        {
            Button
            {
                self.dismiss();
            }
            label:
            {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColor.navy)
                    .frame(width: 36, height: 36)
                    .background(AppColor.background)
                    .clipShape(Circle());
            }
            .accessibilityLabel("Back");
            
            Text("Bus \(self.busNumber)")
                .font(AppFont.title)
                .foregroundStyle(AppColor.textPrimary);
            
            Spacer();
        }
        .padding(Spacing.md)
        .background(AppColor.surface)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4);
    }
    
    // MARK: - Bottom card
    
    private var bottomCard: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            HStack(alignment: .lastTextBaseline, spacing: Spacing.xs)
            {
                Text("\(self.speedKmh)")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(AppColor.primary);
                
                Text("KM/h")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            Text("You’re sharing Bus \(self.busNumber)’s location")
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary);
            
            Text("Live · only the bus pin is shown. Your name and phone are never shared.")
                .font(AppFont.body)
                .foregroundStyle(AppColor.textSecondary);
            
            Text("We will share this bus location until you reach your destination.")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary.opacity(0.7));
            
            CButton(
                text: "Stop sharing",
                type: .danger,
                action: { () -> Void in self.onStopSharing() }
            );
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface)
        .cornerRadius(Radius.xl)
        .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4);
    }
}

#Preview
{
    // Sample points only. Real ones come from the route's stops.
    let route = [
        CLLocationCoordinate2D(latitude: 30.3165, longitude: 78.0322),
        CLLocationCoordinate2D(latitude: 30.3250, longitude: 78.0400),
        CLLocationCoordinate2D(latitude: 30.3340, longitude: 78.0430),
        CLLocationCoordinate2D(latitude: 30.3420, longitude: 78.0520),
        CLLocationCoordinate2D(latitude: 30.3500, longitude: 78.0600)
    ];
    
    return NavigationStack
    {
        SharingBusScreen(
            busNumber: "24",
            routeCoordinates: route,
            busCoordinate: route[2],
            speedKmh: 54
        );
    }
}
