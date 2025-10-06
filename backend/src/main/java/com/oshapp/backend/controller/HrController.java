package com.oshapp.backend.controller;

import com.oshapp.backend.dto.MandatoryVisitRequestDTO;
import com.oshapp.backend.dto.MedicalCertificateDTO;
import com.oshapp.backend.dto.WorkAccidentDTO;
import com.oshapp.backend.service.HrService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/hr")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ROLE_RH')")
public class HrController {

    private final HrService hrService;

    @GetMapping("/medical-certificates")
    public ResponseEntity<List<MedicalCertificateDTO>> getMedicalCertificates() {
        return ResponseEntity.ok(hrService.getAllMedicalCertificates());
    }

    @GetMapping("/work-accidents")
    public ResponseEntity<List<WorkAccidentDTO>> getWorkAccidents() {
        return ResponseEntity.ok(hrService.getAllWorkAccidents());
    }

    @PostMapping("/mandatory-visits")
    public ResponseEntity<Void> requestMandatoryVisits(@RequestBody MandatoryVisitRequestDTO request) {
                List<Long> employeeIdsAsLong = request.getEmployeeIds().stream().map(Integer::longValue).toList();
        hrService.requestMandatoryVisits(employeeIdsAsLong, request.getVisitType());
        return ResponseEntity.ok().build();
    }
}
