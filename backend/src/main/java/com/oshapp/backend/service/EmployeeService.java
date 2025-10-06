package com.oshapp.backend.service;

import com.oshapp.backend.dto.EmployeeCreationRequestDTO;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.User;

import java.util.List;
import java.util.Optional;

public interface EmployeeService {
    

    Optional<Employee> getEmployeeByUserId(Long id);

    List<Employee> findSubordinatesByManagerEmail(String managerEmail);

    Employee updateEmployeeProfile(EmployeeCreationRequestDTO employeeDetails);

    boolean isProfileComplete(String email);

    Employee createCompleteEmployee(EmployeeCreationRequestDTO request);

    void createEmployeeProfileIfNotFound(User user);

    List<Employee> findAll();

    Employee createEmployeeFromUser(Employee employee);
}
