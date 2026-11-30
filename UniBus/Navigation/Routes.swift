//
//  Routes.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

enum AuthRoute: Hashable
{
    case startscreen;
    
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
    case busboarding;
    case busgone;
    
    case alert;
    
    case profile;
    case contribution;
    case routes;
    case privacyandnotification;
    case editcommute;
    case saveroute;
}

enum ManagerRoute: Hashable
{
    case home;
    case fixassignment;
    case editassignment;
    case assignbus;
    
    case routes;
    case routedetail;
    case newroute;
    
    case fleetanddriver;
    case busdetail;
    case addbus;
    
    case review;
    
    case profile;
    case createnewmanager;
    case insights;
    case activity;
    case settings;
    case departuretimings;
    case pickupstops;
    case uploadexcel;
    case changepassword;
}
