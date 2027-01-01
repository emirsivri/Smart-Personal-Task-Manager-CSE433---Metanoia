package com.metanoia.sptm.identity;

import com.metanoia.sptm.persistence.UserAccount;
import com.metanoia.sptm.persistence.UserAccount.AuthProvider;
import com.metanoia.sptm.persistence.UserAccountStore;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import java.util.regex.Pattern;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/** Creates accounts and checks who may use them (FR-9, SDD 3.5.1). */
@Service
public class AccountService {

    static final int MIN_PASSWORD_LENGTH = 8;
    static final int MAX_FAILED_LOGINS = 5;
    static final Duration LOCK_DURATION = Duration.ofMinutes(15);

    private static final Pattern EMAIL = Pattern.compile("[^@\\s]+@[^@\\s]+");

    private final UserAccountStore accounts;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;
    private final String unusedHash;

    public AccountService(UserAccountStore accounts, PasswordEncoder passwordEncoder, Clock clock) {
        this.accounts = accounts;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
        this.unusedHash = passwordEncoder.encode(UUID.randomUUID().toString());
    }

    /**
     * Creates an account that signs in with a password.
     *
     * @throws InvalidRegistrationException if the name is blank, the email address is malformed or the password is
     *     too short
     * @throws EmailAlreadyInUseException if there is already an account with this email address
     */
    public UserProfile register(String name, String email, String password) {
        if (name == null || name.isBlank()) {
            throw new InvalidRegistrationException("Enter a name");
        }
        if (email == null || !EMAIL.matcher(email.strip()).matches()) {
            throw new InvalidRegistrationException("Enter a valid email address");
        }
        if (password == null || password.length() < MIN_PASSWORD_LENGTH) {
            throw new InvalidRegistrationException(
                    "The password must have at least " + MIN_PASSWORD_LENGTH + " characters");
        }
        try {
            return create(name.strip(), email, passwordEncoder.encode(password), AuthProvider.LOCAL);
        } catch (DuplicateKeyException e) {
            throw new EmailAlreadyInUseException();
        }
    }

    /**
     * Returns the account if the password is right. After {@value #MAX_FAILED_LOGINS} wrong ones, the account is locked
     * for 15 minutes.
     *
     * <p>Must not run in a transaction, since the exception would undo the counting of the failed login.
     *
     * @throws InvalidCredentialsException if there is no such account or the password is wrong
     * @throws AccountLockedException if the account is locked, whether or not the password is right
     */
    public UserProfile verifyPassword(String email, String password) {
        Instant now = clock.instant();
        Optional<UserAccount> found = accounts.findByEmail(email);
        if (found.isPresent() && isLocked(found.get(), now)) {
            throw new AccountLockedException();
        }
        String hash = found.map(UserAccount::passwordHash).orElse(null);
        // Hashing takes long enough to notice, so it is also done if there is nothing to compare with.
        boolean matches = passwordEncoder.matches(password, hash == null ? unusedHash : hash);
        if (found.isEmpty()) {
            throw new InvalidCredentialsException();
        }
        UserAccount account = found.get();
        if (hash == null || !matches) {
            if (accounts.recordFailedLogin(account.id(), now) >= MAX_FAILED_LOGINS) {
                accounts.lockUntil(account.id(), now.plus(LOCK_DURATION));
            }
            throw new InvalidCredentialsException();
        }
        if (!accounts.resetLoginFailures(account.id(), now)) {
            throw new AccountLockedException();
        }
        return UserProfile.of(account);
    }

    /** Returns the account with the email address of the identity. Creates it if there is none. */
    public UserProfile findOrCreateGoogleAccount(VerifiedGoogleIdentity identity) {
        return findByEmail(identity.email()).orElseGet(() -> {
            try {
                return create(identity.name(), identity.email(), null, AuthProvider.GOOGLE);
            } catch (DuplicateKeyException e) {
                // Another request created it in the meantime.
                return findByEmail(identity.email()).orElseThrow(EmailAlreadyInUseException::new);
            }
        });
    }

    private Optional<UserProfile> findByEmail(String email) {
        return accounts.findByEmail(email).map(UserProfile::of);
    }

    private UserProfile create(String name, String email, String passwordHash, AuthProvider authProvider) {
        return UserProfile.of(accounts.create(
                UUID.randomUUID(), name, email, passwordHash, authProvider, clock.instant()));
    }

    private static boolean isLocked(UserAccount account, Instant now) {
        return account.lockedUntil() != null && now.isBefore(account.lockedUntil());
    }
}
