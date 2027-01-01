package com.metanoia.sptm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.metanoia.sptm.persistence.UserAccount;
import java.time.Duration;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.security.crypto.argon2.Argon2PasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

class AccountServiceTest {

    private static final String EMAIL = "ada@example.com";
    private static final String PASSWORD = "correct horse";

    private final TestClock clock = new TestClock();
    private final InMemoryUserAccountStore store = new InMemoryUserAccountStore();
    private final PasswordEncoder encoder = Argon2PasswordEncoder.defaultsForSpringSecurity_v5_8();
    private final AccountService service = new AccountService(store, encoder, clock);

    private UserAccount stored(UserProfile profile) {
        return store.accounts.get(profile.id());
    }

    private void failLogins(int times) {
        for (int i = 0; i < times; i++) {
            assertThatThrownBy(() -> service.verifyPassword(EMAIL, "wrong horse"))
                    .isInstanceOf(InvalidCredentialsException.class);
        }
    }

    @Test
    void registeringStoresAnArgon2idHash() {
        UserProfile profile = service.register(" Ada ", "Ada@Example.com", PASSWORD);

        assertThat(profile).isEqualTo(new UserProfile(profile.id(), "Ada", EMAIL, "LOCAL"));
        assertThat(stored(profile).passwordHash()).startsWith("$argon2id$").doesNotContain(PASSWORD);
        assertThat(encoder.matches(PASSWORD, stored(profile).passwordHash())).isTrue();
        assertThat(service.verifyPassword("ADA@example.com", PASSWORD)).isEqualTo(profile);
    }

    @Test
    void emailAddressesAreUnique() {
        service.register("Ada", EMAIL, PASSWORD);

        assertThatThrownBy(() -> service.register("Other", "ADA@example.com", PASSWORD))
                .isInstanceOf(EmailAlreadyInUseException.class);
    }

    @ParameterizedTest
    @CsvSource({
        "' ', ada@example.com, long enough",
        ", ada@example.com, long enough",
        "Ada, ada, long enough",
        "Ada, , long enough",
        "Ada, ada@example.com, 7 chars",
        "Ada, ada@example.com,"
    })
    void invalidRegistrationsAreRejected(String name, String email, String password) {
        assertThatThrownBy(() -> service.register(name, email, password))
                .isInstanceOf(InvalidRegistrationException.class);
        assertThat(store.accounts).isEmpty();
    }

    @Test
    void unknownAccountsAndWrongPasswordsLookTheSame() {
        service.register("Ada", EMAIL, PASSWORD);

        assertThatThrownBy(() -> service.verifyPassword(EMAIL, "wrong horse"))
                .isInstanceOf(InvalidCredentialsException.class)
                .hasMessage(new InvalidCredentialsException().getMessage());
        assertThatThrownBy(() -> service.verifyPassword("nobody@example.com", PASSWORD))
                .isInstanceOf(InvalidCredentialsException.class)
                .hasMessage(new InvalidCredentialsException().getMessage());
    }

    @Test
    void fiveFailedLoginsLockTheAccountFor15Minutes() {
        UserProfile profile = service.register("Ada", EMAIL, PASSWORD);
        failLogins(4);
        assertThat(stored(profile).lockedUntil()).isNull();
        failLogins(1);

        assertThat(stored(profile).lockedUntil()).isEqualTo(clock.instant().plus(Duration.ofMinutes(15)));
        clock.advance(Duration.ofMinutes(15).minusMillis(1));
        assertThatThrownBy(() -> service.verifyPassword(EMAIL, PASSWORD)).isInstanceOf(AccountLockedException.class);

        clock.advance(Duration.ofMillis(1));
        assertThat(service.verifyPassword(EMAIL, PASSWORD)).isEqualTo(profile);
        assertThat(stored(profile).failedLoginAttempts()).isZero();
        assertThat(stored(profile).lockedUntil()).isNull();
    }

    @Test
    void countingStartsAgainAfterALock() {
        UserProfile profile = service.register("Ada", EMAIL, PASSWORD);
        failLogins(5);
        clock.advance(Duration.ofMinutes(15));

        failLogins(1);

        assertThat(stored(profile).failedLoginAttempts()).isEqualTo(1);
        assertThat(stored(profile).lockedUntil()).isNull();
    }

    @Test
    void successfulLoginsForgetFailedOnes() {
        service.register("Ada", EMAIL, PASSWORD);
        failLogins(4);
        service.verifyPassword(EMAIL, PASSWORD);
        failLogins(4);

        assertThat(service.verifyPassword(EMAIL, PASSWORD).email()).isEqualTo(EMAIL);
    }

    @Test
    void firstGoogleSignInCreatesAnAccountWithoutPassword() {
        VerifiedGoogleIdentity identity = new VerifiedGoogleIdentity("1", EMAIL, "Ada");

        UserProfile profile = service.findOrCreateGoogleAccount(identity);

        assertThat(profile.authProvider()).isEqualTo("GOOGLE");
        assertThat(stored(profile).passwordHash()).isNull();
        assertThat(service.findOrCreateGoogleAccount(identity)).isEqualTo(profile);
        failLogins(1);
        assertThat(stored(profile).failedLoginAttempts()).isEqualTo(1);
    }

    @Test
    void googleSignInUsesTheExistingAccountWithThatEmail() {
        UserProfile profile = service.register("Ada", EMAIL, PASSWORD);

        assertThat(service.findOrCreateGoogleAccount(new VerifiedGoogleIdentity("1", "ADA@example.com", "Ada L.")))
                .isEqualTo(profile);
        assertThat(store.accounts).hasSize(1);
    }

    @Test
    void concurrentFirstGoogleSignInsShareOneAccount() {
        InMemoryUserAccountStore racing = new InMemoryUserAccountStore() {
            private boolean first = true;

            /** Another request creates the account right after this one did not find it. */
            @Override
            public Optional<UserAccount> findByEmail(String email) {
                if (first) {
                    first = false;
                    create(UUID.randomUUID(), "Ada", EMAIL, null, UserAccount.AuthProvider.GOOGLE, clock.instant());
                    return Optional.empty();
                }
                return super.findByEmail(email);
            }
        };

        new AccountService(racing, encoder, clock)
                .findOrCreateGoogleAccount(new VerifiedGoogleIdentity("1", EMAIL, "Ada"));

        assertThat(racing.accounts).hasSize(1);
    }
}
