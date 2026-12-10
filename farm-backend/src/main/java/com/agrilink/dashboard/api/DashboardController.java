package com.agrilink.dashboard.api;

import com.agrilink.dashboard.service.DashboardService;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
public class DashboardController {
    private final DashboardService service;

    public DashboardController(DashboardService service) {
        this.service = service;
    }

    @GetMapping("/admin/dashboard")
    DashboardResponse admin(Authentication auth) {
        return service.admin(auth.getName());
    }

    @GetMapping("/farmer/sales")
    FarmerSalesResponse farmer(Authentication auth) {
        return service.farmer(auth.getName());
    }
}
