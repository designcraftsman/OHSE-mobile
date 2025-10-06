package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.NotificationResponseDTO;
import com.oshapp.backend.model.Notification;
import javax.annotation.processing.Generated;
import org.springframework.stereotype.Component;

@Generated(
    value = "org.mapstruct.ap.MappingProcessor",
    date = "2025-09-21T15:14:59+0100",
    comments = "version: 1.5.5.Final, compiler: Eclipse JDT (IDE) 3.43.0.v20250819-1513, environment: Java 21.0.8 (Eclipse Adoptium)"
)
@Component
public class NotificationMapperImpl implements NotificationMapper {

    @Override
    public NotificationResponseDTO toDto(Notification notification) {
        if ( notification == null ) {
            return null;
        }

        NotificationResponseDTO notificationResponseDTO = new NotificationResponseDTO();

        notificationResponseDTO.setId( notification.getId() );
        notificationResponseDTO.setTitle( notification.getTitle() );
        notificationResponseDTO.setMessage( notification.getMessage() );
        notificationResponseDTO.setType( notification.getType() );
        notificationResponseDTO.setRead( notification.isRead() );
        notificationResponseDTO.setRelatedEntityType( notification.getRelatedEntityType() );
        notificationResponseDTO.setRelatedEntityId( notification.getRelatedEntityId() );
        notificationResponseDTO.setActionUrl( notification.getActionUrl() );
        notificationResponseDTO.setCreatedAt( notification.getCreatedAt() );

        return notificationResponseDTO;
    }

    @Override
    public Notification toEntity(NotificationResponseDTO notificationDTO) {
        if ( notificationDTO == null ) {
            return null;
        }

        Notification.NotificationBuilder notification = Notification.builder();

        notification.actionUrl( notificationDTO.getActionUrl() );
        notification.createdAt( notificationDTO.getCreatedAt() );
        notification.id( notificationDTO.getId() );
        notification.message( notificationDTO.getMessage() );
        notification.read( notificationDTO.isRead() );
        notification.title( notificationDTO.getTitle() );

        return notification.build();
    }
}
