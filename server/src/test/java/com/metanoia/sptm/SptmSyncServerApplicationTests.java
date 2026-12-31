package com.metanoia.sptm;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class SptmSyncServerApplicationTests {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void contextLoads() {
    }

    @Test
    void healthIsPublic() throws Exception {
        mockMvc.perform(get("/actuator/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("UP"));
    }

    @Test
    void syncPullRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/sync/pull"))
                .andExpect(status().isUnauthorized());
    }

    /** A CSRF rejection would be 403, so 401 also shows that CSRF protection is off. */
    @Test
    void unauthenticatedPostIsRejectedForAuthenticationNotCsrf() throws Exception {
        mockMvc.perform(post("/sync/push"))
                .andExpect(status().isUnauthorized());
    }
}
