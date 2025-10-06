package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.AppointmentCommentDTO;
import com.oshapp.backend.model.AppointmentComment;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.User;
import java.util.ArrayList;
import java.util.List;
import javax.annotation.processing.Generated;
import org.springframework.stereotype.Component;

@Generated(
    value = "org.mapstruct.ap.MappingProcessor",
    date = "2025-09-21T15:14:59+0100",
    comments = "version: 1.5.5.Final, compiler: Eclipse JDT (IDE) 3.43.0.v20250819-1513, environment: Java 21.0.8 (Eclipse Adoptium)"
)
@Component
public class AppointmentCommentMapperImpl implements AppointmentCommentMapper {

    @Override
    public AppointmentCommentDTO toDto(AppointmentComment appointmentComment) {
        if ( appointmentComment == null ) {
            return null;
        }

        AppointmentCommentDTO appointmentCommentDTO = new AppointmentCommentDTO();

        appointmentCommentDTO.setAuthorName( appointmentCommentAuthorEmployeeFirstName( appointmentComment ) );
        appointmentCommentDTO.setComment( appointmentComment.getComment() );
        appointmentCommentDTO.setCreatedAt( appointmentComment.getCreatedAt() );
        appointmentCommentDTO.setId( appointmentComment.getId() );

        return appointmentCommentDTO;
    }

    @Override
    public AppointmentComment toEntity(AppointmentCommentDTO appointmentCommentDTO) {
        if ( appointmentCommentDTO == null ) {
            return null;
        }

        AppointmentComment appointmentComment = new AppointmentComment();

        appointmentComment.setComment( appointmentCommentDTO.getComment() );

        return appointmentComment;
    }

    @Override
    public List<AppointmentCommentDTO> toDto(List<AppointmentComment> appointmentComments) {
        if ( appointmentComments == null ) {
            return null;
        }

        List<AppointmentCommentDTO> list = new ArrayList<AppointmentCommentDTO>( appointmentComments.size() );
        for ( AppointmentComment appointmentComment : appointmentComments ) {
            list.add( toDto( appointmentComment ) );
        }

        return list;
    }

    @Override
    public List<AppointmentComment> toEntity(List<AppointmentCommentDTO> appointmentCommentDTOs) {
        if ( appointmentCommentDTOs == null ) {
            return null;
        }

        List<AppointmentComment> list = new ArrayList<AppointmentComment>( appointmentCommentDTOs.size() );
        for ( AppointmentCommentDTO appointmentCommentDTO : appointmentCommentDTOs ) {
            list.add( toEntity( appointmentCommentDTO ) );
        }

        return list;
    }

    private String appointmentCommentAuthorEmployeeFirstName(AppointmentComment appointmentComment) {
        if ( appointmentComment == null ) {
            return null;
        }
        User author = appointmentComment.getAuthor();
        if ( author == null ) {
            return null;
        }
        Employee employee = author.getEmployee();
        if ( employee == null ) {
            return null;
        }
        String firstName = employee.getFirstName();
        if ( firstName == null ) {
            return null;
        }
        return firstName;
    }
}
