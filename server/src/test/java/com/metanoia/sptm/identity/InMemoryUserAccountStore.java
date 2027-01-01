package com.metanoia.sptm.identity;

import com.metanoia.sptm.persistence.UserAccount;
import com.metanoia.sptm.persistence.UserAccount.AuthProvider;
import com.metanoia.sptm.persistence.UserAccountStore;
import java.time.Instant;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.dao.DuplicateKeyException;

/** Replaces the database in unit tests. The SQL is covered by {@code AuthControllerIntegrationTest}. */
class InMemoryUserAccountStore extends UserAccountStore {

    final Map<UUID, UserAccount> accounts = new HashMap<>();

    InMemoryUserAccountStore() {
        super(null, null);
    }

    @Override
    public UserAccount create(
            UUID id, String name, String email, String passwordHash, AuthProvider authProvider, Instant now) {
        if (findByEmail(email).isPresent()) {
            throw new DuplicateKeyException("email");
        }
        UserAccount account = new UserAccount(
                id, name, email.toLowerCase(Locale.ROOT), passwordHash, authProvider, 0, null);
        accounts.put(id, account);
        return account;
    }

    @Override
    public Optional<UserAccount> findById(UUID id) {
        return Optional.ofNullable(accounts.get(id));
    }

    @Override
    public Optional<UserAccount> findByEmail(String email) {
        return accounts.values().stream().filter(account -> account.email().equalsIgnoreCase(email)).findFirst();
    }

    @Override
    public int recordFailedLogin(UUID id, Instant now) {
        UserAccount account = accounts.get(id);
        boolean lockExpired = account.lockedUntil() != null && !account.lockedUntil().isAfter(now);
        int attempts = lockExpired ? 1 : account.failedLoginAttempts() + 1;
        setFailures(id, attempts, lockExpired ? null : account.lockedUntil());
        return attempts;
    }

    @Override
    public void lockUntil(UUID id, Instant lockedUntil) {
        setFailures(id, accounts.get(id).failedLoginAttempts(), lockedUntil);
    }

    @Override
    public boolean resetLoginFailures(UUID id, Instant now) {
        Instant lockedUntil = accounts.get(id).lockedUntil();
        if (lockedUntil != null && lockedUntil.isAfter(now)) {
            return false;
        }
        setFailures(id, 0, null);
        return true;
    }

    private void setFailures(UUID id, int attempts, Instant lockedUntil) {
        accounts.computeIfPresent(id, (key, old) -> new UserAccount(
                id, old.name(), old.email(), old.passwordHash(), old.authProvider(), attempts, lockedUntil));
    }
}
