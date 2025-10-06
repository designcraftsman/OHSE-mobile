package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.AppointmentRequestDTO;
import com.oshapp.backend.dto.AppointmentResponseDTO;
import com.oshapp.backend.model.Appointment;
import com.oshapp.backend.model.Employee;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import javax.annotation.processing.Generated;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

@Generated(
    value = "org.mapstruct.ap.MappingProcessor",
    date = "2025-09-21T15:14:59+0100",
    comments = "version: 1.5.5.Final, compiler: Eclipse JDT (IDE) 3.43.0.v20250819-1513, environment: Java 21.0.8 (Eclipse Adoptium)"
)
@Component
public class AppointmentMapperImpl implements AppointmentMapper {

    @Autowired
    private UserMapper userMapper;
    @Autowired
    private EmployeeMapper employeeMapper;
    @Autowired
    private AppointmentCommentMapper appointmentCommentMapper;

    @Override
    public AppointmentResponseDTO toDto(Appointment appointment) {
        if ( appointment == null ) {
            return null;
        }

        AppointmentResponseDTO appointmentResponseDTO = new AppointmentResponseDTO();

        appointmentResponseDTO.setEmployeeId( appointmentEmployeeId( appointment ) );
        appointmentResponseDTO.setMotif( appointment.getMotif() );
        appointmentResponseDTO.setNotes( appointment.getNotes() );
        if ( appointment.getRequestedDateEmployee() != null ) {
            appointmentResponseDTO.setRequestedDateEmployee( DateTimeFormatter.ISO_LOCAL_DATE_TIME.format( appointment.getRequestedDateEmployee() ) );
        }
        appointmentResponseDTO.setCancellationReason( appointment.getCancellationReason() );
        appointmentResponseDTO.setVisitMode( appointment.getVisitMode() );
        appointmentResponseDTO.setComments( appointmentCommentMapper.toDto( appointment.getComments() ) );
        appointmentResponseDTO.setCreatedAt( appointment.getCreatedAt() );
        appointmentResponseDTO.setCreatedBy( userMapper.toSummaryDto( appointment.getCreatedBy() ) );
        appointmentResponseDTO.setDoctor( userMapper.toSummaryDto( appointment.getDoctor() ) );
        appointmentResponseDTO.setEmployee( employeeMapper.toSummaryDto( appointment.getEmployee() ) );
        appointmentResponseDTO.setFlexibleSchedule( appointment.isFlexibleSchedule() );
        appointmentResponseDTO.setId( appointment.getId() );
        List<String> list1 = appointment.getNotificationChannels();
        if ( list1 != null ) {
            appointmentResponseDTO.setNotificationChannels( new ArrayList<String>( list1 ) );
        }
        appointmentResponseDTO.setNurse( userMapper.toSummaryDto( appointment.getNurse() ) );
        appointmentResponseDTO.setObligatory( appointment.isObligatory() );
        appointmentResponseDTO.setPriority( appointment.getPriority() );
        appointmentResponseDTO.setProposedDate( appointment.getProposedDate() );
        List<LocalDateTime> list2 = appointment.getProposedDateSlots();
        if ( list2 != null ) {
            appointmentResponseDTO.setProposedDateSlots( new ArrayList<LocalDateTime>( list2 ) );
        }
        appointmentResponseDTO.setReason( appointment.getReason() );
        appointmentResponseDTO.setRescheduleReason( appointment.getRescheduleReason() );
        appointmentResponseDTO.setScheduledTime( appointment.getScheduledTime() );
        appointmentResponseDTO.setStatus( appointment.getStatus() );
        appointmentResponseDTO.setType( appointment.getType() );
        appointmentResponseDTO.setUpdatedAt( appointment.getUpdatedAt() );

        return appointmentResponseDTO;
    }

    @Override
    public Appointment toEntity(AppointmentRequestDTO appointmentRequestDTO) {
        if ( appointmentRequestDTO == null ) {
            return null;
        }

        Appointment.AppointmentBuilder appointment = Appointment.builder();

        appointment.flexibleSchedule( appointmentRequestDTO.isFlexibleSchedule() );
        appointment.motif( appointmentRequestDTO.getMotif() );
        appointment.notes( appointmentRequestDTO.getNotes() );
        List<String> list = appointmentRequestDTO.getNotificationChannels();
        if ( list != null ) {
            appointment.notificationChannels( new ArrayList<String>( list ) );
        }
        List<String> list1 = appointmentRequestDTO.getPreferredTimeSlots();
        if ( list1 != null ) {
            appointment.preferredTimeSlots( new ArrayList<String>( list1 ) );
        }
        appointment.priority( appointmentRequestDTO.getPriority() );
        List<LocalDateTime> list2 = appointmentRequestDTO.getProposedDateSlots();
        if ( list2 != null ) {
            appointment.proposedDateSlots( new ArrayList<LocalDateTime>( list2 ) );
        }
        appointment.reason( appointmentRequestDTO.getReason() );
        appointment.requestedDateEmployee( appointmentRequestDTO.getRequestedDateEmployee() );
        appointment.scheduledTime( appointmentRequestDTO.getScheduledTime() );
        appointment.type( appointmentRequestDTO.getType() );
        appointment.visitMode( appointmentRequestDTO.getVisitMode() );

        return appointment.build();
    }

    @Override
    public void updateEntityFromDto(AppointmentRequestDTO dto, Appointment entity) {
        if ( dto == null ) {
            return;
        }

        entity.setFlexibleSchedule( dto.isFlexibleSchedule() );
        entity.setMotif( dto.getMotif() );
        entity.setNotes( dto.getNotes() );
        if ( entity.getNotificationChannels() != null ) {
            List<String> list = dto.getNotificationChannels();
            if ( list != null ) {
                entity.getNotificationChannels().clear();
                entity.getNotificationChannels().addAll( list );
            }
            else {
                entity.setNotificationChannels( null );
            }
        }
        else {
            List<String> list = dto.getNotificationChannels();
            if ( list != null ) {
                entity.setNotificationChannels( new ArrayList<String>( list ) );
            }
        }
        entity.setObligatory( dto.isObligatory() );
        if ( entity.getPreferredTimeSlots() != null ) {
            List<String> list1 = dto.getPreferredTimeSlots();
            if ( list1 != null ) {
                entity.getPreferredTimeSlots().clear();
                entity.getPreferredTimeSlots().addAll( list1 );
            }
            else {
                entity.setPreferredTimeSlots( null );
            }
        }
        else {
            List<String> list1 = dto.getPreferredTimeSlots();
            if ( list1 != null ) {
                entity.setPreferredTimeSlots( new ArrayList<String>( list1 ) );
            }
        }
        entity.setPriority( dto.getPriority() );
        if ( entity.getProposedDateSlots() != null ) {
            List<LocalDateTime> list2 = dto.getProposedDateSlots();
            if ( list2 != null ) {
                entity.getProposedDateSlots().clear();
                entity.getProposedDateSlots().addAll( list2 );
            }
            else {
                entity.setProposedDateSlots( null );
            }
        }
        else {
            List<LocalDateTime> list2 = dto.getProposedDateSlots();
            if ( list2 != null ) {
                entity.setProposedDateSlots( new ArrayList<LocalDateTime>( list2 ) );
            }
        }
        entity.setReason( dto.getReason() );
        entity.setRequestedDateEmployee( dto.getRequestedDateEmployee() );
        entity.setScheduledTime( dto.getScheduledTime() );
        entity.setType( dto.getType() );
        entity.setUrgent( dto.isUrgent() );
        entity.setVisitMode( dto.getVisitMode() );
    }

    private Long appointmentEmployeeId(Appointment appointment) {
        if ( appointment == null ) {
            return null;
        }
        Employee employee = appointment.getEmployee();
        if ( employee == null ) {
            return null;
        }
        Long id = employee.getId();
        if ( id == null ) {
            return null;
        }
        return id;
    }
}
