package com.oshapp.backend.integration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.Role;
import com.oshapp.backend.model.User;
import com.oshapp.backend.dto.AppointmentRequestDTO;
import com.oshapp.backend.model.enums.AppointmentType;
import com.oshapp.backend.dto.LoginRequest;
import com.oshapp.backend.model.enums.AppointmentStatus;
import com.oshapp.backend.model.enums.RoleName;
import com.oshapp.backend.repository.EmployeeRepository;
import com.oshapp.backend.repository.RoleRepository;
import com.oshapp.backend.repository.UserRepository;
import com.oshapp.backend.service.MultiChannelNotificationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Set;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureMockMvc
@Transactional
public class AppointmentFlowIT {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private EmployeeRepository employeeRepository;



    @Autowired
    private RoleRepository roleRepository;

    @MockBean
    private MultiChannelNotificationService notificationService;

    @BeforeEach
    public void setUp() {
        userRepository.deleteAll();
        roleRepository.deleteAll();

        roleRepository.save(new Role(RoleName.ROLE_EMPLOYEE));
        roleRepository.save(new Role(RoleName.ROLE_NURSE));
        roleRepository.save(new Role(RoleName.ROLE_RH));
        roleRepository.save(new Role(RoleName.ROLE_ADMIN));
        roleRepository.save(new Role(RoleName.ROLE_DOCTOR));
    }

    @Autowired
    private PasswordEncoder passwordEncoder;

    private User employeeUser, manager1User, manager2User, nurseUser, rhUser, adminUser;

    @Test
    @DisplayName("Employee Initiated Appointment should trigger notifications for all actors")
    @SuppressWarnings("unchecked") // Suppress warning for ArgumentCaptor with generic Set
    public void testEmployeeInitiatedAppointmentFlow() throws Exception {
        // 1. Setup test data
        setUpTestUsersAndEmployees();

        // 2. Authenticate as Employee to get JWT token
        LoginRequest loginRequest = new LoginRequest("employee@oshapp.com", "password");
        String responseString = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginRequest)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();

        String token = objectMapper.readTree(responseString).get("token").asText();

        // 3. Employee requests an appointment
        AppointmentRequestDTO requestDTO = new AppointmentRequestDTO();
        requestDTO.setRequestedDateEmployee(LocalDateTime.now().plusDays(5));
        requestDTO.setReason("Test Reason");
        requestDTO.setType(AppointmentType.SPONTANEOUS);

        mockMvc.perform(post("/api/v1/appointments")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(requestDTO)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value(AppointmentStatus.REQUESTED_EMPLOYEE.toString()));

        // 4. Verify notifications are sent to all actors
        ArgumentCaptor<Set<User>> usersCaptor = ArgumentCaptor.forClass(Set.class);
        verify(notificationService).notifyUsersWithChannels(usersCaptor.capture(), any(String.class), any(String.class), any());

        Set<String> notifiedUserEmails = usersCaptor.getValue().stream().map(User::getEmail).collect(Collectors.toSet());

        assertThat(notifiedUserEmails).containsExactlyInAnyOrder(
                employeeUser.getEmail(),
                manager1User.getEmail(),
                manager2User.getEmail(),
                rhUser.getEmail(),
                adminUser.getEmail()
        );
    }

    private void setUpTestUsersAndEmployees() {
        Role employeeRole = roleRepository.findByName(RoleName.ROLE_EMPLOYEE).get();
        Role nurseRole = roleRepository.findByName(RoleName.ROLE_NURSE).get();
        Role rhRole = roleRepository.findByName(RoleName.ROLE_RH).get();
        Role adminRole = roleRepository.findByName(RoleName.ROLE_ADMIN).get();

        adminUser = createTestUser("admin@oshapp.com", Set.of(adminRole));
        createTestEmployee(adminUser, "Admin", "User", null, null);

        rhUser = createTestUser("rh@oshapp.com", Set.of(rhRole));
        createTestEmployee(rhUser, "RH", "User", null, null);

        nurseUser = createTestUser("nurse@oshapp.com", Set.of(nurseRole));
        createTestEmployee(nurseUser, "Nurse", "User", null, null);

        manager2User = createTestUser("manager2@oshapp.com", Set.of(employeeRole));
        Employee manager2 = createTestEmployee(manager2User, "Manager", "Two", null, null);

        manager1User = createTestUser("manager1@oshapp.com", Set.of(employeeRole));
        Employee manager1 = createTestEmployee(manager1User, "Manager", "One", manager2, null);

        employeeUser = createTestUser("employee@oshapp.com", Set.of(employeeRole));
        createTestEmployee(employeeUser, "Employee", "User", manager1, manager2);
    }

    private User createTestUser(String email, Set<Role> roles) {
        User user = new User();
        user.setEmail(email);
        user.setUsername(email);
        user.setPassword(passwordEncoder.encode("password"));
        user.setRoles(roles);
        user.setActive(true);
        return userRepository.save(user);
    }

    private Employee createTestEmployee(User user, String firstName, String lastName, Employee manager1, Employee manager2) {
        Employee employee = new Employee();
        employee.setUser(user);
        employee.setFirstName(firstName);
        employee.setLastName(lastName);
        employee.setManager1(manager1);
        employee.setManager2(manager2);
        return employeeRepository.save(employee);
    }

    @Test
    public void testNurseProposalFlow() {
        // TODO: Implement test case
        // 1. Start with a requested appointment
        // 2. Authenticate as Nurse
        // 3. Nurse proposes a new slot
        // 4. Assert appointment status is PROPOSED
        // 5. Verify notifications are sent
    }

    @Test
    public void testEmployeeConfirmationFlow() {
        // TODO: Implement test case
        // 1. Start with a proposed appointment
        // 2. Authenticate as Employee
        // 3. Employee confirms the appointment
        // 4. Assert appointment status is CONFIRMED
        // 5. Verify notifications are sent
    }

    @Test
    public void testAddCommentFlow() {
        // TODO: Implement test case
        // 1. Start with a confirmed appointment
        // 2. Authenticate as a user (e.g., Nurse)
        // 3. Add a comment to the appointment
        // 4. Assert the comment is saved
        // 5. Verify the API response contains the comment
        // 6. Verify notifications are sent
    }
}
