package com.agrilink;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@io.swagger.v3.oas.annotations.OpenAPIDefinition(
        info =
                @io.swagger.v3.oas.annotations.info.Info(
                        title = "FarmZ API",
                        description =
                                "Agricultural Marketplace & Digital Payment Platform. Simulated"
                                        + " payments are TEST only."))
@SpringBootApplication
public class FarmBackendApplication {
    public static void main(String[] args) {
        SpringApplication.run(FarmBackendApplication.class, args);
    }
}
