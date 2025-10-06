package com.oshapp.backend.service.impl;

import com.oshapp.backend.model.Appointment;
import com.oshapp.backend.model.User;
import com.oshapp.backend.model.enums.NotificationType;
import com.oshapp.backend.service.EmailService;
import com.oshapp.backend.service.MultiChannelNotificationService;
import com.oshapp.backend.service.NotificationService;
//import com.oshapp.backend.service.SmsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Set;
import java.util.Collections;

@Service
@Slf4j
@RequiredArgsConstructor
public class MultiChannelNotificationServiceImpl implements MultiChannelNotificationService {

    private final NotificationService notificationService;
    private final EmailService emailService;
    //private final SmsService smsService;

    @Value("${app.frontend.base-url:http://localhost:3000}")
    private String frontendBaseUrl;

    private String joinUrl(String base, String pathAndQuery) {
        String b = base;
        String p = pathAndQuery;
        if (b.endsWith("/")) {
            b = b.substring(0, b.length() - 1);
        }
        if (!p.startsWith("/")) {
            p = "/" + p;
        }
        return b + p;
    }

    private String buildAppointmentLink(Appointment appointment) {
        if (appointment == null || appointment.getId() == null) return frontendBaseUrl;
        return joinUrl(frontendBaseUrl, String.format("appointments/%d", appointment.getId()));
    }

    private String buildAppointmentActionLink(Appointment appointment, String action) {
        if (appointment == null || appointment.getId() == null) return frontendBaseUrl;
        String path = String.format("appointment_action?id=%d", appointment.getId());
        if (action != null && !action.isBlank()) {
            path += "&action=" + action;
        }
        return joinUrl(frontendBaseUrl, path);
    }

    public void notifyUsersWithChannels(Set<User> users, String title, String message, List<String> channels) {
        log.info("Notifying {} users with title '{}' on channels: {}", users.size(), title, channels);

        if (users == null || users.isEmpty()) {
            return;
        }

        for (User user : users) {
            // Send in-app notification (no related entity in this generic method)
            notificationService.sendGeneralNotification(user, title, message, NotificationType.APPOINTMENT, null, null, null);

            // Send email notification using a lightweight generic template
            emailService.sendAppointmentNotification(List.of(user), null, title, "generic-notification-template");

            // SMS channel is disabled
            // if (channels.contains("SMS")) {
            //     smsService.sendAppointmentNotification(List.of(user), null, message);
            // }
        }
    }

    @Override
    public void sendAppointmentNotification(User user, Appointment appointment) {
        log.info("Sending multi-channel notification for appointment {} to user {}",
                appointment.getId(), user.getEmail());
        notificationService.sendAppointmentNotification(user, appointment);
        // Email
        emailService.sendAppointmentNotification(
                Collections.singletonList(user),
                appointment,
                "Nouveau rendez-vous",
                "appointment-generic",
                buildAppointmentActionLink(appointment, "view"),
                "Ouvrir le rendez-vous"
        );
    }

    @Override
    public void sendAppointmentStatusNotification(User user, Appointment appointment) {
        log.info("Sending multi-channel status notification for appointment {} to user {}",
                appointment.getId(), user.getUsername());
        notificationService.sendAppointmentStatusNotification(user, appointment);
        emailService.sendAppointmentNotification(
                Collections.singletonList(user),
                appointment,
                "Mise à jour de votre rendez-vous",
                "appointment-generic",
                buildAppointmentActionLink(appointment, "view"),
                "Voir le rendez-vous"
        );
    }

    @Override
    public void sendObligatoryAppointmentNotification(User user, Appointment appointment) {
        log.info("Sending multi-channel obligatory appointment notification for appointment {} to user {}",
                appointment.getId(), user.getUsername());

        notificationService.sendGeneralNotification(user,
                "Visite médicale obligatoire",
                "Une visite médicale obligatoire a été programmée pour vous. Veuillez confirmer votre disponibilité.",
                NotificationType.APPOINTMENT,
                buildAppointmentActionLink(appointment, "confirm"),
                "APPOINTMENT",
                appointment.getId());

        emailService.sendAppointmentNotification(
                Collections.singletonList(user),
                appointment,
                "Visite médicale obligatoire",
                "appointment-generic",
                buildAppointmentActionLink(appointment, "confirm"),
                "Confirmer le rendez-vous"
        );
        // smsService.sendAppointmentNotification(List.of(user), appointment, "Hello %s, an obligatory appointment %s has been scheduled for you. Status: %s");
    }

    @Override
    public void sendBulkObligatoryAppointments(List<User> users, List<Appointment> appointments) {
        log.info("Sending bulk obligatory appointment notifications to {} users", users.size());
        for (int i = 0; i < users.size() && i < appointments.size(); i++) {
            sendObligatoryAppointmentNotification(users.get(i), appointments.get(i));
        }
    }

    @Override
    public void notifyAllActors(Appointment appointment, List<User> actors) {
        log.info("Notifying all actors for appointment {}", appointment.getId());
        for (User actor : actors) {
            if (actor != null) {
                sendAppointmentNotification(actor, appointment);
            }
        }
    }

    @Override
    public void notifyManagersOfProposal(Appointment appointment, List<User> managers) {
        log.info("Notifying managers of appointment proposal {}", appointment.getId());
        String message = String.format("Un créneau médical a été proposé pour %s %s. Vous pouvez signaler une indisponibilité si nécessaire.",
                appointment.getEmployee().getFirstName(),
                appointment.getEmployee().getLastName());
        notifyManagers(managers, appointment, "Proposition de créneau médical", message, "appointment-proposal-template", NotificationType.VALIDATION);
    }

    @Override
    public void notifyConfirmation(Appointment appointment, User employee, List<User> managers) {
        log.info("Notifying confirmation for appointment {}", appointment.getId());
        if (employee != null) {
            sendAppointmentStatusNotification(employee, appointment);
        }
        String message = String.format("Le rendez-vous médical de %s %s a été confirmé.",
                appointment.getEmployee().getFirstName(),
                appointment.getEmployee().getLastName());
        notifyManagers(managers, appointment, "Rendez-vous médical confirmé", message, "appointment-confirmation-template", NotificationType.APPOINTMENT);
    

    }

    private void notifyManagers(List<User> managers, Appointment appointment, String title, String message, String emailTemplate, NotificationType notificationType) {
        for (User manager : managers) {
            if (manager != null) {
                notificationService.sendGeneralNotification(manager, title, message, notificationType,
                        buildAppointmentActionLink(appointment, "view"), "APPOINTMENT", appointment.getId());
                emailService.sendAppointmentNotification(
                        Collections.singletonList(manager),
                        appointment,
                        title,
                        "appointment-generic",
                        buildAppointmentActionLink(appointment, "view"),
                        "Voir le rendez-vous"
                );
            }
        }
    }

    @Override
    public void notifyUsers(List<User> users, Appointment appointment, String scenario, String extraMessage) {
        log.info("Notifying users for scenario {} on appointment {}", scenario, appointment.getId());
        for (User user : users) {
            if (user == null) continue;
            switch (scenario) {
                case "CREATION":
                    sendAppointmentNotification(user, appointment);
                    break;
                case "APPOINTMENT_REQUESTED":
                    notificationService.sendGeneralNotification(user,
                            "Nouvelle demande de rendez-vous",
                            extraMessage != null ? extraMessage : "Une nouvelle demande de rendez-vous a été créée.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Nouvelle demande de rendez-vous", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Voir la demande"
                    );
                    break;
                case "STATUS_UPDATE":
                    sendAppointmentStatusNotification(user, appointment);
                    break;
                case "CONFIRMATION":
                    sendAppointmentStatusNotification(user, appointment);
                    break;




                case "APPOINTMENT_SLOT_PROPOSED":
                    notificationService.sendGeneralNotification(user,
                            "Créneau proposé",
                            extraMessage != null ? extraMessage : "Un nouveau créneau de rendez-vous a été proposé.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "confirm"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Créneau de rendez-vous proposé", "appointment-generic",
                            buildAppointmentActionLink(appointment, "confirm"), "Confirmer le rendez-vous"
                    );
                    break;
                case "APPOINTMENT_PROPOSAL_ACCEPTED":
                    notificationService.sendGeneralNotification(user,
                            "Proposition acceptée",
                            extraMessage != null ? extraMessage : "La proposition de rendez-vous a été acceptée.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Proposition de rendez-vous acceptée", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Voir le rendez-vous"
                    );
                    break;
                case "APPOINTMENT_COMMENT_ADDED":
                    notificationService.sendGeneralNotification(user,
                            "Nouveau commentaire",
                            extraMessage != null ? extraMessage : "Un commentaire a été ajouté au rendez-vous.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Nouveau commentaire sur le rendez-vous", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Ouvrir le rendez-vous"
                    );
                    break;
                case "APPOINTMENT_CONFIRMED_BY_EMPLOYEE":
                    notificationService.sendGeneralNotification(user,
                            "Rendez-vous confirmé",
                            extraMessage != null ? extraMessage : "Le rendez-vous a été confirmé par le collaborateur.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Rendez-vous confirmé", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Voir le rendez-vous"
                    );
                    break;
                case "APPOINTMENT_CONFIRMED":
                    notificationService.sendGeneralNotification(user,
                            "Rendez-vous confirmé",
                            extraMessage != null ? extraMessage : "Le rendez-vous a été confirmé.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Rendez-vous confirmé", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Voir le rendez-vous"
                    );
                    break;
                case "OBLIGATORY":
                    sendObligatoryAppointmentNotification(user, appointment);
                    break;
                case "OBLIGATORY_APPOINTMENT_CREATED":
                    sendObligatoryAppointmentNotification(user, appointment);
                    break;
                case "APPOINTMENT_CANCELLED":
                    notificationService.sendGeneralNotification(user,
                            "Rendez-vous annulé",
                            extraMessage != null ? extraMessage : "Un rendez-vous a été annulé.",
                            NotificationType.APPOINTMENT,
                            buildAppointmentActionLink(appointment, "view"),
                            "APPOINTMENT",
                            appointment.getId());
                    emailService.sendAppointmentNotification(
                            Collections.singletonList(user), appointment, "Rendez-vous annulé", "appointment-generic",
                            buildAppointmentActionLink(appointment, "view"), "Voir les détails"
                    );
                    break;
                default:
                    log.warn("Unknown notification scenario: {}", scenario);
            }
        }
    }
}
