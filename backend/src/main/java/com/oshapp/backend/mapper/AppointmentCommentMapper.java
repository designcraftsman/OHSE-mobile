package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.AppointmentCommentDTO;
import com.oshapp.backend.model.AppointmentComment;

import jakarta.annotation.Generated;
import org.mapstruct.Mapping;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
@Generated(
    value = "org.mapstruct.ap.MappingProcessor",
    date = "2022-12-01T16:55:45+0200",
    comments = "version: 1.5.3.Final, compiler: Eclipse JDT (IDE) 3.23.0.v20221102-1452)"
)
public interface AppointmentCommentMapper {

    @Mapping(source = "author.employee.firstName", target = "authorName")
    AppointmentCommentDTO toDto(AppointmentComment appointmentComment);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "appointment", ignore = true)
    @Mapping(target = "author", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    AppointmentComment toEntity(AppointmentCommentDTO appointmentCommentDTO);

    java.util.List<AppointmentCommentDTO> toDto(java.util.List<AppointmentComment> appointmentComments);

    java.util.List<AppointmentComment> toEntity(java.util.List<AppointmentCommentDTO> appointmentCommentDTOs);
}
