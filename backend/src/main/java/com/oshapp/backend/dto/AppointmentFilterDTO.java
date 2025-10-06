package com.oshapp.backend.dto;

import com.oshapp.backend.model.enums.AppointmentStatus;
import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Data
@Getter
@Setter
public class AppointmentFilterDTO {
    private AppointmentStatus status;
    private Long employeeId;
    private LocalDateTime dateFrom;
    private LocalDateTime dateTo;
    private Integer page;
    private Integer size;
}
