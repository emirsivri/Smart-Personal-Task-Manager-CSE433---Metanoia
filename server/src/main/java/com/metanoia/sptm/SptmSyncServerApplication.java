package com.metanoia.sptm;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

/**
 * Entry point of the SPTM Sync Server.
 *
 * <p>Spring Boot's default in-memory user is excluded: accounts belong to the IdentityService subsystem.
 */
@SpringBootApplication(exclude = UserDetailsServiceAutoConfiguration.class)
@ConfigurationPropertiesScan
public class SptmSyncServerApplication {

    public static void main(String[] args) {
        SpringApplication.run(SptmSyncServerApplication.class, args);
    }
}
