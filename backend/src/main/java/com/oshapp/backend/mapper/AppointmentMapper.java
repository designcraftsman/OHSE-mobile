package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.*;
import com.oshapp.backend.model.Appointment;
import org.mapstruct.Mapping;
import java.util.List;
import org.mapstruct.*;

@Mapper(componentModel = "spring", unmappedTargetPolicy = ReportingPolicy.IGNORE, uses = {UserMapper.class, EmployeeMapper.class, AppointmentCommentMapper.class})
public interface AppointmentMapper {


    @Mapping(source = "employee.id", target = "employeeId")
    @Mapping(source = "motif", target = "motif")
    @Mapping(source = "notes", target = "notes")
    @Mapping(source = "requestedDateEmployee", target = "requestedDateEmployee")
    @Mapping(source = "cancellationReason", target = "cancellationReason")
    @Mapping(source = "visitMode", target = "visitMode")
    
    AppointmentResponseDTO toDto(Appointment appointment);

    default List<AppointmentResponseDTO> toDto(List<Appointment> appointments) {
        if (appointments == null) {
            return java.util.Collections.emptyList();
        }
        return appointments.stream()
                .filter(appointment -> appointment.getEmployee() != null)
                .map(this::toDto)
                .collect(java.util.stream.Collectors.toList());
    }



    @Mapping(target = "id", ignore = true)
    @Mapping(target = "employee", ignore = true) // Should be set manually in service from employeeId
    @Mapping(target = "doctor", ignore = true)   // Should be set manually in service from doctorId
    @Mapping(target = "nurse", ignore = true)    // Should be set manually in service from nurseId
    @Mapping(target = "status", ignore = true)   // Status is managed by the workflow, not by request
    @Mapping(target = "createdBy", ignore = true)// Should be set from security context
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    Appointment toEntity(AppointmentRequestDTO appointmentRequestDTO);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "employee", ignore = true)
    @Mapping(target = "doctor", ignore = true)
    @Mapping(target = "nurse", ignore = true)
    @Mapping(target = "status", ignore = true)
    @Mapping(target = "createdBy", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void updateEntityFromDto(AppointmentRequestDTO dto, @MappingTarget Appointment entity);
}

