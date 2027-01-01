package com.metanoia.sptm.api;

import com.metanoia.sptm.security.AuthenticatedUser;
import com.metanoia.sptm.sync.ChangeSet;
import com.metanoia.sptm.sync.ChangeSetProcessor;
import com.metanoia.sptm.sync.PushResult;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Exchanges changes with the devices of the signed-in user. The user only ever comes from the access token (DG-2). */
@RestController
@RequestMapping("/sync")
class SyncController {

    private final ChangeSetProcessor processor;

    SyncController(ChangeSetProcessor processor) {
        this.processor = processor;
    }

    @PostMapping("/push")
    PushResult push(@AuthenticationPrincipal AuthenticatedUser user, @Valid @RequestBody PushRequest request) {
        return processor.apply(user.userId(), request.toIncomingChanges());
    }

    @GetMapping("/pull")
    ChangeSet pull(@AuthenticationPrincipal AuthenticatedUser user, @RequestParam(defaultValue = "0") long since) {
        return processor.changesSince(user.userId(), since);
    }
}
