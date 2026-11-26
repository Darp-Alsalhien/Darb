package com.darb.security;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/** Mirrors FE UI feature flags for API dark-mode gates. */
@Component("featureFlags")
public class FeatureFlags {

    @Value("${darb.features.messages-ui-enabled:false}")
    private boolean messagesUiEnabled;

    @Value("${darb.features.payments-ui-enabled:false}")
    private boolean paymentsUiEnabled;

    public boolean messagesUiEnabled() {
        return messagesUiEnabled;
    }

    public boolean paymentsUiEnabled() {
        return paymentsUiEnabled;
    }
}
