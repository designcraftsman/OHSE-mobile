package com.oshapp.backend.service;

import com.oshapp.backend.model.Appointment;
import com.oshapp.backend.model.User;

import java.util.List;


public interface EmailService {

    void sendActivationEmail(User user, String token);

    void sendAppointmentNotification(List<User> recipients, Appointment appointment, String subject, String template);
    
    // Overload with optional CTA link support
    void sendAppointmentNotification(List<User> recipients, Appointment appointment, String subject, String template,
                                     String actionUrl, String actionLabel);
    void sendObligatoryAppointmentNotification(User user, Appointment appointment);
        
}