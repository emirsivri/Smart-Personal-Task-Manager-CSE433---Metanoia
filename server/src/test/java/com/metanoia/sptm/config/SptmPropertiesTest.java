package com.metanoia.sptm.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("test")
class SptmPropertiesTest {

    @Autowired
    private SptmProperties properties;

    @Test
    void settingsAreBoundAndSecretsAreNotPrinted() {
        assertThat(properties.jwt().accessTtlMinutes()).isEqualTo(15);
        assertThat(properties.jwt().refreshTtlDays()).isEqualTo(30);
        assertThat(properties.google().clientId()).isEmpty();
        assertThat(properties.toString())
                .doesNotContain(properties.jwt().secret())
                .doesNotContain(properties.encryption().masterKeyBase64());
    }
}
