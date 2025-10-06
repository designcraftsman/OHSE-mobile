package com.oshapp.backend.dto;

import com.oshapp.backend.model.Employee;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@NoArgsConstructor
public class EmployeeProfileDTO {

    private Long id;
    private String firstName;
    private String lastName;
    private String email;
    private String position;
    private String department;
    private String phoneNumber;
    private LocalDate hireDate;
    private boolean profileCompleted;

    private String address;
    private String employeeId;
    private String city;
    private String zipCode;
    private String country;
    private LocalDate birthDate;
    private String birthPlace;
    private String nationality;
    private String cin;
    private String cnss;
    private boolean enabled;

    public EmployeeProfileDTO(Employee employee, boolean enabled) {
        this(employee);
        this.enabled = enabled;
    }

    public EmployeeProfileDTO(Employee employee) {
        this.id = employee.getId();
        this.firstName = employee.getFirstName();
        this.lastName = employee.getLastName();
        if (employee.getUser() != null) {
            this.email = employee.getUser().getEmail();
        }
        this.position = employee.getPosition();
        this.department = employee.getDepartment();
        this.phoneNumber = employee.getPhoneNumber();
        this.hireDate = employee.getHireDate();
        this.profileCompleted = employee.isProfileCompleted();

        // Map new fields
        this.address = employee.getAddress();
        this.employeeId = employee.getEmployeeId();
        this.city = employee.getCity();
        this.zipCode = employee.getZipCode();
        this.country = employee.getCountry();
        this.birthDate = employee.getBirthDate();
        this.birthPlace = employee.getBirthPlace();
        this.nationality = employee.getNationality();
        this.cin = employee.getCin();
        this.cnss = employee.getCnss();
    }
}
