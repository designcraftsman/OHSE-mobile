package com.oshapp.backend.service.impl;

import com.oshapp.backend.dto.*;
import com.oshapp.backend.mapper.AppointmentMapper;
import com.oshapp.backend.mapper.NotificationMapper;
import com.oshapp.backend.model.Notification;
import com.oshapp.backend.model.enums.AppointmentStatus;
import com.oshapp.backend.repository.AppointmentRepository;
import com.oshapp.backend.repository.EmployeeRepository;
import com.oshapp.backend.repository.NotificationRepository;
import com.oshapp.backend.security.UserPrincipal;
import com.oshapp.backend.service.NurseDashboardService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class NurseDashboardServiceImpl implements NurseDashboardService {

    private final EmployeeRepository employeeRepository;
    private final AppointmentRepository appointmentRepository;
    private final NotificationRepository notificationRepository;
    private final AppointmentMapper appointmentMapper;
    private final NotificationMapper notificationMapper;

    @Override
    @Transactional(readOnly = true)
    public NurseDashboardDTO getDashboardData() {
        UserPrincipal currentUser = (UserPrincipal) SecurityContextHolder.getContext().getAuthentication().getPrincipal();

                EmployeeProfileDTO employeeProfileDTO = employeeRepository.findByUserId(currentUser.getId())
                .map(EmployeeProfileDTO::new)
                .orElseThrow(() -> new RuntimeException("Employee not found for user"));

        long pendingCount = appointmentRepository.countByNurseIdAndStatusIn(currentUser.getId(), List.of(AppointmentStatus.REQUESTED_EMPLOYEE,AppointmentStatus.PROPOSED_MEDECIN));
        long confirmedCount = appointmentRepository.countByNurseIdAndStatusIn(currentUser.getId(), List.of(AppointmentStatus.CONFIRMED));
        long completedCount = appointmentRepository.countByNurseIdAndStatusIn(currentUser.getId(), List.of(AppointmentStatus.COMPLETED));

        StatsDTO statsDTO = new StatsDTO(pendingCount, confirmedCount, completedCount);

        List<AppointmentResponseDTO> pendingAppointments = appointmentRepository.findByNurseIdAndStatus(currentUser.getId(), AppointmentStatus.REQUESTED_EMPLOYEE).stream()
                .map(appointmentMapper::toDto)
                .collect(Collectors.toList());

        LocalDateTime startOfDay = LocalDate.now().atStartOfDay();
        LocalDateTime endOfDay = LocalDate.now().atTime(23, 59, 59);
        List<AppointmentResponseDTO> todayAppointments = appointmentRepository.findByNurseIdAndStatusAndScheduledTimeBetween(currentUser.getId(), AppointmentStatus.CONFIRMED, startOfDay, endOfDay).stream()
                .map(appointmentMapper::toDto)
                .collect(Collectors.toList());

        List<Notification> notifications = notificationRepository.findByUserId(currentUser.getId());
        int unreadNotifications = (int) notifications.stream().filter(n -> !n.isRead()).count();
        List<NotificationResponseDTO> notificationDTOs = notifications.stream()
                .map(notificationMapper::toDto)
                .collect(Collectors.toList());

                return new NurseDashboardDTO(
                employeeProfileDTO,
                statsDTO,
                pendingAppointments,
                todayAppointments,
                unreadNotifications,
                notificationDTOs
        );
    }
}
