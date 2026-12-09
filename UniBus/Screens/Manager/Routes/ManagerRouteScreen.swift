//
//  ManagerRouteScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct ManagerRoutesScreen: View {

    let routes: [Route]
    let stops: [Stop]
    var onSelect: (Route) -> Void

    init(
        routes: [Route] = MockData.routes,
        stops: [Stop] = MockData.stops,
        onSelect: @escaping (Route) -> Void = { route in }
    ) {
        self.routes = routes
        self.stops = stops
        self.onSelect = onSelect
    }

    @State private var search = ""

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: Spacing.lg) {

                HStack {

                    Text("Routes")
                        .font(AppFont.largeTitle)

                    Spacer()

                    NavigationLink(value: ManagerRoute.addoreditroute(type: .add)) {

                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(AppColor.navy)
                            .frame(width: 48, height: 48)
                            .background(AppColor.accent, in: RoundedRectangle(cornerRadius: Radius.lg))
                    }
                }

                Label {

                    TextField("Search route or stop", text: $search)

                } icon: {

                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppColor.textSecondary)
                }
                .padding(Spacing.md)
                .background(AppColor.background, in: RoundedRectangle(cornerRadius: Radius.lg))

                ForEach(self.routes.filter {
                    $0.universityId == MockData.geuID
                }) { route in

                    let routeStops = route.stops.compactMap {
                        MockData.stopById[$0.stopId]?.name
                    }

                    let isActive = route.status == .active

                    if search.isEmpty ||
                        "\(route.code) \(routeStops.joined(separator: " "))"
                        .localizedCaseInsensitiveContains(search) {

                        NavigationLink(value: ManagerRoute.routedetail) {

                            HStack(spacing: Spacing.md) {

                                Text(route.code)
                                    .font(AppFont.captionStrong)
                                    .foregroundStyle(AppColor.primary)
                                    .frame(width: 44, height: 44)
                                    .background(AppColor.primaryTint, in: Circle())

                                VStack(alignment: .leading, spacing: 2) {

                                    Text("\(routeStops.first ?? "?") → \(routeStops.last ?? "?")")
                                        .font(AppFont.headline)

                                    Text("\(routeStops.count) stops")
                                        .font(AppFont.caption)
                                        .foregroundStyle(AppColor.textSecondary)
                                }

                                Spacer()

                                Text(isActive ? "Active" : "Inactive")
                                    .font(AppFont.captionStrong)
                                    .foregroundStyle(isActive ? AppColor.success : AppColor.textSecondary)
                                    .padding(.horizontal, Spacing.sm)
                                    .padding(.vertical, Spacing.xs)
                                    .background(
                                        isActive ? AppColor.successTint : AppColor.background,
                                        in: Capsule()
                                    )

                                Image(systemName: "chevron.right")
                                    .foregroundStyle(AppColor.textSecondary)
                            }
                            .padding(Spacing.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: Radius.lg)
                                    .stroke(AppColor.border)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(Spacing.lg)
        }
        .foregroundStyle(AppColor.textPrimary)
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        ManagerRoutesScreen()
    }
}
