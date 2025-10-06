package com.oshapp.backend.mapper;

import com.oshapp.backend.dto.EmployeeSummaryDTO;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.User;
import javax.annotation.processing.Generated;
import org.springframework.stereotype.Component;

@Generated(
    value = "org.mapstruct.ap.MappingProcessor",
    date = "2025-09-21T15:14:59+0100",
    comments = "version: 1.5.5.Final, compiler: Eclipse JDT (IDE) 3.43.0.v20250819-1513, environment: Java 21.0.8 (Eclipse Adoptium)"
)
@Component
public class EmployeeMapperImpl implements EmployeeMapper {

    @Override
    public EmployeeSummaryDTO toSummaryDto(Employee employee) {
        if ( employee == null ) {
            return null;
        }

        EmployeeSummaryDTO employeeSummaryDTO = new EmployeeSummaryDTO();

        employeeSummaryDTO.setId( employee.getId() );
        employeeSummaryDTO.setFullName( employeeUserUsername( employee ) );

        return employeeSummaryDTO;
    }

    private String employeeUserUsername(Employee employee) {
        if ( employee == null ) {
            return null;
        }
        User user = employee.getUser();
        if ( user == null ) {
            return null;
        }
        String username = user.getUsername();
        if ( username == null ) {
            return null;
        }
        return username;
    }
}
