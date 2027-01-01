package com.darb.services;

import com.darb.entities.OverrideAuditLog;
import com.darb.entities.enums.UserRole;
import com.darb.exceptions.BadRequestException;
import com.darb.exceptions.ResourceNotFoundException;
import com.darb.repositories.MosqueRepository;
import com.darb.repositories.OverrideAuditLogRepository;
import com.darb.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.ByteArrayOutputStream;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OverrideAuditService {

    public static final int MIN_REASON_LENGTH = 8;

    /** RFC 8187 prefix: headers cannot carry non-ASCII text, so clients percent-encode it. */
    private static final String ENCODED_PREFIX = "UTF-8''";

    private final OverrideAuditLogRepository overrideAuditLogRepository;
    private final UserRepository userRepository;
    private final MosqueRepository mosqueRepository;

    public String requireAuditReason(String headerReason, String bodyReason) {
        String reason = firstNonBlank(clean(decodeHeader(trim(headerReason))), clean(bodyReason));
        if (reason == null || reason.length() < MIN_REASON_LENGTH) {
            throw new BadRequestException(
                    "Audit reason required (min " + MIN_REASON_LENGTH + " characters) for super admin override");
        }
        return reason;
    }

    public String gateSuperAdmin(UUID callerId, String headerReason, String bodyReason) {
        UserRole role = userRepository.findById(callerId)
                .orElseThrow(() -> new ResourceNotFoundException("User", "id", callerId))
                .getRole();
        if (role != UserRole.SUPER_ADMIN) {
            return null;
        }
        return requireAuditReason(headerReason, bodyReason);
    }

    @Transactional
    public void record(UUID actorId, UUID mosqueId, String action, String reason,
                       String resourceType, UUID resourceId) {
        OverrideAuditLog entry = OverrideAuditLog.builder()
                .actor(userRepository.getReferenceById(actorId))
                .mosque(mosqueId != null ? mosqueRepository.getReferenceById(mosqueId) : null)
                .action(action)
                .reason(reason)
                .resourceType(resourceType)
                .resourceId(resourceId)
                .build();
        overrideAuditLogRepository.save(entry);
    }

    /** Returns the header unchanged unless it uses the encoded form. */
    private static String decodeHeader(String header) {
        if (header == null || !header.regionMatches(true, 0, ENCODED_PREFIX, 0, ENCODED_PREFIX.length())) {
            return header;
        }
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        for (int i = ENCODED_PREFIX.length(); i < header.length(); i++) {
            char c = header.charAt(i);
            if (c == '%' && i + 2 < header.length()) {
                int high = Character.digit(header.charAt(i + 1), 16);
                int low = Character.digit(header.charAt(i + 2), 16);
                if (high < 0 || low < 0) {
                    throw malformedReason();
                }
                bytes.write(high * 16 + low);
                i += 2;
            } else if (c != '%' && c > ' ' && c < 127) {
                bytes.write(c);
            } else {
                throw malformedReason();
            }
        }
        try {
            // A new decoder reports invalid UTF-8 instead of replacing it.
            return StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(bytes.toByteArray())).toString();
        } catch (CharacterCodingException e) {
            throw malformedReason();
        }
    }

    private static BadRequestException malformedReason() {
        return new BadRequestException("Audit reason header is not valid UTF-8 percent-encoding");
    }

    /** Line breaks and other control characters become spaces, so a reason stays on one line. */
    private static String clean(String value) {
        return value == null ? null : trim(value.replaceAll("[\\p{Cc}\\u2028\\u2029]+", " "));
    }

    private static String trim(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private static String firstNonBlank(String first, String second) {
        if (first != null) {
            return first;
        }
        return second;
    }
}
