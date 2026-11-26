package com.darb.services;

import com.darb.dtos.message.MessageCreateRequest;
import com.darb.entities.Circle;
import com.darb.entities.Message;
import com.darb.entities.Mosque;
import com.darb.entities.User;
import com.darb.entities.enums.MessageStatus;
import com.darb.exceptions.ForbiddenException;
import com.darb.repositories.CircleRepository;
import com.darb.repositories.MessageRepository;
import com.darb.repositories.UserRepository;
import com.darb.security.MosqueAccessService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MessageServiceAuthzTest {

    @Mock
    private MessageRepository messageRepository;
    @Mock
    private UserRepository userRepository;
    @Mock
    private CircleRepository circleRepository;
    @Mock
    private MosqueAccessService mosqueAccessService;

    private MessageService service;

    private final UUID callerId = UUID.randomUUID();
    private final UUID otherId = UUID.randomUUID();
    private final UUID receiverId = UUID.randomUUID();
    private final UUID circleId = UUID.randomUUID();
    private final UUID mosqueId = UUID.randomUUID();
    private final UUID messageId = UUID.randomUUID();

    private User caller;
    private User receiver;
    private Circle circle;

    @BeforeEach
    void setUp() {
        service = new MessageService(messageRepository, userRepository, circleRepository, mosqueAccessService);

        caller = User.builder().id(callerId).fullName("Caller").email("c@t").passwordHash("x").build();
        receiver = User.builder().id(receiverId).fullName("Receiver").email("r@t").passwordHash("x").build();
        Mosque mosque = Mosque.builder().id(mosqueId).name("M").build();
        circle = Circle.builder().id(circleId).name("C").mosque(mosque).build();
    }

    @Test
    void markAsRead_foreignCaller_throwsForbidden() {
        User sender = User.builder().id(UUID.randomUUID()).fullName("Sender").build();
        Message message = Message.builder()
                .id(messageId)
                .sender(sender)
                .receiver(receiver)
                .circle(circle)
                .content("hi")
                .status(MessageStatus.SENT)
                .sentAt(Instant.now())
                .build();
        when(messageRepository.findById(messageId)).thenReturn(Optional.of(message));

        assertThatThrownBy(() -> service.markAsRead(otherId, messageId))
                .isInstanceOf(ForbiddenException.class);

        verify(messageRepository, never()).save(any());
    }

    @Test
    void create_senderNotCaller_throwsForbidden() {
        MessageCreateRequest request = new MessageCreateRequest();
        request.setSenderId(otherId);
        request.setReceiverId(receiverId);
        request.setCircleId(circleId);
        request.setContent("spoofed");

        assertThatThrownBy(() -> service.create(callerId, request))
                .isInstanceOf(ForbiddenException.class);

        verify(messageRepository, never()).save(any());
    }

    @Test
    void create_callerWithoutMosqueAccess_throwsForbidden() {
        MessageCreateRequest request = new MessageCreateRequest();
        request.setSenderId(callerId);
        request.setReceiverId(receiverId);
        request.setCircleId(circleId);
        request.setContent("salam");

        when(userRepository.findById(callerId)).thenReturn(Optional.of(caller));
        when(userRepository.findById(receiverId)).thenReturn(Optional.of(receiver));
        when(circleRepository.findById(circleId)).thenReturn(Optional.of(circle));
        doThrow(new ForbiddenException("Access denied to this mosque"))
                .when(mosqueAccessService).assertCanAccessMosque(callerId, mosqueId);

        assertThatThrownBy(() -> service.create(callerId, request))
                .isInstanceOf(ForbiddenException.class);

        verify(messageRepository, never()).save(any());
    }
}
