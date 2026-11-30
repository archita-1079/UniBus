//
//  Router.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

@Observable
final class Router<Route: Hashable>
{
    var path = NavigationPath();
    
    func push(_ route: Route)
    {
        self.path.append(route);
    }
    
    func pop()
    {
        guard !self.path.isEmpty else { return }
        self.path.removeLast();
    }

    func pop(_ count: Int)
    {
        self.path.removeLast(min(count, path.count));
    }

    func popToRoot()
    {
        self.path = NavigationPath();
    }
}
