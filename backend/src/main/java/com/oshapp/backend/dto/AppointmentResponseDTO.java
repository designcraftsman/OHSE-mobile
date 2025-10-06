package com.oshapp.backend.dto;

import com.oshapp.backend.model.enums.AppointmentStatus;
import com.oshapp.backend.model.enums.AppointmentType;
import com.oshapp.backend.model.enums.Priority;
import com.oshapp.backend.model.enums.VisitMode;
import lombok.Data;

import java.time.LocalDateTime;

import java.util.List;

/**
 * 
 */
@Data
public class AppointmentResponseDTO {

    private Long id;

    private String motif; 
    private String notes;
    private String requestedDateEmployee;
    private Long employeeId;
    
    private EmployeeSummaryDTO employee;
    private UserSummaryDTO nurse;
    private UserSummaryDTO doctor;
  
    private String reason;
    private LocalDateTime proposedDate;

    
    private AppointmentType type;
    private AppointmentStatus status;
    private VisitMode visitMode;
    private LocalDateTime requestedDate;
    
    private LocalDateTime scheduledTime;
    private String createdByUsername;
    private List<AppointmentCommentDTO> comments;
    private String location;
    private boolean isObligatory;
    private Priority priority;
    private boolean flexibleSchedule;
    private String cancellationReason;
    private String rescheduleReason;
    private UserSummaryDTO createdBy;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private List<String> notificationChannels;
    private List<LocalDateTime> proposedDateSlots;
}
