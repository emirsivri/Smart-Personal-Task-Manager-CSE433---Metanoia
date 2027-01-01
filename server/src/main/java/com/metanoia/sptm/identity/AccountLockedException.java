package com.metanoia.sptm.identity;

/** Too many logins failed, so the account does not accept a password for a while. */
public class AccountLockedException extends RuntimeException {

    public AccountLockedException() {
        super("Too many failed logins. Try again later");
    }
}
