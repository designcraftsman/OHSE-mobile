package com.oshapp.backend.controller;

import com.oshapp.backend.dto.EmployeeProfileDTO;
import com.oshapp.backend.dto.LoginRequest;
import com.oshapp.backend.dto.LoginResponseDTO;
import com.oshapp.backend.dto.UserResponseDTO;
import com.oshapp.backend.model.Employee;
import com.oshapp.backend.model.User;
import com.oshapp.backend.model.enums.RoleName;
import com.oshapp.backend.repository.UserRepository;
import com.oshapp.backend.service.UserService;
import com.oshapp.backend.security.JwtTokenProvider;
import com.oshapp.backend.security.UserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import java.util.Map;
import java.util.stream.Collectors;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider jwtTokenProvider;
    private final UserRepository userRepository;
    private final UserService userService;

    @PostMapping("/login")
    public ResponseEntity<?> authenticateUser(@RequestBody LoginRequest loginRequest) {
        // Pré-vérification de l'activation pour éviter un 401 dû à DisabledException
        User user = userRepository.findByEmail(loginRequest.getEmail()).orElse(null);
        if (user != null && !user.isEnabled()) {
            boolean isAdmin = user.getRoles().stream()
                    .anyMatch(role -> role.getName() == RoleName.ROLE_ADMIN);
            if (!isAdmin) {
                userService.createAndSendActivationToken(user);
                return ResponseEntity.status(HttpStatus.FORBIDDEN)
                        .body(Map.of("error", "ACCOUNT_NOT_ACTIVATED"));
            }
        }

        Authentication authentication;
        try {
            authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(loginRequest.getEmail(), loginRequest.getPassword()));
        } catch (DisabledException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "ACCOUNT_NOT_ACTIVATED"));
        } catch (BadCredentialsException ex) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "UNAUTHORIZED"));
        } catch (AuthenticationException ex) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "UNAUTHORIZED"));
        }

        SecurityContextHolder.getContext().setAuthentication(authentication);

        UserPrincipal userPrincipal = (UserPrincipal) authentication.getPrincipal();
        String jwt = jwtTokenProvider.generateToken(authentication);
        UserResponseDTO userResponseDTO = userService.createDtoFromPrincipal(userPrincipal);

        return ResponseEntity.ok(new LoginResponseDTO(jwt, userResponseDTO));
    }
}
