package com.metanoia.sptm.api;

/**
 * The body of every error.
 *
 * @param error a constant for programs
 * @param message a text for people
 */
record ErrorResponse(String error, String message) {
}
