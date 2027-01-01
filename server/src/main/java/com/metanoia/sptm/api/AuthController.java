package com.metanoia.sptm.api;

import com.metanoia.sptm.identity.AccountService;
import com.metanoia.sptm.identity.GoogleIdentityVerifier;
import com.metanoia.sptm.identity.TokenPair;
import com.metanoia.sptm.identity.TokenService;
import com.metanoia.sptm.identity.UserProfile;
import com.metanoia.sptm.security.AuthenticatedUser;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Registration, login and tokens (FR-9). */
@RestController
@RequestMapping("/auth")
class AuthController {

    private final AccountService accounts;
    private final TokenService tokens;
    private final GoogleIdentityVerifier google;

    AuthController(AccountService accounts, TokenService tokens, GoogleIdentityVerifier google) {
        this.accounts = accounts;
        this.tokens = tokens;
        this.google = google;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return signIn(accounts.register(request.name(), request.email(), request.password()));
    }

    @PostMapping("/login")
    AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return signIn(accounts.verifyPassword(request.email(), request.password()));
    }

    @PostMapping("/google")
    AuthResponse google(@Valid @RequestBody GoogleSignInRequest request) {
        return signIn(accounts.findOrCreateGoogleAccount(google.verify(request.idToken())));
    }

    @PostMapping("/refresh")
    TokenPair refresh(@Valid @RequestBody RefreshTokenRequest request) {
        return tokens.refresh(request.refreshToken());
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void logout(@AuthenticationPrincipal AuthenticatedUser user, @Valid @RequestBody RefreshTokenRequest request) {
        tokens.revoke(request.refreshToken(), user.userId());
    }

    private AuthResponse signIn(UserProfile user) {
        return AuthResponse.of(user, tokens.issueTokens(user.id()));
    }
}
