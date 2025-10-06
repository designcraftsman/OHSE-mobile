package com.oshapp.backend.service.impl;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.oshapp.backend.dto.NotificationResponseDTO;
import com.oshapp.backend.exception.ResourceNotFoundException;
import com.oshapp.backend.exception.UnauthorizedException;
import com.oshapp.backend.model.Appointment;
import com.oshapp.backend.model.Notification;
import com.oshapp.backend.model.User;
import com.oshapp.backend.model.enums.NotificationType;
import com.oshapp.backend.repository.NotificationRepository;
import com.oshapp.backend.service.NotificationService;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional
public class NotificationServiceImpl implements NotificationService{

    private final NotificationRepository notificationRepository;

    @Override
    public void sendAppointmentNotification(User user, Appointment appointment) {
        Notification notification = new Notification();
        notification.setUser(user);
        notification.setTitle("Nouveau rendez-vous");
        notification.setMessage("Un nouveau rendez-vous a été créé.");
        notification.setType(NotificationType.APPOINTMENT);
        notification.setRead(false);
        notification.setRelatedEntityType("APPOINTMENT");
        notification.setRelatedEntityId(appointment.getId());
        notification.setActionUrl("/appointment_action?id=" + appointment.getId() + "&action=view");
        notification.setCreatedAt(LocalDateTime.now());
        notificationRepository.save(notification);
    }

    @Override
    public void sendAppointmentStatusNotification(User user, Appointment appointment) {
        Notification notification = new Notification();
        notification.setUser(user);
        notification.setTitle("Statut mis à jour");
        notification.setMessage("Statut mis à jour.");
        notification.setType(NotificationType.APPOINTMENT);
        notification.setRead(false);
        notification.setRelatedEntityType("APPOINTMENT");
        notification.setRelatedEntityId(appointment.getId());
        notification.setActionUrl("/appointment_action?id=" + appointment.getId() + "&action=view");
        notification.setCreatedAt(LocalDateTime.now());
        notificationRepository.save(notification);
    }

    @Override
    public void sendGeneralNotification(User user, String title, String message, NotificationType type) {
        // Delegate to the overload without deep-link info
        sendGeneralNotification(user, title, message, type, null, null, null);
    }

    @Override
    public void sendGeneralNotification(User user, String title, String message, NotificationType type,
                                        String actionUrl, String relatedEntityType, Long relatedEntityId) {
        Notification notification = new Notification();
        notification.setUser(user);
        notification.setTitle(title);
        notification.setMessage(message);
        notification.setType(type);
        notification.setRead(false);
        notification.setRelatedEntityType(relatedEntityType);
        notification.setRelatedEntityId(relatedEntityId);
        notification.setActionUrl(actionUrl);
        notification.setCreatedAt(LocalDateTime.now());
        notificationRepository.save(notification);
    }

    @Override
    public void createNotification(String title, User user, String message) {
        Notification notification = new Notification();
        notification.setTitle(title);
        notification.setUser(user);
        notification.setMessage(message);
        notification.setType(NotificationType.INFO);
        notification.setRead(false);
        notification.setCreatedAt(LocalDateTime.now());
        notificationRepository.save(notification);
    }

    @Override
    public Page<NotificationResponseDTO> getUserNotifications(User user, Pageable pageable) {
        return notificationRepository.findByUserOrderByCreatedAtDesc(user, pageable).map(this::mapToResponseDTO);
    }

    @Override
    public List<NotificationResponseDTO> getUnreadNotifications(User user) {
        return notificationRepository.findByUserAndReadFalseOrderByCreatedAtDesc(user).stream().map(this::mapToResponseDTO).collect(Collectors.toList());
    }

    @Override
    public Long getUnreadCount(User user) {
        return notificationRepository.countByUserAndReadFalse(user);
    }

    @Override
    public void markAsRead(Long notificationId, User user) {
        Notification notification = notificationRepository.findById(notificationId).orElseThrow(() -> new ResourceNotFoundException("Notification not found"));
        if (!notification.getUser().getId().equals(user.getId())) {
            throw new UnauthorizedException("You can only mark your own notifications as read");
        }
        notification.setRead(true);
        notificationRepository.save(notification);
    }

    @Override
    public void markAllAsRead(User user) {
        List<Notification> unreadNotifications = notificationRepository.findByUserAndReadFalseOrderByCreatedAtDesc(user);
        unreadNotifications.forEach(n -> n.setRead(true));
        notificationRepository.saveAll(unreadNotifications);
    }

    @Override
    public void deleteNotification(Long notificationId, User user) {
        Notification notification = notificationRepository.findById(notificationId).orElseThrow(() -> new ResourceNotFoundException("Notification not found"));
        if (!notification.getUser().getId().equals(user.getId())) {
            throw new UnauthorizedException("You can only delete your own notifications");
        }
        notificationRepository.delete(notification);
    }

    private NotificationResponseDTO mapToResponseDTO(Notification notification) {
        NotificationResponseDTO dto = new NotificationResponseDTO();
        dto.setId(notification.getId());
        dto.setTitle(notification.getTitle());
        dto.setMessage(notification.getMessage());
        dto.setType(notification.getType());
        dto.setRead(notification.isRead());
        dto.setRelatedEntityType(notification.getRelatedEntityType());
        dto.setRelatedEntityId(notification.getRelatedEntityId());
        dto.setActionUrl(notification.getActionUrl());
        dto.setCreatedAt(notification.getCreatedAt());
        return dto;
    }
}
