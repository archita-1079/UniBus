//
//  Routes.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

enum AuthRoute: Hashable
{
    /// Student auth screens
    case studentsignin;
    case studentotp(email: String);
    case bustop;
    case timings;
    
    /// Manager auth screens
    case managersignin;
    case newpassword;
    case departuretimes;
    case pickupstops;
    case uploadsheets;
}

enum StudentRoute: Hashable
{
    case home;
    case addbusinfo;
    case reportsend;
    case sharingbuslocation;
    
    /// Bus Detail Screens
    case busontheway;
    case busboarding(trip: Trip);
    case busgone;
    
    case alert;
    
    case profile;
    case schedule;
    case contribution;
    case routes;
    case privacyandnotification;
    case commute;
    case saveroute;
}

enum ManagerRoute: Hashable
{
    case profile;
    case fixassignment;
    case addoreditassignment(type: AddOrEditType);
    
    case route;
    case routedetail(data: Route);
    case addoreditroute(type: AddOrEditType);
    
    case fleet;
    case busdetail(data: Bus);
    case addoreditbus(type: AddOrEditType);
    
    case review;
    case createnewmanager;
    case insights;
    case activity;
    case settings;
    case departuretimings;
    case pickupstops;
    case uploadexcel;
    case exportexcel;
    case changepassword;
}
