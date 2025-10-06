package com.oshapp.backend.model;

import com.oshapp.backend.model.enums.AppointmentStatus;
import com.oshapp.backend.model.enums.AppointmentType;
import com.oshapp.backend.model.enums.Priority;
import com.oshapp.backend.model.enums.VisitMode;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;


import java.util.List;

@Entity
@Table(name = "appointments")
@Getter
@Setter
@ToString(exclude = {"employee", "nurse", "doctor", "comments", "createdBy", "updatedBy"})
@EqualsAndHashCode(exclude = {"employee", "nurse", "doctor", "comments", "createdBy", "updatedBy"})
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Appointment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "employee_id", nullable = false)
    private Employee employee;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "nurse_id")
    private User nurse;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "doctor_id")
    private User doctor;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AppointmentType type;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AppointmentStatus status;

    @Enumerated(EnumType.STRING)
    private VisitMode visitMode;

    private LocalDateTime requestedDateEmployee;

    private String motif;

    private String notes; 

    private LocalDateTime proposedDate;

    private LocalDateTime scheduledTime;

    private String reason;

    private boolean isObligatory;

    @Enumerated(EnumType.STRING)
    private Priority priority;

    private boolean flexibleSchedule;

    @OneToMany(mappedBy = "appointment", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<AppointmentComment> comments;

    private boolean isUrgent;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "appointment_preferred_time_slots", joinColumns = @JoinColumn(name = "appointment_id"))
    @Column(name = "time_slot")
    private List<String> preferredTimeSlots;

    private String cancellationReason;

    private String rescheduleReason;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "created_by")
    private User createdBy;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "updated_by")
    private User updatedBy;

    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    private LocalDateTime updatedAt;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "appointment_notification_channels", joinColumns = @JoinColumn(name = "appointment_id"))
    @Column(name = "channel")
    private List<String> notificationChannels;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "appointment_proposed_date_slots", joinColumns = @JoinColumn(name = "appointment_id"))
    @Column(name = "proposed_date_slot")
    private List<LocalDateTime> proposedDateSlots;

}
