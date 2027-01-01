package com.metanoia.sptm.api;

import com.metanoia.sptm.identity.AccountLockedException;
import com.metanoia.sptm.identity.EmailAlreadyInUseException;
import com.metanoia.sptm.identity.GoogleSignInNotConfiguredException;
import com.metanoia.sptm.identity.GoogleUnavailableException;
import com.metanoia.sptm.identity.InvalidCredentialsException;
import com.metanoia.sptm.identity.InvalidRegistrationException;
import com.metanoia.sptm.identity.InvalidTokenException;
import com.metanoia.sptm.sync.InvalidSyncRequestException;
import com.metanoia.sptm.sync.RecordAccessDeniedException;
import java.util.stream.Collectors;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.support.DefaultMessageSourceResolvable;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

/**
 * Turns every exception into an {@link ErrorResponse}.
 *
 * <p>Nothing may be left to the error page of Spring Boot. It requires authentication like any other page, so clients
 * would receive 401 instead of the real status.
 */
@RestControllerAdvice
class ApiExceptionHandler extends ResponseEntityExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(ApiExceptionHandler.class);

    @ExceptionHandler
    ResponseEntity<Object> handle(InvalidRegistrationException e) {
        return respond(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(InvalidCredentialsException e) {
        return respond(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(InvalidTokenException e) {
        return respond(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(EmailAlreadyInUseException e) {
        return respond(HttpStatus.CONFLICT, "EMAIL_ALREADY_IN_USE", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(AccountLockedException e) {
        return respond(HttpStatus.LOCKED, "ACCOUNT_LOCKED", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(GoogleSignInNotConfiguredException e) {
        return respond(HttpStatus.SERVICE_UNAVAILABLE, "GOOGLE_SIGN_IN_NOT_CONFIGURED", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(GoogleUnavailableException e) {
        return respond(HttpStatus.SERVICE_UNAVAILABLE, "GOOGLE_UNAVAILABLE", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(InvalidSyncRequestException e) {
        return respond(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", e.getMessage());
    }

    @ExceptionHandler
    ResponseEntity<Object> handle(RecordAccessDeniedException e) {
        return respond(HttpStatus.FORBIDDEN, "FORBIDDEN", e.getMessage());
    }

    /** The message of the exception contains values of the record. */
    @ExceptionHandler
    ResponseEntity<Object> handle(DataIntegrityViolationException e) {
        log.debug("The database rejected a request", e);
        return respond(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", "The data violates a rule of the database");
    }

    @ExceptionHandler
    ResponseEntity<Object> handleUnexpected(Exception e) {
        log.error("A request failed unexpectedly", e);
        return respond(HttpStatus.INTERNAL_SERVER_ERROR, "INTERNAL_SERVER_ERROR", "Something went wrong");
    }

    @Override
    protected ResponseEntity<Object> handleMethodArgumentNotValid(
            MethodArgumentNotValidException e, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        String message = e.getBindingResult().getAllErrors().stream()
                .map(DefaultMessageSourceResolvable::getDefaultMessage)
                .distinct()
                .sorted()
                .collect(Collectors.joining(". "));
        return respond(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", message);
    }

    /** For the exceptions of Spring MVC itself, such as malformed JSON or an unsupported method. */
    @Override
    protected ResponseEntity<Object> handleExceptionInternal(
            Exception e, Object body, HttpHeaders headers, HttpStatusCode statusCode, WebRequest request) {
        HttpStatus status = HttpStatus.valueOf(statusCode.value());
        String error = status == HttpStatus.BAD_REQUEST ? "INVALID_REQUEST" : status.name();
        return ResponseEntity.status(status)
                .headers(headers)
                .body(new ErrorResponse(error, status.getReasonPhrase()));
    }

    private static ResponseEntity<Object> respond(HttpStatus status, String error, String message) {
        return ResponseEntity.status(status).body(new ErrorResponse(error, message));
    }
}
