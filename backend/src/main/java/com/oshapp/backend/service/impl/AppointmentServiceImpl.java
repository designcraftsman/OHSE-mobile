package com.oshapp.backend.service.impl;

import com.oshapp.backend.dto.*;
import com.oshapp.backend.exception.ResourceNotFoundException;
import com.oshapp.backend.mapper.AppointmentMapper;
import com.oshapp.backend.model.Appointment;
import com.oshapp.backend.model.AppointmentComment;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.User;
import com.oshapp.backend.model.enums.AppointmentStatus;
import com.oshapp.backend.model.enums.AppointmentType;
import com.oshapp.backend.model.enums.RoleName;
import com.oshapp.backend.model.enums.VisitMode;
import com.oshapp.backend.repository.AppointmentRepository;
import com.oshapp.backend.repository.EmployeeRepository;
import com.oshapp.backend.repository.UserRepository;
import com.oshapp.backend.service.AppointmentService;
import com.oshapp.backend.service.MultiChannelNotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
@Slf4j
public class AppointmentServiceImpl implements AppointmentService {

    private final AppointmentRepository appointmentRepository;
    private final AppointmentMapper appointmentMapper;
    private final UserRepository userRepository;
    private final EmployeeRepository employeeRepository;
    private final MultiChannelNotificationService multiChannelNotificationService;

    private User getCurrentUser() {
        String emailCurrentUser = SecurityContextHolder.getContext().getAuthentication().getName();
       //
        return userRepository.findByUsernameOrEmail(emailCurrentUser, emailCurrentUser)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + emailCurrentUser));
    }

    @Override
    public List<AppointmentResponseDTO> getAllAppointments() {
        return appointmentMapper.toDto(appointmentRepository.findAll());
    }

    @Override
    public AppointmentResponseDTO getAppointmentById(Long id) {
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + id));
        return appointmentMapper.toDto(appointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO createAppointment(AppointmentRequestDTO appointmentRequestDTO) {
        User currentUser = getCurrentUser();
        // Rechercher le profil employé ; le créer au besoin pour éviter l'erreur 500
        Employee employee = employeeRepository.findByUser(currentUser).orElseGet(() -> {
            Employee newEmployee = Employee.builder()
                    .user(currentUser)
                    .profileCompleted(false)
                    .build();
            return employeeRepository.save(newEmployee);
        });

        Appointment appointment = appointmentMapper.toEntity(appointmentRequestDTO);
        appointment.setEmployee(employee);

        // --- Étape 1 : Assigner un infirmier et un médecin responsables si disponibles ---
        userRepository.findFirstByRoles_Name(RoleName.ROLE_NURSE)
                .ifPresent(appointment::setNurse);
        userRepository.findFirstByRoles_Name(RoleName.ROLE_DOCTOR)
                .ifPresent(appointment::setDoctor);

        // Note : si aucun infirmier ou médecin n'est disponible, la demande sera toujours créée et pourra être attribuée plus tard.

        // --- Étape 2 : Définir les détails du rendez-vous ---
        appointment.setStatus(AppointmentStatus.REQUESTED_EMPLOYEE);
        appointment.setType(AppointmentType.SPONTANEOUS);
        // Visit mode : si non précisé, défaut à IN_PERSON
        appointment.setVisitMode(
                appointmentRequestDTO.getVisitMode() != null ? appointmentRequestDTO.getVisitMode() : VisitMode.IN_PERSON
        );
        appointment.setCreatedBy(currentUser);
        appointment.setUpdatedBy(currentUser);
        appointment.setRequestedDateEmployee(appointmentRequestDTO.getRequestedDateEmployee());
        appointment.setMotif(appointmentRequestDTO.getMotif());
        appointment.setNotes(appointmentRequestDTO.getNotes());
    
        Appointment savedAppointment = appointmentRepository.save(appointment);

        Set<User> actorsToNotify = getAllActorsToNotify(savedAppointment);
        actorsToNotify.remove(currentUser); // Don't notify the creator

        if (!actorsToNotify.isEmpty()) {
            String notificationBody = "Nouvelle demande de rendez-vous de l'utilisateur " + currentUser.getEmail() + " a été créée et attend une réponse.";
            multiChannelNotificationService.notifyUsers(new ArrayList<>(actorsToNotify), savedAppointment, "APPOINTMENT_REQUESTED", notificationBody);
        }

        return appointmentMapper.toDto(savedAppointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO updateAppointment(Long id, AppointmentRequestDTO appointmentRequestDTO) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + id));

        appointmentMapper.updateEntityFromDto(appointmentRequestDTO, appointment);
        appointment.setUpdatedBy(currentUser);

        Appointment updatedAppointment = appointmentRepository.save(appointment);
        return appointmentMapper.toDto(updatedAppointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO cancelAppointment(Long id, String reason) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + id));

        appointment.setStatus(AppointmentStatus.CANCELLED);
        appointment.setCancellationReason(reason);
        appointment.setUpdatedBy(currentUser);

        Appointment cancelledAppointment = appointmentRepository.save(appointment);
        String cancelMsg = (reason != null && !reason.isBlank()) ? reason : "Un rendez-vous a été annulé.";
        multiChannelNotificationService.notifyUsers(new ArrayList<>(getAllActorsToNotify(cancelledAppointment)), cancelledAppointment, "APPOINTMENT_CANCELLED", cancelMsg);
        return appointmentMapper.toDto(cancelledAppointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO updateAppointmentStatus(Long id, AppointmentStatus status) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + id));

        appointment.setStatus(status);
        appointment.setUpdatedBy(currentUser);

        Appointment updatedAppointment = appointmentRepository.save(appointment);
        return appointmentMapper.toDto(updatedAppointment);
    }

    @Override
    @Transactional
    public void deleteAppointment(Long id) {
        if (!appointmentRepository.existsById(id)) {
            throw new ResourceNotFoundException("Appointment not found with id: " + id);
        }
        appointmentRepository.deleteById(id);
    }

    @Override
    @Transactional
    public List<AppointmentResponseDTO> createObligatoryAppointments(AppointmentRequestDTO requestDTO) {
        Employee employee = employeeRepository.findById(requestDTO.getEmployeeId())
                .orElseThrow(() -> new ResourceNotFoundException("Employee not found for obligatory appointment."));

        Appointment appointment = appointmentMapper.toEntity(requestDTO);
        appointment.setEmployee(employee);
        appointment.setObligatory(true);
        appointment.setStatus(AppointmentStatus.OBLIGATORY); 
        appointment.setCreatedBy(getCurrentUser());
        appointment.setUpdatedBy(getCurrentUser());

        Appointment savedAppointment = appointmentRepository.save(appointment);
        multiChannelNotificationService.notifyUsers(new ArrayList<>(getAllActorsToNotify(savedAppointment)), savedAppointment, "OBLIGATORY_APPOINTMENT_CREATED", "An obligatory appointment has been scheduled.");

        return List.of(appointmentMapper.toDto(savedAppointment));
    }

    @Override
    @Transactional
    public List<AppointmentResponseDTO> getAppointmentsByEmployeeId(Long employeeId) {
        return appointmentMapper.toDto(appointmentRepository.findByEmployeeId(employeeId));
    }

    @Override
    public Page<AppointmentResponseDTO> findAppointmentsWithFilters(AppointmentStatus status, Long employeeId, LocalDateTime dateFrom, LocalDateTime dateTo, Pageable pageable) {
        return appointmentRepository.findWithFilters(status, employeeId, dateFrom, dateTo, pageable)
                .map(appointmentMapper::toDto);
    }

    @Override
    public Page<AppointmentResponseDTO> findAppointmentsForCurrentUser(String username, Pageable pageable) {
       //        User user = userRepository.findByEmail(username)
        User user = userRepository.findByUsernameOrEmail(username, username)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with email: " + username));
        Page<Appointment> appointments = appointmentRepository.findByEmployeeUser(user, pageable); 
        return appointments.map(appointmentMapper::toDto);
    }

    @Override
    public AppointmentResponseDTO confirmAppointment(Long appointmentId) {
        // Route confirmation based on role and current status:
        // - Employee can confirm a slot proposed by medical staff (PROPOSED_MEDECIN)
        // - Nurse/Doctor can confirm an employee's request (REQUESTED_EMPLOYEE)
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + appointmentId));

        // Employee confirms a slot proposed by medical staff
        if (appointment.getEmployee() != null
                && appointment.getEmployee().getUser() != null
                && appointment.getEmployee().getUser().getId().equals(currentUser.getId())
                && appointment.getStatus() == AppointmentStatus.PROPOSED_MEDECIN) {
            return employeeConfirmAppointment(appointmentId);
        }

        // Nurse/Doctor confirms an employee's initial request
        boolean isMedicalStaffForThisAppointment =
                (appointment.getNurse() != null && appointment.getNurse().getId().equals(currentUser.getId()))
                || (appointment.getDoctor() != null && appointment.getDoctor().getId().equals(currentUser.getId()));

        if (isMedicalStaffForThisAppointment && appointment.getStatus() == AppointmentStatus.REQUESTED_EMPLOYEE) {
            return acceptProposedSlot(appointmentId);
        }

        throw new IllegalStateException("You are not allowed to confirm this appointment from its current state (" + appointment.getStatus() + ").");
    }



    

    @Override
    @Transactional
    public AppointmentResponseDTO proposeAppointmentSlot(Long appointmentId, ProposeSlotRequestDTO proposeSlotRequestDTO) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + appointmentId));

        appointment.setProposedDate(proposeSlotRequestDTO.getProposedDate());
        if (proposeSlotRequestDTO.getVisitMode() != null) {
            appointment.setVisitMode(proposeSlotRequestDTO.getVisitMode());
        }
        appointment.setStatus(AppointmentStatus.PROPOSED_MEDECIN);
        appointment.setUpdatedBy(currentUser);

        if (proposeSlotRequestDTO.getComments() != null && !proposeSlotRequestDTO.getComments().trim().isEmpty()) {
            List<AppointmentComment> comments = appointment.getComments();
            if (comments == null) {
                comments = new ArrayList<>();
            }
            AppointmentComment newComment = new AppointmentComment();
            newComment.setAppointment(appointment);
            newComment.setAuthor(currentUser);
            newComment.setComment(proposeSlotRequestDTO.getComments());
            
            comments.add(newComment);
            appointment.setComments(comments);
        }

        Appointment updatedAppointment = appointmentRepository.save(appointment);

        Set<User> actorsToNotify = getAllActorsToNotify(updatedAppointment);
        actorsToNotify.remove(currentUser); // Don't notify the proposer

        String notificationBody = "Le médecin " + currentUser.getEmail() +
                " a proposé un rendez-vous le : " + appointment.getProposedDate() +
                (appointment.getVisitMode() != null ? " (" + appointment.getVisitMode() + ")" : "");
        multiChannelNotificationService.notifyUsers(new ArrayList<>(actorsToNotify), updatedAppointment, "APPOINTMENT_SLOT_PROPOSED", notificationBody);

        return appointmentMapper.toDto(updatedAppointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO acceptProposedSlot(Long appointmentId) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + appointmentId));

        AppointmentStatus currentStatus = appointment.getStatus();

        if (currentStatus != AppointmentStatus.PROPOSED_MEDECIN && currentStatus != AppointmentStatus.REQUESTED_EMPLOYEE) {
            throw new IllegalStateException("Appointment cannot be confirmed by medical staff at this stage. Status: " + currentStatus);
        }

        if (currentStatus == AppointmentStatus.REQUESTED_EMPLOYEE) {
            appointment.setScheduledTime(appointment.getRequestedDateEmployee());
        } else { // PROPOSED_MEDECIN
            appointment.setScheduledTime(appointment.getProposedDate());
            appointment.setProposedDate(null); // Clear the proposed date
        }
        appointment.setStatus(AppointmentStatus.CONFIRMED);
        appointment.setUpdatedBy(currentUser);

        Appointment updatedAppointment = appointmentRepository.save(appointment);

        Set<User> actorsToNotify = getAllActorsToNotify(updatedAppointment);
        actorsToNotify.remove(currentUser); // Don't notify the acceptor

        String employeeFullName = appointment.getEmployee().getFirstName() + " " + appointment.getEmployee().getLastName();
        String notificationBody;
        String notificationType;

        if (currentStatus == AppointmentStatus.REQUESTED_EMPLOYEE) {
            notificationBody = "Votre demande de rendez-vous pour le " + appointment.getScheduledTime() + " a été confirmée.";
            notificationType = "APPOINTMENT_CONFIRMED";
        } else { // PROPOSED_MEDECIN
            notificationBody = "La proposition de rendez-vous pour " + employeeFullName + " a été acceptée.";
            notificationType = "APPOINTMENT_PROPOSAL_ACCEPTED";
        }
        
        multiChannelNotificationService.notifyUsers(new ArrayList<>(actorsToNotify), updatedAppointment, notificationType, notificationBody);

        return appointmentMapper.toDto(updatedAppointment);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO addComment(Long appointmentId, AppointmentCommentRequestDTO commentRequest) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + appointmentId));

        AppointmentComment newComment = new AppointmentComment();
        newComment.setAppointment(appointment);
        newComment.setAuthor(currentUser);
        newComment.setComment(commentRequest.getComment());

        appointment.getComments().add(newComment);
        appointment.setUpdatedBy(currentUser);

        Appointment updatedAppointment = appointmentRepository.save(appointment);

        Set<User> actorsToNotify = getAllActorsToNotify(updatedAppointment);
        actorsToNotify.remove(currentUser); // Don't notify the commenter

        String employeeFullName = appointment.getEmployee().getFirstName() + " " + appointment.getEmployee().getLastName();
        String notificationBody = "A new comment was added to an appointment for " + employeeFullName + ".";
        multiChannelNotificationService.notifyUsers(new ArrayList<>(actorsToNotify), updatedAppointment, "APPOINTMENT_COMMENT_ADDED", notificationBody);

        return appointmentMapper.toDto(updatedAppointment);
    }

    @Override
    public Page<AppointmentResponseDTO> getAppointmentHistory(Pageable pageable) {
        List<AppointmentStatus> historyStatuses = List.of(AppointmentStatus.COMPLETED, AppointmentStatus.CANCELLED);
        Page<Appointment> appointments = appointmentRepository.findByStatusIn(historyStatuses, pageable);
        return appointments.map(appointmentMapper::toDto);
    }

    @Override
    @Transactional
    public AppointmentResponseDTO employeeConfirmAppointment(Long appointmentId) {
        User currentUser = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found with id: " + appointmentId));

        // Authorization Check: Ensure the current user is the employee for this appointment
        if (!appointment.getEmployee().getUser().getId().equals(currentUser.getId())) {
            throw new IllegalStateException("You are not authorized to confirm this appointment.");
        }

        if (appointment.getStatus() != AppointmentStatus.PROPOSED_MEDECIN) {
            throw new IllegalStateException("Appointment cannot be confirmed from its current state: " + appointment.getStatus());
        }

        appointment.setStatus(AppointmentStatus.CONFIRMED);
        appointment.setUpdatedBy(currentUser);
        appointment.setScheduledTime(appointment.getProposedDate());
        
        Appointment updatedAppointment = appointmentRepository.save(appointment);

        Set<User> actorsToNotify = getAllActorsToNotify(updatedAppointment);
        actorsToNotify.remove(currentUser); // Don't notify the employee who just confirmed

        Employee employee = appointment.getEmployee();
        String employeeIdentifier;
        if (employee.getFirstName() != null && !employee.getFirstName().isBlank() &&
            employee.getLastName() != null && !employee.getLastName().isBlank()) {
            employeeIdentifier = employee.getFirstName() + " " + employee.getLastName();
        } else {
            employeeIdentifier = employee.getUser().getEmail();
        }

        String notificationBody = "The appointment for " + employeeIdentifier + " has been confirmed by the employee.";
        multiChannelNotificationService.notifyUsers(new ArrayList<>(actorsToNotify), updatedAppointment, "APPOINTMENT_CONFIRMED_BY_EMPLOYEE", notificationBody);

        return appointmentMapper.toDto(updatedAppointment);
    }

    


    private Set<User> getAllActorsToNotify(Appointment appointment) {
        Set<User> users = new HashSet<>();
        Employee employee = appointment.getEmployee();

        // 1. Add the employee
        if (employee != null && employee.getUser() != null) {
            users.add(employee.getUser());
        }

        // 2. Add assigned nurse and doctor
        if (appointment.getNurse() != null) {
            users.add(appointment.getNurse());
        }
        if (appointment.getDoctor() != null) {
            users.add(appointment.getDoctor());
        }

        // 3. Add managers N+1 and N+2
        if (employee != null && employee.getManager1() != null && employee.getManager1().getUser() != null) {
            users.add(employee.getManager1().getUser());
        }
        if (employee != null && employee.getManager2() != null && employee.getManager2().getUser() != null) {
            users.add(employee.getManager2().getUser());
        }

        // 4. Add all HR users for supervision
        Set<User> rhUsers = userRepository.findByRoles_Name(RoleName.ROLE_RH);
        if (rhUsers != null) {
            users.addAll(rhUsers);
        }

        return users;
    }
}
